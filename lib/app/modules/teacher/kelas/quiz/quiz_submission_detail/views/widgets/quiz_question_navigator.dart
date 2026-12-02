import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../../controllers/quiz_submission_detail_controller.dart';

/// Lembar nomor soal dari bawah untuk loncat ke soal tertentu.
void showQuizQuestionNavigator(QuizSubmissionDetailController controller) {
  Get.bottomSheet(
    Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Obx(() => Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(controller.questions.length, (i) {
              final isCurrent = i == controller.currentIndex.value;

              return GestureDetector(
                onTap: () {
                  controller.goTo(i);
                  Get.back();
                },
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isCurrent ? AppColors.Tangerine : AppColors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.black, width: 1),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: AppText.Body1_SemiBold.copyWith(
                      color: isCurrent ? AppColors.white : AppColors.black,
                    ),
                  ),
                ),
              );
            }),
          )),
    ),
    backgroundColor: Colors.transparent,
  );
}