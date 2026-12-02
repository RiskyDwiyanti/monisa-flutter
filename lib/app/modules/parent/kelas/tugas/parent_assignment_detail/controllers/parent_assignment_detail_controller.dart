import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:monisa/app/config/api_config.dart';
import 'package:monisa/app/data/services/parent/parent_content_service.dart';
import 'package:url_launcher/url_launcher.dart';

int _toInt(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;

DateTime? _parseDate(dynamic v) =>
    v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

String _fmtPoint(num? n) {
  if (n == null) return '-';
  return n % 1 == 0 ? n.toInt().toString() : n.toStringAsFixed(1);
}

String _absoluteUrl(String url) {
  if (url.isEmpty) return url;
  return Uri.parse(ApiConfig.baseUrl).resolve(url).toString();
}

// ===== MODEL =====
class ParentFileItem {
  final int id;
  final String name;
  final String url;
  final String? mimeType;

  ParentFileItem({required this.id, required this.name, required this.url, this.mimeType});

  factory ParentFileItem.fromJson(Map<String, dynamic> json) => ParentFileItem(
        id: _toInt(json['id']),
        name: (json['original_name'] ?? 'File').toString(),
        url: _absoluteUrl((json['url'] ?? '').toString()),
        mimeType: json['mime_type']?.toString(),
      );

  String get extension {
    final dot = name.lastIndexOf('.');
    if (dot != -1 && dot < name.length - 1) {
      return name.substring(dot + 1).toLowerCase();
    }

    final mime = (mimeType ?? '').toLowerCase();
    if (mime.contains('pdf')) return 'pdf';
    if (mime.contains('wordprocessingml')) return 'docx';
    if (mime.contains('msword')) return 'doc';
    if (mime.contains('spreadsheetml')) return 'xlsx';
    if (mime.contains('ms-excel')) return 'xls';
    if (mime.contains('presentationml')) return 'pptx';
    if (mime.contains('ms-powerpoint')) return 'ppt';
    if (mime.contains('text/plain')) return 'txt';
    return '';
  }

  bool get isImage {
    if ((mimeType ?? '').toLowerCase().startsWith('image/')) return true;
    return const ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension);
  }
}

class ParentAssignmentDetail {
  final String title;
  final num? maxScore;
  final int studentId;
  final String studentName;
  final String? studentPhoto;
  final bool hasSubmission;
  final num? score;
  final DateTime? submittedAt;
  final String? feedback;
  final List<ParentFileItem> files;

  ParentAssignmentDetail({
    required this.title,
    this.maxScore,
    required this.studentId,
    required this.studentName,
    this.studentPhoto,
    required this.hasSubmission,
    this.score,
    this.submittedAt,
    this.feedback,
    this.files = const [],
  });

  factory ParentAssignmentDetail.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> asMap(dynamic v) =>
        v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

    final student = asMap(json['student']);
    final assignment = asMap(json['assignment']);
    final submission = json['submission'] is Map ? asMap(json['submission']) : null;

    return ParentAssignmentDetail(
      title: (assignment['title'] ?? '-').toString().trim(),
      maxScore: num.tryParse(assignment['max_score']?.toString() ?? ''),
      studentId: _toInt(student['id']),
      studentName: (student['name'] ?? '-').toString(),
      studentPhoto: student['photo']?.toString(),
      hasSubmission: submission != null,
      score: num.tryParse(submission?['score']?.toString() ?? ''),
      submittedAt: _parseDate(submission?['submitted_at']),
      feedback: submission?['feedback']?.toString(),
      files: ((submission?['files'] as List?) ?? [])
          .whereType<Map>()
          .map((e) => ParentFileItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  String get badge => '${_fmtPoint(score)}/${_fmtPoint(maxScore ?? 100)}';

  String? get sentLabel => submittedAt == null
      ? null
      : DateFormat('d MMMM yyyy', 'id_ID').format(submittedAt!);
}

class ParentAssignmentDetailController extends GetxController {
  final _service = ParentContentService();

  late final int studentId;
  late final int assignmentId;

  final detail = Rxn<ParentAssignmentDetail>();
  final isLoading = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    studentId = args['studentId'] as int? ?? 0;
    assignmentId = args['id'] as int? ?? 0;
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _service.getAssignmentDetail(
        studentId: studentId,
        assignmentId: assignmentId,
      );

      if (result['success'] == true) {
        try {
          detail.value = ParentAssignmentDetail.fromJson(
            Map<String, dynamic>.from(result['data'] as Map),
          );
        } catch (e) {
          errorMessage.value = 'Format data tugas tidak sesuai.';
        }
      } else {
        errorMessage.value = result['message']?.toString() ?? 'Gagal memuat tugas.';
      }
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan saat memuat data.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> openFile(ParentFileItem file) async {
    if (file.url.isEmpty) return;

    final ok = await launchUrl(Uri.parse(file.url), mode: LaunchMode.externalApplication);
    if (!ok) Get.snackbar('Gagal', 'File tidak dapat dibuka.');
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

}
