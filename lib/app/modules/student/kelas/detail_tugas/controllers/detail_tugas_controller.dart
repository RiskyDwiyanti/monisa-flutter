import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:monisa/app/data/services/student/student_assignment_service.dart';
import 'package:monisa/app/data/services/student/student_quiz_service.dart';
import 'package:monisa/app/modules/teacher/kelas/class_info/views/widget/info_widgets.dart';
import 'package:monisa/app/routes/app_pages.dart';
import 'package:monisa/app/utils/file_launcher.dart';

int _toInt(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;

DateTime? _parseDate(dynamic v) => v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

String? _fmtDate(DateTime? d) => d == null ? null : DateFormat('d MMMM yyyy', 'id_ID').format(d);

String? _fmtDeadline(DateTime? d) => d == null ? null : DateFormat('d MMMM yyyy, HH.mm', 'id_ID').format(d);

String formatPoint(num? n) {
  if (n == null) return '-';
  return n % 1 == 0 ? n.toInt().toString() : n.toStringAsFixed(1);
}

// ===== MODEL =====
class TugasFile {
  final int id;
  final String name;
  final String url;
  final String? mimeType;

  TugasFile({required this.id, required this.name, required this.url, this.mimeType});

  factory TugasFile.fromJson(Map<String, dynamic> json) => TugasFile(
        id: _toInt(json['id']),
        name: (json['original_name'] ?? 'File').toString(),
        url: resolveFileUrl((json['url'] ?? '').toString()),
        mimeType: json['mime_type']?.toString(),
      );

  String get extension {
    for (final source in [name, Uri.tryParse(url)?.path ?? '']) {
      final dot = source.lastIndexOf('.');
      if (dot != -1 && dot < source.length - 1) {
        return source.substring(dot + 1).toLowerCase();
      }
    }
    return '';
  }

  bool get isImage =>
      (mimeType ?? '').startsWith('image/') ||
      const ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension);
}

List<TugasFile> _parseFiles(dynamic v) => (v is List ? v : const [])
    .whereType<Map>()
    .map((e) => TugasFile.fromJson(Map<String, dynamic>.from(e)))
    .toList();

class TugasSubmission {
  final int id;
  final String status; // 'submitted' | 'graded'
  final num? score;
  final String? feedback;
  final DateTime? submittedAt;
  final List<TugasFile> files;

  TugasSubmission({
    required this.id,
    required this.status,
    this.score,
    this.feedback,
    this.submittedAt,
    this.files = const [],
  });

  factory TugasSubmission.fromJson(Map<String, dynamic> json) => TugasSubmission(
        id: _toInt(json['id']),
        status: (json['status'] ?? 'submitted').toString(),
        score: num.tryParse(json['score']?.toString() ?? ''),
        feedback: json['feedback']?.toString(),
        submittedAt: _parseDate(json['submitted_at']),
        files: (json['files'] as List? ?? [])
            .whereType<Map>()
            .map((e) => TugasFile.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );

  bool get isGraded => status == 'graded';
  String get submittedLabel => _fmtDate(submittedAt) ?? '-';
}

class TugasDetail {
  final int id;
  final int classId;
  final String type; // 'assignment' | 'quiz'
  final String title;
  final String description;
  final String teacherName;
  final String teacherAvatarUrl;
  final Color avatarColor;
  final String uploadedLabel;
  final String? deadlineLabel;
  final DateTime? deadline;
  final num? maxScore;
  final TugasSubmission? submission;
  final List<TugasFile> files;

  TugasDetail({
    required this.id,
    required this.classId,
    required this.type,
    required this.title,
    required this.description,
    required this.teacherName,
    required this.teacherAvatarUrl,
    required this.avatarColor,
    required this.uploadedLabel,
    this.deadlineLabel,
    this.deadline,
    this.maxScore,
    this.submission,
    this.files = const [],
  });

  bool get isQuiz => type == 'quiz' || type == 'quizzes';

  bool get isCompleted => submission != null;

  bool get isPastDeadline => deadline != null && DateTime.now().isAfter(deadline!);

  String get statusLabel {
    final s = submission;
    if (s == null) return isPastDeadline && !isQuiz ? 'Terlambat' : 'Ditugaskan';
    return s.isGraded ? 'Dinilai' : 'Dikumpulkan';
  }

  String get scoreLabel => '${formatPoint(submission?.score)}/${formatPoint(maxScore ?? 100)}';
}

/// Ambil data pengerjaan kuis. Pengerjaan yang baru dimulai belum dihitung selesai.
TugasSubmission? _parseQuizSubmission(Map<String, dynamic> json) {
  if (json['submitted_at'] == null) return null;

  return TugasSubmission(
    id: _toInt(json['attempt_id']),
    status: json['is_graded'] == true ? 'graded' : 'submitted',
    score: num.tryParse(json['score']?.toString() ?? ''),
    submittedAt: _parseDate(json['submitted_at']),
  );
}

class DetailTugasController extends GetxController {
  final _assignmentService = StudentAssignmentService();
  final _quizService = StudentQuizService();

  late final int classId;
  late final int itemId;
  late final String type;

  // Cadangan dari halaman daftar kelas, dipakai kalau API tidak mengirim field itu.
  late final String _argTitle;
  late final String _argDescription;
  late final String _argTeacherName;
  late final String _argTeacherAvatar;
  late final String _argUploaded;
  late final String? _argDeadline;

