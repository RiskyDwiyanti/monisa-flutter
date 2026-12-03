import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:monisa/app/data/services/home_service.dart';
// Pakai model tugas yang sama dengan beranda siswa
import 'package:monisa/app/modules/student/beranda/home/controllers/home_controller.dart'
    show StudentTask;
import 'package:monisa/app/routes/app_pages.dart';
import 'package:monisa/app/utils/file_launcher.dart';

enum StatusPresensi { hadir, izin, sakit, alpha, libur, none }

StatusPresensi _statusFromString(String? value) {
  switch (value?.toLowerCase()) {
    case 'hadir':
      return StatusPresensi.hadir;
    case 'sakit':
      return StatusPresensi.sakit;
    case 'izin':
      return StatusPresensi.izin;
    case 'alpha':
      return StatusPresensi.alpha;
    case 'libur':
      return StatusPresensi.libur;
    default:
      return StatusPresensi.none;
  }
}

class CalendarDayModel {
  final DateTime date;
  final StatusPresensi status;

  CalendarDayModel({required this.date, required this.status});

  factory CalendarDayModel.fromJson(Map<String, dynamic> json) {
    return CalendarDayModel(
      date: DateTime.parse(json['tanggal'].toString()),
      status: _statusFromString(json['status']?.toString()),
    );
  }
}

class LatestAttendanceModel {
  final DateTime date;
  final StatusPresensi status;
  final String time;
  final String keterangan;
  final List<String> lampiran;

  LatestAttendanceModel({
    required this.date,
    required this.status,
    required this.time,
    required this.keterangan,
    required this.lampiran,
  });

  int get lampiranCount => lampiran.length;

  factory LatestAttendanceModel.fromJson(Map<String, dynamic> json) {
    return LatestAttendanceModel(
      date: DateTime.parse(json['tanggal'].toString()),
      status: _statusFromString(json['status']?.toString()),
      time: json['jam']?.toString() ?? '-',
      keterangan: json['keterangan']?.toString() ?? '-',
      lampiran: _lampiranFromJson(json['lampiran']),
    );
  }

  static List<String> _lampiranFromJson(dynamic value) {
    final items = value is List ? value : [value];

    return items
        .map((e) {
          // Mendukung string maupun objek {url: ...}
          var raw = (e is Map ? e['url'] : e)?.toString().trim() ?? '';
          if (raw.isEmpty) return '';

          if (!raw.startsWith('http') && !raw.startsWith('/')) {
            raw = raw.startsWith('storage/') ? '/$raw' : '/storage/$raw';
          }
          return resolveFileUrl(raw);
        })
        .where((url) => url.isNotEmpty)
        .toList();
  }
}

class HomeParentModel {
  final String name;
  final int studentId;
  final int year;
  final int month;
  final List<CalendarDayModel> days;
  final LatestAttendanceModel? latestAttendance;
  final List<StudentTask> tugas;

  HomeParentModel({
    required this.name,
    required this.studentId,
    required this.year,
    required this.month,
    required this.days,
    this.latestAttendance,
    this.tugas = const [],
  });

  factory HomeParentModel.fromJson(Map<String, dynamic> json) {
    final periode = json['periode'] ?? {};

    return HomeParentModel(
      name: json['orang_tua']?['nama']?.toString() ?? '',
      studentId: int.tryParse('${json['siswa']?['id']}') ?? 0,
      year: periode['tahun'] ?? DateTime.now().year,
      month: periode['bulan'] ?? DateTime.now().month,
      days: (json['kalender_kehadiran'] as List? ?? [])
          .map((e) => CalendarDayModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      latestAttendance: json['presensi_terbaru'] != null
          ? LatestAttendanceModel.fromJson(
              Map<String, dynamic>.from(json['presensi_terbaru']))
          : null,
      tugas: (json['tugas'] as List? ?? [])
          .map((e) => StudentTask.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class NilaiModel {
  final String mataPelajaran;
  final double rerata;
  final String tugasTerkumpul;

  NilaiModel({
    required this.mataPelajaran,
    required this.rerata,
    required this.tugasTerkumpul,
  });
}

class HomeParentController extends GetxController {
  final HomeService _homeService = HomeService();

  final Rx<DateTime> currentMonth = DateTime.now().obs;
  final Rxn<HomeParentModel> homeData = Rxn<HomeParentModel>();
  final RxBool isLoading = false.obs;
  final RxBool isChangingMonth = false.obs;
  final RxString errorMessage = ''.obs;

  int get studentId => homeData.value?.studentId ?? 0;

  // Tugas & quiz terbaru dari API (maks 3)
  List<StudentTask> get tugasList => homeData.value?.tugas ?? [];

  // Nilai: dilewati dulu, masih dummy
  final RxList<NilaiModel> nilaiList = <NilaiModel>[
    NilaiModel(mataPelajaran: 'Bahasa Indonesia', rerata: 93.5, tugasTerkumpul: '14/15'),
    NilaiModel(mataPelajaran: 'Matematika', rerata: 94, tugasTerkumpul: '10/10'),
    NilaiModel(mataPelajaran: 'Bahasa Inggris', rerata: 92, tugasTerkumpul: '12/12'),
  ].obs;

  String get greetingName => homeData.value?.name ?? '';

  String get monthYearLabel =>
      DateFormat('MMMM yyyy', 'id_ID').format(currentMonth.value);

  @override
  void onInit() {
    super.onInit();
    fetchHomeData();
  }

  Future<void> fetchHomeData({bool silent = false, DateTime? month}) async {
    final target = month ?? currentMonth.value;

    if (!silent) isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _homeService.getParentHome(
        year: target.year,
        month: target.month,
      );

      if (result['success'] == true && result['data'] is Map) {
        final data = HomeParentModel.fromJson(
          Map<String, dynamic>.from(result['data']),
        );
        homeData.value = data;
        currentMonth.value = DateTime(data.year, data.month);
      } else {
        errorMessage.value =
            result['message']?.toString() ?? 'Gagal memuat data beranda.';
        Get.snackbar('Gagal memuat', errorMessage.value);
      }
    } catch (e) {
      errorMessage.value = 'Gagal memuat data beranda.';
      debugPrint('fetchHomeData parent error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> changeMonth(int offset) async {
    if (isChangingMonth.value) return;
    isChangingMonth.value = true;

    final c = currentMonth.value;
    await fetchHomeData(
      silent: true,
      month: DateTime(c.year, c.month + offset),
    );

    isChangingMonth.value = false;
  }

  void onItemTap(StudentTask item) {
    final args = {
      'studentId': studentId,
      'classId': item.teacherClassId,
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