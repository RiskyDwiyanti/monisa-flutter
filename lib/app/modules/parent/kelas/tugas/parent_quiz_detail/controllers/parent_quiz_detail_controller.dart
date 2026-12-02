import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:monisa/app/data/services/parent/parent_content_service.dart';

int _toInt(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;

DateTime? _parseDate(dynamic v) =>
    v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

String _fmtPoint(num? n) {
  if (n == null) return '-';
  return n % 1 == 0 ? n.toInt().toString() : n.toStringAsFixed(1);
}

// ===== MODEL =====
class ParentQuizOption {
  final int id;
  final String text;
  final String? image;
  final bool selected;

  ParentQuizOption({
    required this.id,
    required this.text,
    this.image,
    required this.selected,
  });
}

class ParentQuizQuestion {
  final int id;
  final String question;
  final String type; // multiple_choice | multiple_choice_complex | essay
  final String? image;
  final List<ParentQuizOption> options;
  final String? essayAnswer;
  final num? score;
  final num? maxScore;

  ParentQuizQuestion({
    required this.id,
    required this.question,
    required this.type,
    this.image,
    this.options = const [],
    this.essayAnswer,
    this.score,
    this.maxScore,
  });

  factory ParentQuizQuestion.fromJson(Map<String, dynamic> json) {
    final answer = json['student_answer'] is Map
        ? Map<String, dynamic>.from(json['student_answer'] as Map)
        : <String, dynamic>{};

    final selectedIds = ((answer['selected_option_ids'] as List?) ?? [])
        .map((e) => _toInt(e))
        .toSet();

    return ParentQuizQuestion(
      id: _toInt(json['id']),
      question: (json['question'] ?? '').toString(),
      type: (json['type'] ?? 'multiple_choice').toString(),
      image: json['image']?.toString(),
      options: (json['options'] as List? ?? [])
          .whereType<Map>()
          .map((e) {
        final o = Map<String, dynamic>.from(e);
        final id = _toInt(o['id']);

        return ParentQuizOption(
          id: id,
          text: (o['option_text'] ?? o['option'] ?? '').toString(),
          image: o['image']?.toString(),
          selected: selectedIds.contains(id),
        );
      }).toList(),
      essayAnswer: answer['answer']?.toString(),
      score: num.tryParse(answer['score']?.toString() ?? ''),
      maxScore: num.tryParse(answer['max_score']?.toString() ?? ''),
    );
  }

  bool get isEssay => type == 'essay';
  bool get isMultiple => type == 'multiple_choice_complex';

  String get pointLabel => '${_fmtPoint(score)}/${_fmtPoint(maxScore)} poin';
}

class ParentQuizDetail {
  final String title;
  final num? totalScore;
  final int studentId;
  final String studentName;
  final String? studentPhoto;
  final bool hasAttempt;
  final num? score;
  final DateTime? submittedAt;
  final List<ParentQuizQuestion> questions;

  ParentQuizDetail({
    required this.title,
    this.totalScore,
    required this.studentId,
    required this.studentName,
    this.studentPhoto,
    required this.hasAttempt,
    this.score,
    this.submittedAt,
    this.questions = const [],
  });

  factory ParentQuizDetail.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> asMap(dynamic v) =>
        v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

    final student = asMap(json['student']);
    final quiz = asMap(json['quiz']);
    final attempt = json['attempt'] is Map ? asMap(json['attempt']) : null;

    return ParentQuizDetail(
      title: (quiz['title'] ?? '-').toString().trim(),
      totalScore: num.tryParse(quiz['total_score']?.toString() ?? ''),
      studentId: _toInt(student['id']),
      studentName: (student['name'] ?? '-').toString(),
      studentPhoto: student['photo']?.toString(),
      hasAttempt: attempt != null,
      score: num.tryParse(attempt?['score']?.toString() ?? ''),
      submittedAt: _parseDate(attempt?['submitted_at']),
      questions: (json['questions'] as List? ?? [])
          .whereType<Map>()
          .map((e) => ParentQuizQuestion.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  String get badge => '${_fmtPoint(score)}/${_fmtPoint(totalScore ?? 100)}';

  String? get sentLabel => submittedAt == null
      ? null
      : DateFormat('d MMMM yyyy', 'id_ID').format(submittedAt!);
}

class ParentQuizDetailController extends GetxController {
  final _service = ParentContentService();

  late final int studentId;
  late final int classId;
  late final int quizId;

  final detail = Rxn<ParentQuizDetail>();
  final currentIndex = 0.obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    studentId = args['studentId'] as int? ?? 0;
    classId = args['classId'] as int? ?? 0;
    quizId = args['id'] as int? ?? 0;
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _service.getQuizDetail(
        studentId: studentId,
        classId: classId,
        quizId: quizId,
      );

      if (result['success'] == true) {
        try {
          detail.value = ParentQuizDetail.fromJson(
            Map<String, dynamic>.from(result['data'] as Map),
          );
          currentIndex.value = 0;
        } catch (e) {
          errorMessage.value = 'Format data kuis tidak sesuai.';
        }
      } else {
        errorMessage.value = result['message']?.toString() ?? 'Gagal memuat kuis.';
      }
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan saat memuat data.';
    } finally {
      isLoading.value = false;
    }
  }

  List<ParentQuizQuestion> get questions => detail.value?.questions ?? const [];

  ParentQuizQuestion? get current =>
      questions.isEmpty ? null : questions[currentIndex.value.clamp(0, questions.length - 1)];

  bool get hasPrev => currentIndex.value > 0;
  bool get hasNext => currentIndex.value < questions.length - 1;

  void prev() { if (hasPrev) currentIndex.value--; }
  void next() { if (hasNext) currentIndex.value++; }
  void goTo(int i) => currentIndex.value = i;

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
