import 'package:flutter/material.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../../controllers/detail_tugas_controller.dart';

/// Kartu "Jawaban kamu": status, nilai, catatan guru, dan file yang dikumpulkan.
class TugasSubmissionCard extends StatelessWidget {
  final TugasDetail detail;
  final TugasSubmission submission;
  final ValueChanged<TugasFile> onOpenFile;

  const TugasSubmissionCard({
    super.key,
    required this.detail,
    required this.submission,
    required this.onOpenFile,
  });

  @override
  Widget build(BuildContext context) {
    final feedback = submission.feedback ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Jawaban kamu', style: AppText.Header2),
          const SizedBox(height: 8),
          Text(
            'Dikumpulkan pada: ${submission.submittedLabel}',
            style: AppText.Body1_Regular,
          ),
          const SizedBox(height: 12),
          if (submission.isGraded) ...[
            Text.rich(
              TextSpan(
                style: AppText.Body1_Regular,
                children: [
                  const TextSpan(text: 'Nilai: '),
                  TextSpan(
                    text: detail.scoreLabel,
                    style: AppText.Body1_SemiBold,
                  ),
                ],
              ),
            ),
            if (feedback.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Catatan guru: $feedback', style: AppText.SubHeader_Regular),
            ],
          ] else
            Text('Menunggu penilaian dari guru.', style: AppText.SubHeader_Regular),
          if (submission.files.isNotEmpty) ...[
            const SizedBox(height: 14),
            ...submission.files.map(
              (f) => _FileTile(file: f, onTap: () => onOpenFile(f)),
            ),
          ],
        ],
      ),
    );
  }
}

class _FileTile extends StatelessWidget {
  final TugasFile file;
  final VoidCallback onTap;

  const _FileTile({required this.file, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            const Icon(Icons.insert_drive_file_outlined, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                file.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.Body2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}