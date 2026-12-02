import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:monisa/app/modules/teacher/kelas/tugas/assignment_detail/views/widget/assignment_info_card.dart';
import 'package:monisa/app/modules/teacher/kelas/tugas/assignment_detail/views/widget/quiz_info_card.dart';
import 'package:monisa/app/modules/teacher/kelas/tugas/assignment_detail/views/widget/submission_tabs_card.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../controllers/assignment_detail_controller.dart';

class AssignmentDetailView extends GetView<AssignmentDetailController> {
  const AssignmentDetailView({super.key});
  int get _maxScore {
    if (controller.type == 'quizzes') {
      final score = controller.quizDetail.value?['total_score'];
      return int.tryParse(score?.toString() ?? '') ?? 100;
    }

    return controller.assignment.value?.maxScore ?? 100;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            const _Header(),
            Expanded(child: _Body(controller: controller, maxScore: () => _maxScore)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
 
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: const Icon(Icons.arrow_back, size: 26),
          ),
          const SizedBox(width: 16),
          Text('Detail Tugas', style: AppText.Header1),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final AssignmentDetailController controller;
  final int Function() maxScore;
 
  const _Body({required this.controller, required this.maxScore});
 
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isQuiz = controller.type == 'quizzes';
      final quiz = controller.quizDetail.value;
      final assignment = controller.assignment.value;
      final hasData = isQuiz ? quiz != null : assignment != null;
 
      if (controller.isLoading.value && !hasData) {
        return const Center(child: CircularProgressIndicator());
      }
 
      if (controller.errorMessage.value != null && !hasData) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              controller.errorMessage.value!,
              textAlign: TextAlign.center,
              style: AppText.Body2,
            ),
          ),
        );
      }
 
      if (!hasData) return const SizedBox.shrink();
 
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          children: [
            if (isQuiz)
              QuizInfoCard(controller: controller, quiz: quiz!)
            else
              AssignmentInfoCard(controller: controller, assignment: assignment),
            const SizedBox(height: 20),
            SubmissionTabsCard(controller: controller, maxScore: maxScore()),
          ],
        ),
      );
    });
  }
}