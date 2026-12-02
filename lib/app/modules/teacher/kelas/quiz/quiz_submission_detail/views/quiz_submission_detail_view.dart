import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:monisa/app/modules/teacher/kelas/quiz/quiz_submission_detail/views/widgets/quiz_question_card.dart';
import 'package:monisa/app/modules/teacher/kelas/quiz/quiz_submission_detail/views/widgets/quiz_submission_header.dart';
import 'package:monisa/app/modules/teacher/kelas/quiz/quiz_submission_detail/views/widgets/quiz_submission_info_card.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../controllers/quiz_submission_detail_controller.dart';

class QuizSubmissionDetailView extends GetView<QuizSubmissionDetailController> {
  const QuizSubmissionDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            const QuizSubmissionHeader(),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.questions.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.errorMessage.value != null &&
                    controller.questions.isEmpty) {
                  return _ErrorMessage(message: controller.errorMessage.value!);
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    children: [
                      QuizSubmissionInfoCard(controller: controller),
                      const SizedBox(height: 20),
                      QuizQuestionCard(controller: controller),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  final String message;

  const _ErrorMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Text(message, textAlign: TextAlign.center, style: AppText.Body2),
      ),
    );
  }
}