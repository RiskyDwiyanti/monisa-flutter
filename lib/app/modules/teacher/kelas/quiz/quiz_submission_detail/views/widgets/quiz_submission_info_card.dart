import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:monisa/app/modules/teacher/kelas/class_info/views/widget/info_widgets.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../../controllers/quiz_submission_detail_controller.dart';
import 'quiz_card_style.dart';

/// Kartu ringkasan: judul + nilai, lalu siswa dan tanggal dikirim.
class QuizSubmissionInfoCard extends StatelessWidget {
  final QuizSubmissionDetailController controller;

  const QuizSubmissionInfoCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final studentId = controller.studentId.value;

      return Container(
        width: double.infinity,
        decoration: quizCardDecoration(),
        child: Column(
          children: [
            _TitleRow(
              title: controller.quizTitle.value,
              badge: controller.scoreLabel,
            ),
            const Divider(height: 1, color: AppColors.black),
            _StudentRow(
              name: controller.studentName.value,
              photo: controller.studentPhoto.value,
              color: InfoAvatar.colorFor(studentId),
              submittedDate: controller.submittedDateLabel,
            ),
          ],
        ),
      );
    });
  }
}

class _TitleRow extends StatelessWidget {
  final String title;
  final String badge;

  const _TitleRow({required this.title, required this.badge});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppText.Header2)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: AppColors.black, width: 1),
            ),
            child: Text(badge, style: AppText.Body1_SemiBold),
          ),
        ],
      ),
    );
  }
}

class _StudentRow extends StatelessWidget {
  final String name;
  final String? photo;
  final Color color;
  final String submittedDate;

  const _StudentRow({
    required this.name,
    required this.photo,
    required this.color,
    required this.submittedDate,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InfoAvatar(url: photo, name: name, size: 32, color: color),
              const SizedBox(width: 10),
              Expanded(child: Text(name, style: AppText.Body1_SemiBold)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SvgPicture.asset(
                'assets/icons/upload_icon.svg',
                height: 23,
                width: 23,
                color: AppColors.black,
              ),
              const SizedBox(width: 8),
              Text.rich(
                TextSpan(
                  style: AppText.Body1_Regular,
                  children: [
                    const TextSpan(text: 'Dikirim pada: '),
                    TextSpan(
                      text: submittedDate,
                      style: AppText.Body1_SemiBold,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}