import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'package:get/get.dart';
import 'package:monisa/app/modules/teacher/kelas/class_info/views/widget/info_widgets.dart';
import 'package:monisa/app/modules/teacher/kelas/tugas/assignment_submission_detail/views/widgets/grade_score_dialog.dart';
import 'package:monisa/app/modules/teacher/kelas/tugas/assignment_submission_detail/views/widgets/review_assignment_score_dialog.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';
import 'package:monisa/app/utils/file_launcher.dart';

import '../controllers/assignment_submission_detail_controller.dart';

class AssignmentSubmissionDetailView
    extends GetView<AssignmentSubmissionDetailController> {
  const AssignmentSubmissionDetailView({super.key});
  @override
  Widget build(BuildContext context) {
    final submission = controller.submission;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  children: [
                    _buildInfoCard(submission),
                    const SizedBox(height: 20),
                    if (submission.files.isNotEmpty)
                      _buildFilesCard(submission),
                    const SizedBox(height: 20),
                    _buildGradeButton(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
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

  Widget _buildInfoCard(submission) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Text(controller.assignmentTitle, style: AppText.Header2),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(color: AppColors.black, width: 1),
                  ),
                  child: Obx(() => Text(
                        '${controller.score.value ?? '-'}/${controller.maxScore}',
                        style: AppText.Body2,
                      )),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.black),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InfoAvatar(
                      url: null, // belum ada foto siswa di data submission
                      name: submission.studentName,
                      size: 32,
                      color: InfoAvatar.colorFor(submission.studentId),
                    ),
                    const SizedBox(width: 10),
                    Text(submission.studentName, style: AppText.Body1_SemiBold),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/upload_icon.svg',
                      width: 23,
                      height: 23,
                      color: AppColors.black,
                    ),
                    const SizedBox(width: 8),
                    Text.rich(
                      TextSpan(
                        style: AppText.Body1_Regular,
                        children: [
                          const TextSpan(text: 'Dikirim pada: '),
                          TextSpan(
                            text: submission.submittedDateLabel,
                            style: AppText.Body1_SemiBold,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isImageFile(String value) {
    final lower = value.toLowerCase().split('?').first;
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.gif') ||
        lower.endsWith('.webp');
  }

  Widget _buildFilesCard(submission) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: LayoutBuilder(builder: (context, constraints) {
        const spacing = 12.0;
        const tileHeight = 100.0;
        final tileWidth = (constraints.maxWidth - spacing) / 2;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: submission.files.map<Widget>((file) {
            final String name = file.originalName.toString();
            final String url = resolveFileUrl(file.url.toString());
            final isImage = _isImageFile(name) || _isImageFile(url);

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => openFileExternally(url, fileName: name),
              child: SizedBox(
                width: tileWidth,
                child: Column(
                  children: [
                    Container(
                      width: tileWidth,
                      height: tileHeight,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      foregroundDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.black, width: 1),
                      ),
                      child: isImage && url.isNotEmpty
                          ? IgnorePointer(
                              child: Image.network(
                                url,
                                fit: BoxFit.cover,
                                webHtmlElementStrategy:
                                    WebHtmlElementStrategy.prefer,
                                loadingBuilder: (_, child, progress) =>
                                    progress == null
                                        ? child
                                        : const Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                errorBuilder: (_, __, ___) =>
                                    _filePlaceholder(name),
                              ),
                            )
                          : _filePlaceholder(name),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppText.Body2,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      }),
    );
  }

  Widget _filePlaceholder(String name) {
    final dot = name.lastIndexOf('.');
    final ext = dot != -1 && dot < name.length - 1
        ? name.substring(dot + 1).toUpperCase()
        : 'FILE';

    return Container(
      color: AppColors.black.withOpacity(0.03),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.insert_drive_file, size: 32),
            const SizedBox(height: 4),
            Text(ext, style: AppText.Body1_SemiBold),
          ],
        ),
      ),
    );
  }

    Widget _buildGradeButton(BuildContext context) {
    return Obx(() {
      final isGraded = controller.score.value != null;

      return SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: () => isGraded
              ? showReviewAssignmentScoreDialog(controller)
              : showGradeScoreDialog(context, controller),
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: AppColors.Tangerine,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
              side: const BorderSide(color: AppColors.black, width: 1),
            ),
          ),
          child: Text(
            isGraded ? 'Tinjau ulang skor' : 'Nilai tugas',
            style: AppText.Body1_SemiBold.copyWith(color: AppColors.white),
          ),
        ),
      );
    });
  }

}
