import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:monisa/app/modules/parent/widget/parent_detail_widgets.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../controllers/parent_assignment_detail_controller.dart';

class ParentAssignmentDetailView
    extends GetView<ParentAssignmentDetailController> {
  const ParentAssignmentDetailView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ParentDetailHeader(),
            Expanded(
              child: Obx(() {
                final d = controller.detail.value;

                if (controller.isLoading.value && d == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.errorMessage.value != null && d == null) {
                  return ParentErrorState(
                    message: controller.errorMessage.value!,
                    onRetry: controller.fetchDetail,
                  );
                }

                if (d == null) return const SizedBox.shrink();

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    children: [
                      ParentSummaryCard(
                        title: d.title,
                        badge: d.badge,
                        studentName: d.studentName,
                        studentPhoto: d.studentPhoto,
                        studentId: d.studentId,
                        sentDate: d.sentLabel,
                      ),
                      const SizedBox(height: 16),
                      if (!d.hasSubmission)
                        const ParentNoticeBox(
                          message: 'Anak belum mengumpulkan tugas ini.',
                        )
                      else ...[
                        if (d.files.isNotEmpty) _buildFilesCard(d.files),
                        if ((d.feedback ?? '').isNotEmpty) ...[
                          const SizedBox(height: 16),
                          _buildFeedbackCard(d.feedback!),
                        ],
                      ],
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

  // ============== FILE JAWABAN ==============
  Widget _buildFilesCard(List<ParentFileItem> files) {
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
        final tileWidth = (constraints.maxWidth - spacing) / 2;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: files.map((file) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => controller.openFile(file),
              child: SizedBox(
                width: tileWidth,
                child: Column(
                  children: [
                    Container(
                      width: tileWidth,
                      height: 100,
                      clipBehavior: Clip.hardEdge,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.black, width: 1),
                      ),
                      child: (file.isImage && file.url.isNotEmpty)
                          ? IgnorePointer(
                              child: Image.network(
                                file.url,
                                fit: BoxFit.cover,
                                webHtmlElementStrategy:
                                    WebHtmlElementStrategy.prefer,
                                errorBuilder: (_, __, ___) => _buildDocLogo(file),
                              ),
                            )
                          : _buildDocLogo(file),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      file.name,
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

  // Logo format dokumen untuk file yang bukan gambar.
  Widget _buildDocLogo(ParentFileItem file) {
    final style = _docStyleFor(file.extension);

    return Container(
      color: style.color.withOpacity(0.08),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.insert_drive_file, size: 36, color: style.color),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: style.color,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                style.label,
                style: AppText.Body2.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _DocStyle _docStyleFor(String ext) {
    switch (ext) {
      case 'pdf':
        return const _DocStyle('PDF', Color(0xFFD32F2F));
      case 'doc':
      case 'docx':
        return const _DocStyle('DOC', Color(0xFF1976D2));
      case 'xls':
      case 'xlsx':
      case 'csv':
        return const _DocStyle('XLS', Color(0xFF2E7D32));
      case 'ppt':
      case 'pptx':
        return const _DocStyle('PPT', Color(0xFFE65100));
      default:
        return _DocStyle(ext.isEmpty ? 'FILE' : ext.toUpperCase(), const Color(0xFF616161));
    }
  }

  // ============== CATATAN GURU ==============
  Widget _buildFeedbackCard(String feedback) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Catatan guru', style: AppText.Body1_SemiBold),
          const SizedBox(height: 8),
          Text(feedback, style: AppText.Body2),
        ],
      ),
    );
  }
}

class _DocStyle {
  final String label;
  final Color color;

  const _DocStyle(this.label, this.color);
}
