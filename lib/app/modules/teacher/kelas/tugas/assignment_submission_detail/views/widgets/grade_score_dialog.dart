import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../../controllers/assignment_submission_detail_controller.dart';

/// Dialog "Tinjau ulang skor": input skor / skor maksimal + tombol Konfirmasi.
Future<void> showGradeScoreDialog(
  BuildContext context,
  AssignmentSubmissionDetailController controller,
) {
  controller.prepareGrade();

  return showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.4),
    builder: (_) => _GradeScoreDialog(controller: controller),
  );
}

class _GradeScoreDialog extends StatelessWidget {
  final AssignmentSubmissionDetailController controller;

  const _GradeScoreDialog({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.black, width: 1),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Header(onClose: () => Get.back()),
            const Divider(height: 1, color: AppColors.black),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ScoreRow(controller: controller),
                  _ErrorText(controller: controller),
                  const SizedBox(height: 16),
                  _ConfirmButton(controller: controller),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onClose;

  const _Header({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: Text('Tinjau ulang skor', style: AppText.SubHeader_Regular),
          ),
          GestureDetector(
            onTap: onClose,
            child: const Icon(Icons.close, size: 24),
          ),
        ],
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final AssignmentSubmissionDetailController controller;

  const _ScoreRow({required this.controller});

  @override
  Widget build(BuildContext context) {
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
      borderSide: BorderSide(color: AppColors.black, width: 1),
    );

    return Row(
      children: [
        // Skor yang diinput guru
        Expanded(
          child: TextField(
            controller: controller.scoreInput,
            autofocus: true,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            style: AppText.Body1_Regular,
            onChanged: (_) => controller.scoreError.value = null,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 14),
              enabledBorder: border,
              focusedBorder: border,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('/', style: AppText.Body1_Regular),
        ),
        // Skor maksimal (tidak bisa diubah)
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.black.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Text('${controller.maxScore}', style: AppText.Body1_Regular),
          ),
        ),
      ],
    );
  }
}

class _ErrorText extends StatelessWidget {
  final AssignmentSubmissionDetailController controller;

  const _ErrorText({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final error = controller.scoreError.value;
      if (error == null) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            error,
            style: AppText.Body2.copyWith(color: Colors.red),
          ),
        ),
      );
    });
  }
}

class _ConfirmButton extends StatelessWidget {
  final AssignmentSubmissionDetailController controller;

  const _ConfirmButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loading = controller.isGrading.value;

      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: loading ? null : controller.submitGrade,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: AppColors.Tangerine,
            disabledBackgroundColor: AppColors.Tangerine.withOpacity(0.6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: AppColors.black, width: 1),
            ),
          ),
          child: loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.white,
                  ),
                )
              : Text(
                  'Konfirmasi',
                  style: AppText.Body1_SemiBold.copyWith(
                    color: AppColors.white,
                  ),
                ),
        ),
      );
    });
  }
}