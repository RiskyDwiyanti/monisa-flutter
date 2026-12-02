import 'package:flutter/material.dart';
import 'package:monisa/app/theme/app_colors.dart';

import '../../controllers/assignment_detail_controller.dart';
import 'assignment_delete_confirm_dialog.dart';
import 'assignment_detail_shared.dart';

/// Kartu detail untuk tipe kuis.
class QuizInfoCard extends StatelessWidget {
  final AssignmentDetailController controller;
  final Map<String, dynamic> quiz;

  const QuizInfoCard({
    super.key,
    required this.controller,
    required this.quiz,
  });

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }

  @override
  Widget build(BuildContext context) {
    final title = quiz['title']?.toString() ?? '-';
    final description = quiz['description']?.toString() ?? '';
    final isPublished = quiz['is_published'] == true;
    final createdDate = _parseDate(quiz['created_at']);
    final deadline = _parseDate(quiz['deadline']);

    return Container(
      width: double.infinity,
      decoration: detailCardDecoration(),
      child: Column(
        children: [
          DetailTitleRow(title: title, isPublished: isPublished),
          const Divider(height: 1, color: AppColors.black),
          DetailTeacherDescription(
            teacherName: controller.teacherName,
            teacherPhoto: controller.teacherPhoto,
            teacherId: controller.teacherId,
            description: description,
          ),
          const DetailDashedDivider(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                if (createdDate != null)
                  DetailInfoLine(
                    iconAsset: 'assets/icons/upload_icon.svg',
                    label: 'Diunggah pada',
                    value: formatDetailDate(createdDate),
                  ),
                if (deadline != null) ...[
                  const SizedBox(height: 8),
                  DetailInfoLine(
                    iconAsset: 'assets/icons/hourglass_icon.svg',
                    label: 'Tenggat',
                    value: formatDetailDate(deadline),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.black),
          DetailActionButtons(
            editLabel: 'Edit kuis',
            deleteLabel: 'Hapus kuis',
            onEdit: controller.onEditTap,
            onDelete: () =>
                showAssignmentDeleteConfirmDialog(context, controller),
          ),
        ],
      ),
    );
  }
}