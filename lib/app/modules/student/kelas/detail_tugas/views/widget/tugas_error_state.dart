import 'package:flutter/material.dart';
import 'package:monisa/app/theme/app_text.dart';

class TugasErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const TugasErrorState({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center, style: AppText.Body2),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              child: Text('Coba lagi', style: AppText.Body1_SemiBold),
            ),
          ],
        ),
      ),
    );
  }
}