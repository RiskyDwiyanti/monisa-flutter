import 'package:flutter/material.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

bool _isImageFile(String name) {
  final lower = name.toLowerCase();
  return lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.png');
}

/// Grid 2 kolom untuk lampiran tugas.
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
            .map((file) => _FileTile(file: file, width: tileWidth))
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
    final isImage =
        _isImageFile(file.originalName) || _isImageFile(file.url);

    return SizedBox(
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
            child: isImage && file.url.isNotEmpty
                ? Image.network(
                    file.url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const _FilePlaceholder(),
                  )
                : const _FilePlaceholder(),
          ),
          const SizedBox(height: 4),
          Text(
            file.originalName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppText.Body2,
          ),
        ],
      ),
    );
  }
}

class _FilePlaceholder extends StatelessWidget {
  const _FilePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.black.withOpacity(0.03),
      child: const Center(child: Icon(Icons.insert_drive_file, size: 28)),
    );
  }
}