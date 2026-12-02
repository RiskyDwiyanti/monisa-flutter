import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../../controllers/quiz_submission_detail_controller.dart';

Future<void> showReviewScoreDialog(QuizSubmissionDetailController controller) async {
  final q = controller.currentQuestion;
  if (q == null) return;

  if (q.answerId == null || q.maxScore == null) {
    Get.snackbar('Tidak bisa ditinjau', 'Data jawaban untuk soal ini tidak lengkap.');
    return;
  }

  await Get.dialog(_ReviewScoreDialog(question: q, controller: controller));
}

String _fmt(num n) {
  if (n % 1 == 0) return n.toInt().toString();
  return n.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
}

class _ReviewScoreDialog extends StatefulWidget {
  final QuizQuestionResult question;
  final QuizSubmissionDetailController controller;

  const _ReviewScoreDialog({required this.question, required this.controller});

  @override
  State<_ReviewScoreDialog> createState() => _ReviewScoreDialogState();
}

class _ReviewScoreDialogState extends State<_ReviewScoreDialog> {
  late final TextEditingController _input;
  bool _saving = false;
  String? _error;

  num get _max => widget.question.maxScore!;

  @override
  void initState() {
    super.initState();
    final current = widget.question.score;
    _input = TextEditingController(text: current == null ? '' : _fmt(current));
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = num.tryParse(_input.text.trim().replaceAll(',', '.'));

    if (value == null) {
      setState(() => _error = 'Masukkan nilai berupa angka.');
      return;
    }

    if (value < 0 || value > _max) {
      setState(() => _error = 'Nilai harus antara 0 dan ${_fmt(_max)}.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final error = await widget.controller.saveReviewedScore(widget.question, value);
    if (!mounted) return;

    if (error == null) {
      Get.back();
      Get.snackbar('Berhasil', 'Skor berhasil diperbarui.');
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.black, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ===== HEADER =====
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
            child: Row(
              children: [
                Expanded(child: Text('Tinjau ulang skor', style: AppText.Body1_Regular)),
                GestureDetector(
                  onTap: _saving ? null : () => Get.back(),
                  child: const Icon(Icons.close, size: 24, color: AppColors.black),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.black),

          // ===== ISI =====
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _scoreField()),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('/'),
                    ),
                    Expanded(child: _maxBox()),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _error!,
                      style: AppText.Body2.copyWith(color: Colors.red.shade700),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.Tangerine,
                      disabledBackgroundColor: AppColors.Tangerine.withOpacity(0.65),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppColors.black, width: 1),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.white,
                            ),
                          )
                        : Text(
                            'Konfirmasi',
                            style: AppText.SubHeader_SemiBold
                                .copyWith(color: AppColors.white),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Kolom skor yang bisa diubah
  Widget _scoreField() {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.black, width: 1),
    );

    return TextField(
      controller: _input,
      enabled: !_saving,
      autofocus: true,
      textAlign: TextAlign.center,
      style: AppText.Body1_Regular,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      onSubmitted: (_) => _submit(),
      decoration: InputDecoration(
        hintText: '0',
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        disabledBorder: border,
      ),
    );
  }

  // Kolom nilai maksimal (tidak bisa diubah)
  Widget _maxBox() {
    return Container(
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD0D0D0), width: 1),
      ),
      child: Text(_fmt(_max), style: AppText.Body1_Regular),
    );
  }
}