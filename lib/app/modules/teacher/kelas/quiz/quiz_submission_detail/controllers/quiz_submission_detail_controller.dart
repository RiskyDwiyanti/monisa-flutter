import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:monisa/app/data/services/teacher/teacher_quiz_service.dart';

int _toInt(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;
num? _toNum(dynamic v) => num.tryParse(v?.toString() ?? '');

String _fmtPoint(num? n) {
  if (n == null) return '-';
  return n % 1 == 0 ? n.toInt().toString() : n.toStringAsFixed(1);
}

class QuizOptionResult {
  final int id;
  final String text;
  final String? image;
  final bool isCorrect;
  final bool selected;

  QuizOptionResult({
    required this.id,
    required this.text,
    this.image,
    required this.isCorrect,
    required this.selected,
  });

  factory QuizOptionResult.fromJson(Map<String, dynamic> json) => QuizOptionResult(
        id: _toInt(json['id']),
        text: (json['option'] ?? '').toString(),
        image: json['image'] as String?,
        isCorrect: json['is_correct'] == true,
        selected: json['selected'] == true,
      );
}

class QuizQuestionResult {
  final int id;
  final int? answerId;
  final String question;
  final String type;
  final String? image;
  num? score; // bisa diperbarui lewat dialog tinjau ulang
  final num? maxScore;
  final String? essayAnswer;
  final List<QuizOptionResult> options;

  QuizQuestionResult({
    required this.id,
    this.answerId,
    required this.question,
    required this.type,
    this.image,
    this.score,
    this.maxScore,
    this.essayAnswer,
    this.options = const [],
  });

  factory QuizQuestionResult.fromJson(Map<String, dynamic> json) => QuizQuestionResult(
        id: _toInt(json['id']),
        answerId: json['answer_id'] == null ? null : _toInt(json['answer_id']),
        question: (json['question'] ?? '').toString(),
        type: (json['type'] ?? '').toString(),
        image: json['image']?.toString(),
        score: _toNum(json['score']),
        maxScore: _toNum(json['max_score']),
        essayAnswer: json['essay_answer']?.toString(),
        options: (json['options'] as List? ?? [])
            .whereType<Map>()
            .map((e) => QuizOptionResult.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}


class QuizSubmissionDetailController extends GetxController {
  final _service = TeacherQuizService();

  late final int classId;
  late final int quizId;
  late final int attemptId;

  final studentId = 0.obs;
  final studentPhoto = RxnString();
  String get scoreLabel => '${_fmtPoint(score.value)}/${maxScore.value}';

  final isLoading = false.obs;
  final errorMessage = RxnString();

  final quizTitle = ''.obs;
  final studentName = ''.obs;
  final submittedAt = Rxn<DateTime>();
  final score = Rxn<num>();
  final maxScore = 100.obs;
  final questions = <QuizQuestionResult>[].obs;
  final currentIndex = 0.obs;

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    classId = args['classId'] as int? ?? 0;
    quizId = args['quizId'] as int? ?? 0;
    attemptId = args['attemptId'] as int? ?? 0;
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _service.getQuizAttemptDetail(
      classId: classId,
      quizId: quizId,
      attemptId: attemptId,
    );

    if (result['success'] == true) {
      try {
        final data = result['data'] as Map<String, dynamic>;
        final quiz = data['quiz'] is Map
            ? Map<String, dynamic>.from(data['quiz'] as Map)
            : <String, dynamic>{};
        final student = data['student'] is Map
            ? Map<String, dynamic>.from(data['student'] as Map)
            : <String, dynamic>{};

        quizTitle.value = (quiz['title'] ?? '-').toString();
        maxScore.value = _toNum(quiz['max_score'])?.toInt() ?? 100;
        studentName.value = (student['name'] ?? '-').toString();
        studentId.value = _toInt(student['id']);
        studentPhoto.value = student['photo']?.toString();
        submittedAt.value = data['submitted_at'] != null
            ? DateTime.tryParse(data['submitted_at'].toString())
            : null;
        score.value = _toNum(data['score']);

        questions.assignAll(
          (data['questions'] as List? ?? [])
              .whereType<Map>()
              .map((e) => QuizQuestionResult.fromJson(Map<String, dynamic>.from(e)))
              .toList(),
        );
        currentIndex.value = 0;
      } catch (e, st) {
        errorMessage.value = 'Format data pengerjaan tidak sesuai.';
        print('Parse quiz attempt error: $e\n$st');
      }
    } else {
      errorMessage.value = result['message']?.toString();
    }

    isLoading.value = false;
  }

  QuizQuestionResult? get currentQuestion =>
      questions.isEmpty ? null : questions[currentIndex.value];

  bool get hasPrev => currentIndex.value > 0;
  bool get hasNext => currentIndex.value < questions.length - 1;

  void prev() { if (hasPrev) currentIndex.value--; }
  void next() { if (hasNext) currentIndex.value++; }
  void goTo(int i) => currentIndex.value = i;

  String get submittedDateLabel {
    final d = submittedAt.value;
    if (d == null) return '-';
    return DateFormat('d MMMM yyyy', 'id_ID').format(d);
  }

  String pointLabel(QuizQuestionResult q) =>
      '${_fmtPoint(q.score)}/${_fmtPoint(q.maxScore)} poin';

  /// Menyimpan skor hasil tinjau ulang. Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> saveReviewedScore(QuizQuestionResult q, num newScore) async {
    final result = await _service.gradeAnswer(
      classId: classId,
      quizId: quizId,
      attemptId: attemptId,
      answerId: q.answerId!,
      score: newScore,
    );

    if (result['success'] != true) {
      final errors = result['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
      }
      return result['message']?.toString() ?? 'Gagal menyimpan skor.';
    }

    final data = result['data'] is Map
        ? Map<String, dynamic>.from(result['data'] as Map)
        : <String, dynamic>{};

    q.score = _toNum(data['score']) ?? newScore;
    questions.refresh(); // poin soal ini langsung berubah
    score.value = _toNum(data['final_score']) ?? score.value; // nilai di header ikut berubah

    return null;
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
