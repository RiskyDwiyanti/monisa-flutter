import 'dart:ui';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:monisa/app/data/services/parent/parent_content_service.dart';
import 'package:monisa/app/routes/app_pages.dart';
import 'package:monisa/app/theme/app_colors.dart';

int _toInt(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;

DateTime? _parseDate(dynamic v) =>
    v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

// ===== MODEL =====
class ParentTugasItem {
  final int id;
  final String type; // 'assignment' | 'quiz'
  final String title;
  final String subject;
  final String className;
  final int classId;
  final DateTime? createdAt;
  final DateTime? deadline;
  final String status;

  ParentTugasItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subject,
    required this.className,
    required this.classId,
    this.createdAt,
    this.deadline,
    required this.status,
  });

  factory ParentTugasItem.fromJson(Map<String, dynamic> json) {
    return ParentTugasItem(
      id: _toInt(json['id']),
      type: (json['content_type'] ?? 'assignment').toString(),
      title: (json['title'] ?? '-').toString().trim(),
      subject: (json['subject'] ?? '-').toString(),
      className: (json['class_name'] ?? '').toString(),
      classId: _toInt(json['class_id']),
      createdAt: _parseDate(json['created_at']),
      deadline: _parseDate(json['deadline']),
      status: (json['status'] ?? '').toString(),
    );
  }

  /// Selesai = tugas sudah dikumpulkan / kuis sudah dikirim.
  bool get isDone => status == 'submitted' || status == 'graded';

  bool get isLate => !isDone && deadline != null && deadline!.isBefore(DateTime.now());

  String get statusLabel => isDone ? 'Selesai' : (isLate ? 'Terlambat' : 'Ditugaskan');

  String get deadlineLabel => deadline == null
      ? '-'
      : DateFormat('d MMMM yyyy, HH:mm', 'id_ID').format(deadline!);

  // Warna per kelas, sama dengan kartu kelas di sisi siswa.
  static const _colors = [AppColors.Blush, AppColors.Sky, AppColors.Butter];

  Color get color => _colors[classId % _colors.length];
}

class ClassParentController extends GetxController {
  final _service = ParentContentService();

  final items = <ParentTugasItem>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  int studentId = 0; // diisi dari respons contents

  // Pencarian & urutan
  final query = ''.obs;
  final newestFirst = true.obs;

  // Filter yang sedang diterapkan
  final selectedStatuses = <String>{}.obs; // 'done' | 'assigned' | 'late'
  final selectedSubjects = <String>{}.obs;
  final selectedDeadline = RxnString(); // 'tomorrow' | '3days' | 'week'

  // Salinan sementara yang diedit di lembar filter
  final draftStatuses = <String>{}.obs;
  final draftSubjects = <String>{}.obs;
  final draftDeadline = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchContents();
  }

  Future<void> fetchContents() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _service.getContents();

      if (result['success'] == true) {
        try {
          final data = Map<String, dynamic>.from(result['data'] as Map);

          final student = data['student'] is Map
              ? Map<String, dynamic>.from(data['student'] as Map)
              : <String, dynamic>{};
          studentId = _toInt(student['id']);

          items.assignAll(
            (data['contents'] as List? ?? [])
                .whereType<Map>()
                .map((e) => ParentTugasItem.fromJson(Map<String, dynamic>.from(e)))
                .toList(),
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

  // ---------- Daftar yang tampil ----------
  List<ParentTugasItem> get filtered {
    final q = query.value.trim().toLowerCase();

    final list = items.where((e) {
      if (q.isNotEmpty) {
        final haystack = '${e.title} ${e.subject} ${e.className}'.toLowerCase();
        if (!haystack.contains(q)) return false;
      }

      if (selectedStatuses.isNotEmpty && !selectedStatuses.contains(_statusKey(e))) {
        return false;
      }

      if (selectedSubjects.isNotEmpty && !selectedSubjects.contains(e.subject)) {
        return false;
      }

      final deadlineKey = selectedDeadline.value;
      if (deadlineKey != null && !_matchesDeadline(e, deadlineKey)) {
        return false;
      }

      return true;
    }).toList();

    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    list.sort((a, b) {
      final da = a.createdAt ?? epoch;
      final db = b.createdAt ?? epoch;
      return newestFirst.value ? db.compareTo(da) : da.compareTo(db);
    });

    return list;
  }

  String _statusKey(ParentTugasItem e) =>
      e.isDone ? 'done' : (e.isLate ? 'late' : 'assigned');

  bool _matchesDeadline(ParentTugasItem e, String key) {
    final d = e.deadline;
    if (d == null) return false;

    final now = DateTime.now();

    switch (key) {
      case 'tomorrow':
        final t = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
        return d.year == t.year && d.month == t.month && d.day == t.day;
      case '3days':
        return !d.isBefore(now) && d.isBefore(now.add(const Duration(days: 3)));
      case 'week':
        return !d.isBefore(now) && d.isBefore(now.add(const Duration(days: 7)));
      default:
        return true;
    }
  }

  /// Mata pelajaran yang ada di data, untuk pilihan filter.
  List<String> get subjects {
    final set = items.map((e) => e.subject).where((s) => s.isNotEmpty && s != '-').toSet();
    return set.toList()..sort();
  }

  /// Jumlah pilihan filter yang diterapkan (angka di badge).
  int get activeFilterCount =>
      selectedStatuses.length +
      selectedSubjects.length +
      (selectedDeadline.value != null ? 1 : 0);

  void toggleSort() => newestFirst.value = !newestFirst.value;

  // ---------- Lembar filter ----------
  /// Dipanggil saat lembar filter dibuka: salin filter aktif ke draft.
  void prepareFilterDraft() {
    draftStatuses
      ..clear()
      ..addAll(selectedStatuses);
    draftSubjects
      ..clear()
      ..addAll(selectedSubjects);
    draftDeadline.value = selectedDeadline.value;
  }

  void toggleDraft(RxSet<String> set, String value) {
    if (!set.add(value)) set.remove(value);
  }

  void setDraftDeadline(String key) {
    draftDeadline.value = draftDeadline.value == key ? null : key;
  }

  /// Dipanggil tombol "Terapkan".
  void applyFilters() {
    selectedStatuses
      ..clear()
      ..addAll(draftStatuses);
    selectedSubjects
      ..clear()
      ..addAll(draftSubjects);
    selectedDeadline.value = draftDeadline.value;
  }

  void onItemTap(ParentTugasItem item) {
    final args = {
      'studentId': studentId,
      'classId': item.classId,
      'id': item.id,
    };

    if (item.type == 'quiz') {
      Get.toNamed(Routes.PARENT_QUIZ_DETAIL, arguments: args);
    } else {
      Get.toNamed(Routes.PARENT_ASSIGNMENT_DETAIL, arguments: args);
    }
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