  final detail = Rxn<TugasDetail>();
  final isLoading = false.obs;
  final errorMessage = RxnString();

  bool get isQuiz => type == 'quiz' || type == 'quizzes';

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();
    
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    classId = args['classId'] as int? ?? 0;
    itemId = args['id'] as int? ?? 0;
    type = (args['type'] ?? 'assignment').toString();

    _argTitle = (args['title'] ?? '-').toString();
    _argDescription = (args['description'] ?? '').toString();
    _argTeacherName = (args['teacherName'] ?? '-').toString();
    _argTeacherAvatar = (args['teacherAvatarUrl'] ?? '').toString();
    _argUploaded = (args['diunggah'] ?? '-').toString();
    _argDeadline = args['tenggat']?.toString();

    fetchDetail();
  }

  Future<void> fetchDetail() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = isQuiz
          ? await _quizService.getQuizDetail(classId: classId, quizId: itemId)
          : await _assignmentService.getAssignmentDetail(
              classId: classId,
              assignmentId: itemId,
            );

      if (result['success'] == true) {
        try {
          var data = Map<String, dynamic>.from(result['data'] as Map);

          // Toleransi kalau API kuis membungkus data di dalam key "quiz".
          if (isQuiz && data['quiz'] is Map) {
            data = {...data, ...Map<String, dynamic>.from(data['quiz'] as Map)};
          }

          detail.value = isQuiz ? _fromQuiz(data) : _fromAssignment(data);
        } catch (e) {
          errorMessage.value = 'Format data tidak sesuai.';
          print('Parse detail tugas error: $e');
        }
      } else {
        errorMessage.value = result['message']?.toString() ?? 'Gagal memuat data.';
      }
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan saat memuat data.';
    } finally {
      isLoading.value = false;
    }
  }

  TugasDetail _fromAssignment(Map<String, dynamic> json) {
    final teacher = json['teacher'] is Map
        ? Map<String, dynamic>.from(json['teacher'] as Map)
        : <String, dynamic>{};
    final deadline = _parseDate(json['deadline']);

    final guruId = _toInt(teacher['id']);

    // Warna avatar guru: konsisten per guru, dan tidak sama dengan warna kartu.
    final palette = kAvatarPalette.toList();
    final avatarColor = palette[guruId % palette.length];

    return TugasDetail(
      id: _toInt(json['id']),
      classId: classId,
      type: 'assignment',
      title: (json['title'] ?? _argTitle).toString().trim(),
      description: (json['description'] ?? '').toString().trim(),
      files: _parseFiles(json['files']),
      teacherName: (teacher['name'] ?? _argTeacherName).toString(),
      teacherAvatarUrl: (teacher['photo'] ?? _argTeacherAvatar).toString(),
      avatarColor: avatarColor,
      uploadedLabel: _fmtDate(_parseDate(json['created_at'])) ?? _argUploaded,
      deadlineLabel: _fmtDeadline(deadline),
      deadline: deadline,
      maxScore: num.tryParse(json['max_score']?.toString() ?? ''),
      submission: json['submission'] is Map
          ? TugasSubmission.fromJson(
              Map<String, dynamic>.from(json['submission'] as Map),
            )
          : null,
    );
  }

  // Bentuk respons kuis siswa belum diketahui, jadi semua field punya cadangan.
  TugasDetail _fromQuiz(Map<String, dynamic> json) {
    final teacher = json['teacher'] is Map
        ? Map<String, dynamic>.from(json['teacher'] as Map)
        : <String, dynamic>{};
    final deadline = _parseDate(json['deadline']);

    final guruId = _toInt(teacher['id']);

    // Warna avatar guru: konsisten per guru, dan tidak sama dengan warna kartu.
    final palette = kAvatarPalette.toList();
    final avatarColor = palette[guruId % palette.length];

    return TugasDetail(
      id: _toInt(json['id']),
      classId: classId,
      type: 'quiz',
      title: (json['title'] ?? _argTitle).toString().trim(),
      description: (json['description'] ?? _argDescription).toString().trim(),
      files: _parseFiles(json['files']),
      teacherName: _argTeacherName,
      teacherAvatarUrl: _argTeacherAvatar,
      avatarColor: avatarColor,
      uploadedLabel: _fmtDate(_parseDate(json['created_at'])) ?? _argUploaded,
      deadlineLabel: _fmtDeadline(deadline) ?? _argDeadline,
      deadline: deadline,
      maxScore: num.tryParse(json['total_score']?.toString() ?? ''),
      submission: _parseQuizSubmission(json),
    );
  }

  final justSubmitted = false.obs;

  bool get isQuizDone => justSubmitted.value || (detail.value?.isCompleted ?? false);

  Future<void> onKerjakan() async {
    if (isQuizDone) return;

    final result = await Get.toNamed(Routes.STUDENT_QUIZ, arguments: {
      'classId': classId,
      'quizId': itemId,
    });

    if (result == true) {
      justSubmitted.value = true; // langsung kunci tombol
      fetchDetail();
    }
  }

  Future<void> openFile(TugasFile file) async {
    var name = file.name;

    // Kalau nama asli tidak punya ekstensi, ambil dari URL.
    if (!name.contains('.')) {
      final last = Uri.tryParse(file.url)?.pathSegments.lastOrNull ?? '';
      final dot = last.lastIndexOf('.');
      if (dot != -1) name = '$name${last.substring(dot)}';
    }

    await openFileExternally(file.url, fileName: name);
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  void increment() => count.value++;
}
