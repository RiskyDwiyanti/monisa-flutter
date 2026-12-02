import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:monisa/app/data/services/student/student_class_service.dart';
import 'package:monisa/app/theme/class_colors.dart';

class TugasModel {
  final int id;
  final String type; // assignment | quiz
  final int teacherClassId;
  final String className; // nama lengkap kelas digital
  final String subjectName; // nama mata pelajaran saja
  final String title;
  final String description;
  final DateTime? createdAt;
  final DateTime? deadline;
  final String status; // assigned | in_progress | completed | overdue
  final String teacherName;
  final String? teacherAvatarUrl;

  TugasModel({
    required this.id,
    required this.type,
    required this.teacherClassId,
    required this.className,
    required this.subjectName,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.deadline,
    required this.status,
    required this.teacherName,
    required this.teacherAvatarUrl,
  });

  factory TugasModel.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;

    DateTime? toDate(dynamic v) =>
        v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

    return TugasModel(
      id: toInt(json['id']),
      type: json['type']?.toString() ?? 'assignment',
      teacherClassId: toInt(json['teacher_class_id']),
      className: json['class_name']?.toString() ?? '-',
      subjectName: json['subject_name']?.toString() ??
          json['class_name']?.toString() ??
          '-',
      title: json['title']?.toString() ?? '-',
      description: json['description']?.toString() ?? '',
      createdAt: toDate(json['created_at']),
      deadline: toDate(json['deadline']),
      status: json['status']?.toString() ?? 'assigned',
      teacherName: json['teacher_name']?.toString() ?? '-',
      teacherAvatarUrl: json['teacher_avatar']?.toString(),
    );
  }

  bool get isQuiz => type == 'quiz';

  Color get bgColor => ClassColors.of(teacherClassId);

  String get statusLabel {
    switch (status) {
      case 'completed':
        return 'Selesai';
      case 'overdue':
        return 'Terlambat';
      case 'in_progress':
        return 'Dikerjakan';
      default:
        return 'Ditugaskan';
    }
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  String _fmt(DateTime? d, {bool withTime = false}) {
    if (d == null) return '-';
    final date = '${d.day} ${_months[d.month - 1]} ${d.year}';
    if (!withTime) return date;
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '$date, $h:$m';
  }

  String get tanggalLabel => _fmt(createdAt);

  String get deadlineLabel =>
      deadline == null ? 'Tanpa tenggat' : _fmt(deadline, withTime: true);

  /// Arguments untuk halaman detail tugas/kuis.
  Map<String, dynamic> toDetailArguments() => {
    'classId': teacherClassId,
    'id': id,
    'type': type, // samakan dengan nilai yang dipakai di kelas_selected
    'title': title,
    'icon': isQuiz
      ? 'assets/icons/quiz_icon.svg'
      : 'assets/icons/task_icon.svg', // ganti sesuai aset kamu
    'tanggal': tanggalLabel,
    'status': statusLabel,
    'teacherName': teacherName,
    'teacherAvatarUrl': teacherAvatarUrl,
    'description': description,
    'tenggat': deadlineLabel,
  };
}

class DaftarTugasController extends GetxController {
  final _service = StudentClassService();

  static const statusOptions = {
    'assigned': 'Ditugaskan',
    'overdue': 'Terlambat',
  };

  static const deadlineOptions = {
    'tomorrow': 'Besok',
    'three_days': '< 3 Hari',
    'week': '1 Minggu',
  };

  final searchQuery = ''.obs;
  final sortNewest = true.obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  // Search
  final searchController = TextEditingController();
  final searchFocus = FocusNode();

  final allTugas = <TugasModel>[].obs;
  final filteredTugas = <TugasModel>[].obs;

  // filter yang sedang diterapkan (kosong / null = Semua)
  final selectedSubjects = <String>{}.obs;
  final selectedStatuses = <String>{}.obs;
  final selectedDeadline = RxnString();

