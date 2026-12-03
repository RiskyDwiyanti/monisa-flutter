import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:monisa/app/data/services/teacher/teacher_assignment_service.dart';
import 'package:monisa/app/modules/teacher/kelas/tugas/assignment_detail/controllers/assignment_detail_controller.dart';

class AssignmentSubmissionDetailController extends GetxController {
  final _service = TeacherAssignmentService();

  late final int classId;
  late final int assignmentId;
  late final String assignmentTitle;
  late final int maxScore;
  late final SubmissionItem submission;

  /// Skor saat ini (ikut berubah setelah guru menilai).
  final score = Rxn<num>();
 
  // State dialog nilai
  final scoreInput = TextEditingController();
  final scoreError = RxnString();
  final isGrading = false.obs;

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments as Map<String, dynamic>? ?? {};
    classId = args['classId'] as int? ?? 0;
    assignmentId = args['assignmentId'] as int? ?? 0;
    assignmentTitle = (args['assignmentTitle'] ?? '-').toString();
    maxScore = args['maxScore'] as int? ?? 100;
    submission = args['submission'] as SubmissionItem;

    score.value = submission.score;
  }

  /// Dipanggil sebelum dialog dibuka: isi ulang input dengan skor saat ini.
  void prepareGrade() {
    final current = score.value;
    scoreInput.text = current == null ? '' : current.toInt().toString();
    scoreError.value = null;
  }

  Future<void> submitGrade() async {
    if (isGrading.value) return;
 
    final value = int.tryParse(scoreInput.text.trim());
 
    if (value == null) {
      scoreError.value = 'Masukkan skor berupa angka.';
      return;
    }
    if (value < 0 || value > maxScore) {
      scoreError.value = 'Skor harus antara 0 dan $maxScore.';
      return;
    }
 
    scoreError.value = null;
    isGrading.value = true;
 
    final result = await _service.gradeSubmission(
      classId: classId,
      assignmentId: assignmentId,
      submissionId: submission.id,
      score: value,
    );
 
    isGrading.value = false;
 
    if (result['success'] == true) {
      score.value = value;
      Get.back(); // tutup dialog
      Get.snackbar(
        'Berhasil',
        result['message']?.toString() ?? 'Nilai tugas berhasil disimpan.',
      );
    } else {
      // Tampilkan error di dalam dialog supaya guru bisa langsung memperbaiki.
      scoreError.value = _errorText(result);
    }
  }

  /// Simpan skor hasil tinjau ulang. Mengembalikan null jika berhasil, atau pesan error jika gagal.
  Future<String?> saveReviewedScore(int value) async {
    try {
      final result = await _service.gradeSubmission(
        classId: classId,
        assignmentId: assignmentId,
        submissionId: submission.id,
        score: value,
      );

      if (result['success'] == true) {
        score.value = value;
        return null;
      }
      return _errorText(result);
    } catch (_) {
      return 'Gagal menyimpan nilai.';
    }
  }

  /// Pesan error API, termasuk error validasi pertama kalau ada.
  String _errorText(Map<String, dynamic> result) {
    final errors = result['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
    }
    return result['message']?.toString() ?? 'Gagal menyimpan nilai.';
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
