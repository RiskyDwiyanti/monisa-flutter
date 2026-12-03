import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:monisa/app/data/services/student/student_quiz_service.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';
import 'package:monisa/app/utils/file_launcher.dart';

int _toInt(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;

String? _parseImage(Map<String, dynamic> json) {
  final raw = (json['image_url'] ?? json['image'])?.toString().trim() ?? '';
  if (raw.isEmpty) return null;
  return resolveFileUrl(raw);
}

// ===== MODEL =====
class KuisOption {
  final int id;
  final String text;
  final String? image;

  KuisOption({required this.id, required this.text, this.image});

  factory KuisOption.fromJson(Map<String, dynamic> json) => KuisOption(
        id: _toInt(json['id']),
        text: (json['option_text'] ?? json['option'] ?? '').toString(),
        image: _parseImage(json),
      );
}

class KuisQuestion {
  final int id;
  final String question;
  final String type; // multiple_choice | multiple_choice_complex | essay
  final String? image;
  final List<KuisOption> options;

  KuisQuestion({
    required this.id,
    required this.question,
    required this.type,
    this.image,
    this.options = const [],
  });

  factory KuisQuestion.fromJson(Map<String, dynamic> json) => KuisQuestion(
        id: _toInt(json['id']),
        question: (json['question'] ?? '').toString(),
        type: (json['type'] ?? 'multiple_choice').toString(),
        image: _parseImage(json),
        options: (json['options'] as List? ?? [])
            .whereType<Map>()
            .map((e) => KuisOption.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );

  bool get isEssay => type == 'essay';
  bool get isMultiple => type == 'multiple_choice_complex' || type == 'pgk';
}

class StudentQuizController extends GetxController {
  final _service = StudentQuizService();

  late final int classId;
  late final int quizId;

  final questions = <KuisQuestion>[].obs;
  final currentIndex = 0.obs;

  // questionId -> id opsi yang dipilih
  final selected = <int, List<int>>{}.obs;
  // questionId -> teks jawaban uraian
  final essayText = <int, String>{}.obs;
  final _essayControllers = <int, TextEditingController>{};

  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    classId = args['classId'] as int? ?? 0;
    quizId = args['quizId'] as int? ?? 0;
    loadQuiz();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    for (final c in _essayControllers.values) {
      c.dispose();
    }
    super.onClose();
  }

  Future<void> loadQuiz() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      // 1. Mulai (atau lanjutkan) pengerjaan
      final start = await _service.startQuiz(classId: classId, quizId: quizId);

      if (start['success'] != true) {
        errorMessage.value = start['message']?.toString() ?? 'Gagal memulai kuis.';
        return;
      }

      // 2. Ambil soal
      final result = await _service.getQuizDetail(classId: classId, quizId: quizId);

      if (result['success'] != true) {
        errorMessage.value = result['message']?.toString() ?? 'Gagal memuat soal.';
        return;
      }

      try {
        final data = Map<String, dynamic>.from(result['data'] as Map);
        questions.assignAll(
          (data['questions'] as List? ?? [])
              .whereType<Map>()
              .map((e) => KuisQuestion.fromJson(Map<String, dynamic>.from(e)))
              .toList(),
        );
        currentIndex.value = 0;

        if (questions.isEmpty) errorMessage.value = 'Kuis ini belum memiliki soal.';
      } catch (e) {
        errorMessage.value = 'Format soal tidak sesuai.';
      }
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan saat memuat kuis.';
    } finally {
      isLoading.value = false;
    }
  }

  // ---------- Navigasi ----------
  KuisQuestion? get current =>
      questions.isEmpty ? null : questions[currentIndex.value];

  bool get hasPrev => currentIndex.value > 0;
  bool get hasNext => currentIndex.value < questions.length - 1;

  void prev() { if (hasPrev) currentIndex.value--; }
  void next() { if (hasNext) currentIndex.value++; }
  void goTo(int i) => currentIndex.value = i;

  // ---------- Jawaban ----------
  void toggleOption(KuisQuestion q, KuisOption o) {
    final list = List<int>.from(selected[q.id] ?? []);

    if (q.isMultiple) {
      list.contains(o.id) ? list.remove(o.id) : list.add(o.id);
    } else {
      list
        ..clear()
        ..add(o.id);
    }

    selected[q.id] = list;
  }

  bool isSelected(KuisQuestion q, KuisOption o) =>
      (selected[q.id] ?? const <int>[]).contains(o.id);

  void setEssay(KuisQuestion q, String text) => essayText[q.id] = text;

  TextEditingController essayControllerFor(KuisQuestion q) {
    return _essayControllers.putIfAbsent(
      q.id,
      () => TextEditingController(text: essayText[q.id] ?? ''),
    );
  }

  bool isAnswered(KuisQuestion q) {
    if (q.isEssay) return (essayText[q.id] ?? '').trim().isNotEmpty;
    return (selected[q.id] ?? const <int>[]).isNotEmpty;
  }

  // ---------- Kirim ----------
  Future<void> onKirimTap() async {
    if (isSubmitting.value || questions.isEmpty) return;

    // API menolak uraian yang kosong, jadi dicek di sini.
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      if (q.isEssay && !isAnswered(q)) {
        goTo(i);
        Get.snackbar('Belum lengkap', 'Soal no. ${i + 1} (uraian) belum diisi.');
        return;
      }
    }

    final unanswered = questions.where((q) => !isAnswered(q)).length;
    final ok = await _confirmSubmit(unanswered);
    if (ok != true) return;

    await _submit();
  }

  Future<void> _submit() async {
    isSubmitting.value = true;

    final answers = questions.map((q) {
      return <String, dynamic>{
        'question_id': q.id,
        'selected_option_ids': q.isEssay ? <int>[] : (selected[q.id] ?? <int>[]),
        'answer': q.isEssay ? (essayText[q.id] ?? '').trim() : null,
      };
    }).toList();

    final result = await _service.submitQuiz(
      classId: classId,
      quizId: quizId,
      answers: answers,
    );

    isSubmitting.value = false;

    if (result['success'] == true) {
      Get.back(result: true); // detail tugas memuat ulang
      Get.snackbar('Berhasil', result['message']?.toString() ?? 'Kuis dikumpulkan.');
    } else {
      Get.snackbar('Gagal', _errorText(result));
    }
  }

  String _errorText(Map<String, dynamic> result) {
    final errors = result['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
    }
    return result['message']?.toString() ?? 'Gagal mengumpulkan kuis.';
  }

  Future<bool?> _confirmSubmit(int unanswered) {
    return Get.dialog<bool>(
      Dialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.black, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kirim jawaban?', style: AppText.SubHeader_SemiBold),
              const SizedBox(height: 12),
              Text(
                unanswered > 0
                    ? 'Masih ada $unanswered soal yang belum dijawab. Jawaban tidak dapat diubah setelah dikirim.'
                    : 'Pastikan kamu sudah yakin dengan jawabanmu.',
                style: AppText.Body2,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(result: false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: AppColors.black, width: 1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text('Batal',
                          style: AppText.SubHeader_SemiBold
                              .copyWith(color: AppColors.black)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(result: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.Tangerine,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppColors.black, width: 1),
                        ),
                      ),
                      child: Text('Kirim',
                          style: AppText.SubHeader_SemiBold
                              .copyWith(color: AppColors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

}