  // pilihan sementara di bottom sheet
  final draftSubjects = <String>{}.obs;
  final draftStatuses = <String>{}.obs;
  final draftDeadline = RxnString();

  final activeFilterCount = 1.obs;

  List<String> get subjectOptions => allTugas.map((e) => e.subjectName).toSet().toList()..sort();

  @override
  void onInit() {
    super.onInit();
    fetchTugas();
  }

  Future<void> fetchTugas() async {
    isLoading.value = true;
    errorMessage.value = null;

    final res = await _service.getTasks();

    if (res['success'] == true && res['data'] is Map) {
      final list = res['data']['tasks'] as List? ?? [];

      allTugas.assignAll(
        list
            .whereType<Map>()
            .map((e) => TugasModel.fromJson(Map<String, dynamic>.from(e)))
            .where((t) => t.status == 'assigned' || t.status == 'in_progress' || t.status == 'overdue'),
      );
      _applyFilter();
    } else {
      errorMessage.value = res['message']?.toString() ?? 'Gagal memuat tugas.';
    }

    isLoading.value = false;
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
    _applyFilter();
  }

  void clearSearch() {
    searchController.clear();
    onSearchChanged('');
  }

  void toggleSort() {
    sortNewest.value = !sortNewest.value;
    _applyFilter();
  }

  // ===== bottom sheet =====
  void prepareDraft() {
    draftSubjects
      ..clear()
      ..addAll(selectedSubjects);
    draftStatuses
      ..clear()
      ..addAll(selectedStatuses);
    draftDeadline.value = selectedDeadline.value;
  }

  void toggleDraft(RxSet<String> set, String value) {
    if (set.contains(value)) {
      set.remove(value);
    } else {
      set.add(value);
    }
  }

  void toggleDraftDeadline(String value) {
    draftDeadline.value = draftDeadline.value == value ? null : value;
  }

  void applyDraft() {
    selectedSubjects
      ..clear()
      ..addAll(draftSubjects);
    selectedStatuses
      ..clear()
      ..addAll(draftStatuses);
    selectedDeadline.value = draftDeadline.value;

    _applyFilter();
    Get.back();
  }

  // ===== filter =====
  bool _matchDeadline(DateTime? d, DateTime now) {
    final f = selectedDeadline.value;
    if (f == null) return true;
    if (d == null) return false;

    switch (f) {
      case 'tomorrow':
        final t = DateTime(now.year, now.month, now.day)
            .add(const Duration(days: 1));
        return d.year == t.year && d.month == t.month && d.day == t.day;
      case 'three_days':
        return !d.isBefore(now) && d.isBefore(now.add(const Duration(days: 3)));
      case 'week':
        return !d.isBefore(now) && d.isBefore(now.add(const Duration(days: 7)));
    }
    return true;
  }

  void _applyFilter() {
    final q = searchQuery.value.trim().toLowerCase();
    final now = DateTime.now();

    final result = allTugas.where((t) {
      if (q.isNotEmpty &&
          !t.title.toLowerCase().contains(q) &&
          !t.subjectName.toLowerCase().contains(q)) {
        return false;
      }
      if (selectedSubjects.isNotEmpty &&
          !selectedSubjects.contains(t.subjectName)) {
        return false;
      }
      if (selectedStatuses.isNotEmpty && !selectedStatuses.contains(t.status)) {
        return false;
      }
      return _matchDeadline(t.deadline, now);
    }).toList();

    result.sort((a, b) {
      final ad = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bd = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return sortNewest.value ? bd.compareTo(ad) : ad.compareTo(bd);
    });

    filteredTugas.assignAll(result);

    activeFilterCount.value = (selectedSubjects.isNotEmpty ? 1 : 0) +
        (selectedStatuses.isNotEmpty ? 1 : 0) +
        (selectedDeadline.value != null ? 1 : 0);
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    searchController.dispose();
    searchFocus.dispose();
    super.onClose();
  }

}
