import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:monisa/app/data/services/home_service.dart';
import 'package:monisa/app/data/services/teacher/teacher_assignment_service.dart';
import 'package:monisa/app/data/services/teacher/teacher_quiz_service.dart';
import 'package:monisa/app/modules/teacher/kelas/content_draft/controllers/teacher_content_draft_controller.dart';
import 'package:monisa/app/routes/app_pages.dart';
import 'package:monisa/app/theme/class_colors.dart';

// Model Schedule
class ScheduleModel {
  final String id;
  final int jamKe;
  final String jam;
  final String? jenjang;
  final String? jurusan;
  final String? kelas;
  final String? mataPelajaran;

  ScheduleModel({
    required this.id,
    required this.jamKe,
    required this.jam,
    this.jenjang,
    this.jurusan,
    this.kelas,
    this.mataPelajaran,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id']?.toString() ?? '', 
      jamKe: json['jam_ke'] is int ? json['jam_ke'] : int.tryParse('${json['jam_ke']}') ?? 0, 
      jam: json['jam'] ?? '',
      jenjang: json['jenjang'],
      jurusan: json['jurusan'],
      kelas: json['name'],
      mataPelajaran: json['mata_pelajaran'],
    );
  }

  // Parsing jam mulai/selesai
  TimeOfDay? get _jamMulai => _parseJam(jam.split(RegExp(r'[–-]')).first);

  TimeOfDay? get _jamSelesai{
    final parts = jam.split(RegExp(r'[–-]'));
    if (parts.length < 2) return null;
    return _parseJam(parts[1]);
  }

  static TimeOfDay? _parseJam(String raw) {
    final parts = raw.trim().split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  bool get isSedangBerlangsung {
    final mulai = _jamMulai;
    final selesai = _jamSelesai;
    if (mulai == null || selesai == null) return false;
    final now = TimeOfDay.now();
    final nowMinutes = now.hour * 60 + now.minute;
    final mulaiMinutes = mulai.hour * 60 + mulai.minute;
    final selesaiMinutes = selesai.hour * 60 + selesai.minute;
    return nowMinutes >= mulaiMinutes && nowMinutes < selesaiMinutes;
  }
}

// Model DraftTugasModel
class DraftTugasModel {
  final String id;
  final String type; // quiz | assignment
  final int teacherClassId;
  final String judul;
  final String infoSoal;
  final List<String> tipeSoal;
  final String kelas;
  final Color accentColor;

  DraftTugasModel({
    required this.id,
    required this.type,
    required this.teacherClassId,
    required this.judul,
    required this.infoSoal,
    required this.tipeSoal,
    required this.kelas,
    required this.accentColor,
  });

  factory DraftTugasModel.fromJson(Map<String, dynamic> json) {
    final classId = int.tryParse('${json['teacher_class_id']}') ?? 0;

    return DraftTugasModel(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'quiz',
      teacherClassId: classId,
      judul: json['judul']?.toString() ?? '-',
      infoSoal: json['info_soal']?.toString() ?? '',
      tipeSoal: (json['tipe_soal'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      kelas: json['kelas']?.toString() ?? '-',
      accentColor: ClassColors.of(classId),
    );
  }
}

class HomeTeacherController extends GetxController {
  final HomeService homeService = HomeService();
  final _assignmentService = TeacherAssignmentService();
  final _quizService = TeacherQuizService();

  String getGreeting() {
    final hour = DateTime.now().hour;

    if (hour < 11) return 'Pagi';
    if (hour < 15) return 'Siang';
    if (hour < 18) return 'Sore';
    return 'Malam';
  }

  final RxString nama = ''.obs;
  final RxString hari = ''.obs;
  final RxString tanggal = ''.obs;

  final RxList<ScheduleModel> scheduleList = <ScheduleModel> [].obs;
  final RxBool isLoadingSchedule = false.obs;
  final RxString scheduleError = ''.obs;

  final RxList<DraftTugasModel> draftTugasList = <DraftTugasModel>[].obs;
  final isOpeningDraft = false.obs;

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();
    fetchHome();
  }

  Future<void> fetchHome() async {
    isLoadingSchedule.value = true;
    scheduleError.value = '';
    try {
      final response = await homeService.getTeacherHome();

      if (response['success'] != true) {
        scheduleError.value =
            response['message']?.toString() ?? 'Gagal memuat data beranda.';
        Get.snackbar('Gagal', scheduleError.value);
        return;
      }

      final data = response['data'] as Map<String, dynamic>? ?? {};
      final guru = data['guru'] as Map<String, dynamic>? ?? {};
      final List jadwalJson = data['jadwal_mengajar'] ?? [];
      final List draftJson = data['draft_tugas'] ?? [];

      nama.value = guru['nama'] ?? '';
      hari.value = data['hari'] ?? '';
      tanggal.value = data['tanggal'] ?? '';

      scheduleList.assignAll(
        jadwalJson
            .map((j) => ScheduleModel.fromJson(j as Map<String, dynamic>))
            .toList(),
      );

      draftTugasList.assignAll(
        draftJson
            .map((d) => DraftTugasModel.fromJson(Map<String, dynamic>.from(d)))
            .toList(),
      );
    } catch (e) {
      scheduleError.value = 'Gagal memuat data beranda';
    } finally {
      isLoadingSchedule.value = false;
    }
  }

  /// Ambil detail draf, lalu buka form yang sesuai (kuis / tugas).
  Future<void> openDraft(DraftTugasModel d) async {
    if (isOpeningDraft.value) return; // abaikan tap beruntun

    final classId = d.teacherClassId;
    final id = int.tryParse(d.id) ?? 0;

    isOpeningDraft.value = true;

    try {
      if (d.type == 'quiz') {
        final res = await _quizService.getQuizDetail(
          classId: classId,
          quizId: id,
        );

        if (res['success'] != true || res['data'] is! Map) {
          Get.snackbar(
            'Gagal',
            res['message']?.toString() ?? 'Gagal membuka draf kuis.',
          );
          return;
        }

        final quiz = Map<String, dynamic>.from(res['data'] as Map);

        isOpeningDraft.value = false;

        final result = await Get.toNamed(Routes.QUIZ_FORM, arguments: {
          'classId': classId,
          'quizId': id,
          'quiz': quiz,
        });

        if (result == true) fetchHome();
      } else {
        final res = await _assignmentService.getAssignmentDetail(
          classId: classId,
          assignmentId: id,
        );

        if (res['success'] != true || res['data'] is! Map) {
          Get.snackbar(
            'Gagal',
            res['message']?.toString() ?? 'Gagal membuka draf tugas.',
          );
          return;
        }

        final a = TeacherContentDraft.fromJson(
          Map<String, dynamic>.from(res['data'] as Map),
        );

        isOpeningDraft.value = false;

        final result = await Get.toNamed(Routes.ASSIGNMENT_FORM, arguments: {
          'classId': classId,
          'assignmentId': a.id,
          'title': a.title,
          'description': a.description,
          'topicId': a.topicId,
          'topicName': a.topicName,
          'files': a.files,
          'deadline': a.deadline,
          'assignTo': a.assignTo,
          'students': a.students,
          'maxScore': a.maxScore,
        });

        if (result == true) fetchHome();
      }
    } catch (e) {
      Get.snackbar('Gagal', 'Terjadi kesalahan saat membuka draf.');
    } finally {
      isOpeningDraft.value = false;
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

  void increment() => count.value++;
}
