import 'package:flutter/material.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';
import 'package:monisa/app/utils/file_launcher.dart';

bool _isImageFile(String value) {
  final lower = value.toLowerCase().split('?').first;
  return lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.png') ||
      lower.endsWith('.gif') ||
      lower.endsWith('.webp');
}

/// Grid 2 kolom untuk lampiran tugas. Tekan untuk membuka di luar aplikasi.
class AssignmentFileGrid extends StatelessWidget {
  final List files;

  const AssignmentFileGrid({super.key, required this.files});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      const spacing = 12.0;
      final tileWidth = (constraints.maxWidth - spacing) / 2;

      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: files
            .map<Widget>((file) => _FileTile(file: file, width: tileWidth))
            .toList(),
      );
    });
  }
}

class _FileTile extends StatelessWidget {
  final dynamic file;
  final double width;

  const _FileTile({required this.file, required this.width});

  @override
  Widget build(BuildContext context) {
    final String name = file.originalName.toString();
    final String url = resolveFileUrl(file.url.toString());
    final isImage = _isImageFile(name) || _isImageFile(url);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openFileExternally(url, fileName: name),
      child: SizedBox(
        width: width,
        child: Column(
          children: [
            Container(
              width: width,
              height: 100,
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
                        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                        loadingBuilder: (_, child, progress) => progress == null
                            ? child
                            : const Center(
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                        errorBuilder: (_, __, ___) =>
                            _FilePlaceholder(name: name),
                      ),
                    )
                  : _FilePlaceholder(name: name),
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
  }
}

class _FilePlaceholder extends StatelessWidget {
  final String name;

  const _FilePlaceholder({required this.name});

  @override
  Widget build(BuildContext context) {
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
}