import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:monisa/app/data/services/home_service.dart';
import 'package:monisa/app/theme/class_colors.dart';

/// Model
class PresensiHariIni {
  final String status;
  final String? jam;
  final String? keterangan;
  final String? lampiranUrl;

  PresensiHariIni({
    required this.status,
    this.jam,
    this.keterangan,
    this.lampiranUrl,
  });

  factory PresensiHariIni.fromJson(Map<String, dynamic> json) => PresensiHariIni(
        status: json['status']?.toString() ?? '',
        jam: json['jam']?.toString(),
        keterangan: json['keterangan']?.toString(),
        lampiranUrl: json['lampiran']?.toString(),
      );

  String get statusLabel {
    if (status.isEmpty) return '-';
    return status[0].toUpperCase() + status.substring(1);
  }

  /// "08:15:30" -> "08:15"
  String get jamShort =>
      (jam != null && jam!.length >= 5) ? jam!.substring(0, 5) : (jam ?? '--:--');
}

class StudentTask {
  final int id;
  final String type; // assignment | quiz
  final int teacherClassId;
  final String className;
  final String subjectName;
  final String title;
  final String description;
  final DateTime? createdAt;
  final DateTime? deadline;
  final String status; // assigned | in_progress | completed | overdue
  final String teacherName;
  final String? teacherAvatarUrl;

  StudentTask({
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

  factory StudentTask.fromJson(Map<String, dynamic> json) => StudentTask(
        id: json['id'] as int,
        type: json['type']?.toString() ?? 'assignment',
        teacherClassId: json['teacher_class_id'] as int,
        className: json['class_name']?.toString() ?? '-',
        subjectName: json['subject_name']?.toString() ?? json['class_name']?.toString() ?? '-',
        title: json['title']?.toString() ?? '-',
        description: json['description']?.toString() ?? '',
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString())?.toLocal()
            : null,
        deadline: json['deadline'] != null
            ? DateTime.tryParse(json['deadline'].toString())?.toLocal()
            : null,
        status: json['status']?.toString() ?? 'assigned',
        teacherName: json['teacher_name']?.toString() ?? '-',
        teacherAvatarUrl: json['teacher_avatar']?.toString(),
      );

  Color get bgColor => ClassColors.of(teacherClassId);

  bool get isQuiz => type == 'quiz';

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

class HomeController extends GetxController with WidgetsBindingObserver{
  final HomeService _service = HomeService();

  final name = ''.obs;
  final currentTime = ''.obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  // kalender
  final focusedMonth = DateTime.now().obs;
  final RxMap<DateTime, String> attendanceStatus = <DateTime, String>{}.obs;

  // presensi & tugas
  final presensiHariIni = Rxn<PresensiHariIni>();
  final presensiDibuka = false.obs;
  final tasks = <StudentTask>[].obs;

  Timer? _clock;
  Timer? _autoRefresh;
  bool _isAutoRefreshing = false;
  int _requestId = 0; // untuk mengabaikan respons lama

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _tick();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _autoRefresh = Timer.periodic(
      const Duration(seconds: 30),
      (_) => refreshSilently(),
    );
    fetchHomeData();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock?.cancel();
    _autoRefresh?.cancel();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refreshSilently();
  }

  Future<void> refreshSilently() async {
    if (_isAutoRefreshing || isLoading.value || isChangingMonth.value) return;
    _isAutoRefreshing = true;
    await fetchHomeData(silent: true);
    _isAutoRefreshing = false;
  }

  /// Buka halaman lain, lalu muat ulang saat kembali.
  Future<void> openAndRefresh(String route, {dynamic arguments}) async {
    await Get.toNamed(route, arguments: arguments);
    await fetchHomeData(silent: true);
  }

  void _tick() {
    final n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    currentTime.value = '${two(n.hour)}:${two(n.minute)}:${two(n.second)}';
  }

  final isChangingMonth = false.obs;

    Future<void> fetchHomeData({bool silent = false, DateTime? month}) async {
    final target = month ?? focusedMonth.value;
    final requestId = ++_requestId;

    if (!silent) {
      isLoading.value = true;
      errorMessage.value = null;
    }

    try {
      final res = await _service.getStudentHome(
        year: target.year,
        month: target.month,
      );

      // Sudah ada permintaan yang lebih baru
      if (requestId != _requestId) return;

      if (res['success'] == true && res['data'] is Map) {
        final data = Map<String, dynamic>.from(res['data']);
        errorMessage.value = null;

        name.value = data['siswa']?['nama']?.toString() ?? '';

        final periode = data['periode'];
        if (periode != null) {
          focusedMonth.value = DateTime(periode['tahun'], periode['bulan']);
        }

        _parseAttendanceCalendar(data['kalender_kehadiran']);

        final hariIni = data['presensi_hari_ini'];
        presensiHariIni.value = hariIni is Map
            ? PresensiHariIni.fromJson(Map<String, dynamic>.from(hariIni))
            : null;
        presensiDibuka.value = data['presensi_dibuka'] == true;

        tasks.assignAll(
          (data['tugas'] as List? ?? [])
              .map((e) => StudentTask.fromJson(Map<String, dynamic>.from(e))),
        );
      } else if (!silent) {
        errorMessage.value = res['message']?.toString();
      }
    } catch (e) {
      if (!silent) errorMessage.value = 'Gagal memuat data beranda.';
      debugPrint('fetchHomeData error: $e');
    } finally {
      if (requestId == _requestId) isLoading.value = false;
    }
  }

  void _parseAttendanceCalendar(dynamic calendarData) {
    final result = <DateTime, String>{};

    if (calendarData is List) {
      for (final item in calendarData) {
        try {
          final date = DateTime.parse(item['tanggal']);
          result[DateTime(date.year, date.month, date.day)] =
              item['status'].toString();
        } catch (_) {}
      }
    }

    attendanceStatus.assignAll(result);
  }

  Future<void> changeMonth(int offset) async {
    if (isChangingMonth.value) return; // abaikan tap beruntun saat masih loading
    isChangingMonth.value = true;

    final c = focusedMonth.value;
    await fetchHomeData(
      silent: true,
      month: DateTime(c.year, c.month + offset),
    );

    isChangingMonth.value = false;
  }

  //greeting
  String getGreeting() {
    final hour = int.tryParse(currentTime.value.split(':').first) ??
        DateTime.now().hour;

    if (hour < 11) return 'Pagi';
    if (hour < 15) return 'Siang';
    if (hour < 18) return 'Sore';
    return 'Malam';
  }

}
