import 'package:flutter/material.dart';
import 'package:monisa/app/utils/file_launcher.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

bool _isImage(String value) {
  final lower = value.toLowerCase().split('?').first;
  return lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.png') ||
      lower.endsWith('.webp');
}

String _extensionLabel(String name) {
  final dot = name.lastIndexOf('.');
  if (dot == -1 || dot == name.length - 1) return '';
  return name.substring(dot + 1).toUpperCase();
}

/// Kartu berisi file jawaban siswa. Gambar tampil sebagai preview,
/// selain gambar tampil ikon dokumen + ekstensi. Klik untuk buka di luar app.
class SubmissionFilesCard extends StatelessWidget {
  final List files;

  const SubmissionFilesCard({super.key, required this.files});

  @override
  Widget build(BuildContext context) {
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
          children: files
              .map<Widget>((f) => _FileTile(file: f, width: tileWidth))
              .toList(),
        );
      }),
    );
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
    final isImage = _isImage(name) || _isImage(url);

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
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.black, width: 1),
              ),
              child: isImage && url.isNotEmpty
                  ? Image.network(
                      url,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => _DocumentPreview(name: name),
                    )
                  : _DocumentPreview(name: name),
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

class _DocumentPreview extends StatelessWidget {
  final String name;

  const _DocumentPreview({required this.name});

  @override
  Widget build(BuildContext context) {
    final ext = _extensionLabel(name);

    return Container(
      color: AppColors.black.withOpacity(0.03),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.insert_drive_file_outlined, size: 32),
            if (ext.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(ext, style: AppText.Body1_SemiBold),
            ],
          ],
        ),
      ),
    );
  }
}