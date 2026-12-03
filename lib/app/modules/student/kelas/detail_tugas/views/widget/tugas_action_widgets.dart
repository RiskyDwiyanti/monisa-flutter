import 'package:flutter/material.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

/// Tombol oranye utama. [icon] opsional, [isLoading] menampilkan spinner.
/// Jika [onTap] null, tombol tampil abu-abu dan tidak bisa diklik.
class TugasPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool isLoading;

  const TugasPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onTap == null && !isLoading;

    final Color background;
    if (isDisabled) {
      background = Colors.grey.shade400;
    } else if (isLoading) {
      background = AppColors.Tangerine.withOpacity(0.65);
    } else {
      background = AppColors.Tangerine;
    }

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.black, width: 1),
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: Colors.white, size: 22),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      label,
                      style: AppText.SubHeader_SemiBold
                          .copyWith(color: AppColors.white),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Kotak pemberitahuan sederhana (contoh: tenggat sudah lewat).
class TugasNoticeBox extends StatelessWidget {
  final String message;

  const TugasNoticeBox({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: Text(message, textAlign: TextAlign.center, style: AppText.Body2),
    );
  }
}