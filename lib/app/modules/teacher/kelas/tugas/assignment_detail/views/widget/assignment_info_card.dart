import 'package:flutter/material.dart';
import 'package:monisa/app/theme/app_colors.dart';

import '../../controllers/assignment_detail_controller.dart';
import 'assignment_delete_confirm_dialog.dart';
import 'assignment_detail_shared.dart';
import 'assignment_file_grid.dart';

/// Kartu detail untuk tipe tugas biasa.
class AssignmentInfoCard extends StatelessWidget {
  final AssignmentDetailController controller;
  final dynamic assignment;

  const AssignmentInfoCard({
    super.key,
    required this.controller,
    required this.assignment,
  });

  @override
  Widget build(BuildContext context) {
    final description = (assignment.description ?? '').toString();
    final hasFiles = assignment.files.isNotEmpty;

    return Container(
      width: double.infinity,
      decoration: detailCardDecoration(),
      child: Column(
        children: [
          DetailTitleRow(
            title: assignment.title,
            isPublished: assignment.isPublished,
          ),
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
                DetailInfoLine(
                  iconAsset: 'assets/icons/upload_icon.svg',
                  label: 'Diunggah pada',
                  value: assignment.uploadedDateLabel,
                ),
                if (assignment.deadline != null) ...[
                  const SizedBox(height: 8),
                  DetailInfoLine(
                    iconAsset: 'assets/icons/hourglass_icon.svg',
                    label: 'Tenggat',
                    value: formatDetailDate(assignment.deadline!),
                  ),
                ],
              ],
            ),
          ),
          if (hasFiles) ...[
            const Divider(height: 1, color: AppColors.black),
            Padding(
              padding: const EdgeInsets.all(20),
              child: AssignmentFileGrid(files: assignment.files),
            ),
          ],
          const Divider(height: 1, color: AppColors.black),
          DetailActionButtons(
            editLabel: 'Edit tugas',
            deleteLabel: 'Hapus tugas',
            onEdit: controller.onEditTap,
            onDelete: () =>
                showAssignmentDeleteConfirmDialog(context, controller),
          ),
        ],
      ),
    );
  }
}