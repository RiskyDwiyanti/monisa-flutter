import 'package:flutter/material.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../../controllers/quiz_submission_detail_controller.dart';

/// Satu pilihan jawaban. Yang dipilih siswa berwarna oranye.
/// [multiple] = soal pilihan ganda kompleks: kotak centang di kiri.
/// Pilihan ganda biasa: tanda centang di kanan.
class QuizOptionTile extends StatelessWidget {
  final QuizOptionResult option;
  final bool multiple;

  const QuizOptionTile({super.key, required this.option, this.multiple = false});

  @override
  Widget build(BuildContext context) {
    final selected = option.selected;
    final fg = selected ? AppColors.white : AppColors.black;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: selected ? AppColors.Tangerine : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: Row(
        children: [
          if (multiple) ...[
            Icon(
              selected ? Icons.check_box_outlined : Icons.check_box_outline_blank,
              size: 22,
              color: fg,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(option.text, style: AppText.Body1_Regular.copyWith(color: fg)),
                if (option.image != null && option.image!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      option.image!,
                      height: 100,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!multiple && selected) Icon(Icons.check, size: 20, color: fg),
        ],
      ),
    );
  }
}

/// Jawaban uraian siswa (hanya dibaca).
class QuizEssayAnswer extends StatelessWidget {
  final String? answer;

  const QuizEssayAnswer({super.key, required this.answer});

  @override
  Widget build(BuildContext context) {
    final text = (answer == null || answer!.trim().isEmpty)
        ? 'Siswa tidak menjawab.'
        : answer!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: Text(text, style: AppText.Body1_Regular),
    );
  }
}