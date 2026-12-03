import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';
import 'package:monisa/app/utils/file_launcher.dart';

/// Preview gambar di dalam aplikasi. Tekan untuk memperbesar.
class QuizImagePreview extends StatelessWidget {
  final String path;
  final double maxHeight;

  const QuizImagePreview({super.key, required this.path, this.maxHeight = 300});

  @override
  Widget build(BuildContext context) {
    final url = resolveFileUrl(path);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _showFullImage(url),
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.black, width: 1),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: IgnorePointer(
            child: Image.network(
              url,
              key: ValueKey(url),
              width: double.infinity,
              fit: BoxFit.contain,
              webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
              loadingBuilder: (_, child, progress) => progress == null
                  ? child
                  : const SizedBox(
                      height: 120,
                      child: Center(child: CircularProgressIndicator()),
                    ),
              errorBuilder: (_, error, __) {
                debugPrint('Gagal memuat gambar: $url -> $error');
                return SizedBox(
                  height: 80,
                  child: Center(
                    child: Text('Gambar gagal dimuat', style: AppText.Body2),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _showFullImage(String url) {
    Get.dialog(
      Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ),
              Expanded(
                child: InteractiveViewer(
                  maxScale: 4,
                  child: SizedBox.expand(
                    child: IgnorePointer(
                      child: Image.network(
                        url,
                        fit: BoxFit.contain,
                        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}