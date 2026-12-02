import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../../controllers/quiz_submission_detail_controller.dart';
import 'quiz_answer_widgets.dart';
import 'quiz_card_style.dart';
import 'quiz_question_navigator.dart';
import 'review_score_dialog.dart';

/// Kartu soal: navigasi, isi soal + jawaban siswa, dan tombol tinjau ulang skor.
class QuizQuestionCard extends StatelessWidget {
  final QuizSubmissionDetailController controller;

  const QuizQuestionCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final q = controller.currentQuestion;

      if (q == null) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: quizCardDecoration(),
          child: Text('Belum ada soal.', style: AppText.Body2),
        );
      }

      return Container(
        width: double.infinity,
        decoration: quizCardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _NavRow(
              hasPrev: controller.hasPrev,
              hasNext: controller.hasNext,
              onPrev: controller.prev,
              onNext: controller.next,
              onGrid: () => showQuizQuestionNavigator(controller),
            ),
            const Divider(height: 1, color: AppColors.black),
            _QuestionBody(
              number: controller.currentIndex.value + 1,
              pointLabel: controller.pointLabel(q),
              question: q,
            ),
            const Divider(height: 1, color: AppColors.black),
            _ReviewButton(onTap: () => showReviewScoreDialog(controller)),
          ],
        ),
      );
    });
  }
}

// ============== NAVIGASI ==============
class _NavRow extends StatelessWidget {
  final bool hasPrev;
  final bool hasNext;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onGrid;

  const _NavRow({
    required this.hasPrev,
    required this.hasNext,
    required this.onPrev,
    required this.onNext,
    required this.onGrid,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _NavButton(icon: Icons.chevron_left, enabled: hasPrev, onTap: onPrev),
          const SizedBox(width: 8),
          _NavButton(icon: Icons.chevron_right, enabled: hasNext, onTap: onNext),
          const Spacer(),
          GestureDetector(
            onTap: onGrid,
            child: SvgPicture.asset(
              'assets/icons/grid_icon.svg',
              height: 40,
              width: 40,
              color: AppColors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _NavButton({required this.icon, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = enabled ? AppColors.black : AppColors.black.withOpacity(0.25);

    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color, width: 1),
        ),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }
}

// ============== ISI SOAL ==============
class _QuestionBody extends StatelessWidget {
  final int number;
  final String pointLabel;
  final QuizQuestionResult question;

  const _QuestionBody({
    required this.number,
    required this.pointLabel,
    required this.question,
  });

  @override
  Widget build(BuildContext context) {
    final q = question;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Pertanyaan no. $number', style: AppText.Header2)),
              Text(pointLabel, style: AppText.Body2),
            ],
          ),
          const SizedBox(height: 20),
          Text(q.question, style: AppText.SubHeader_SemiBold),
          if (q.image != null && q.image!.isNotEmpty) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                q.image!,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ],
          const SizedBox(height: 20),
          if (q.type == 'essay')
            QuizEssayAnswer(answer: q.essayAnswer)
          else
            ...q.options.map(
              (o) => QuizOptionTile(
                option: o,
                multiple: q.type == 'multiple_choice_complex',
              ),
            ),
        ],
      ),
    );
  }
}

// ============== TOMBOL TINJAU ULANG ==============
class _ReviewButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ReviewButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.Tangerine,
            border: Border.all(color: AppColors.black, width: 1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextButton(
            onPressed: onTap,
            child: Text(
              'Tinjau ulang skor',
              style: AppText.SubHeader_SemiBold.copyWith(color: AppColors.white),
            ),
          ),
        ),
      ),
    );
  }
}