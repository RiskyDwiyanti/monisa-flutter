import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:monisa/app/modules/teacher/kelas/class_info/views/widget/info_widgets.dart';
import 'package:monisa/app/modules/teacher/kelas/materi/material_detail/views/widget/material_delete_confirm_dialog.dart';
import 'package:monisa/app/utils/file_launcher.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../controllers/material_detail_controller.dart';

class MaterialDetailView extends GetView<MaterialDetailController> {
  const MaterialDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            const _Header(),
            Expanded(child: _Body(controller: controller)),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// HEADER & BODY
// =====================================================================
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: const Icon(Icons.arrow_back, size: 26),
          ),
          const SizedBox(width: 16),
          Text('Detail Materi', style: AppText.Header1),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final MaterialDetailController controller;

  const _Body({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final material = controller.material.value;

      if (controller.isLoading.value && material == null) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.errorMessage.value != null && material == null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              controller.errorMessage.value!,
              textAlign: TextAlign.center,
              style: AppText.Body2,
            ),
          ),
        );
      }

      if (material == null) return const SizedBox.shrink();

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: _MaterialCard(controller: controller, material: material),
      );
    });
  }
}

// =====================================================================
// KARTU MATERI
// =====================================================================
class _MaterialCard extends StatelessWidget {
  final MaterialDetailController controller;
  final dynamic material;

  const _MaterialCard({required this.controller, required this.material});

  @override
  Widget build(BuildContext context) {
    final description = (material.description ?? '').toString();
    final hasFiles = material.files.isNotEmpty;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: Column(
        children: [
          _TitleSection(title: material.title),
          const Divider(height: 1, color: AppColors.black),
          _TeacherSection(
            name: controller.teacherName,
            photo: controller.teacherPhoto,
            teacherId: controller.teacherId,
            description: description,
            uploadedDate: material.uploadedDateLabel,
          ),
          if (hasFiles) ...[
            const _DashedDivider(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: _FileGrid(files: material.files),
            ),
          ],
          const Divider(height: 1, color: AppColors.black),
          _ActionButtons(
            onEdit: controller.onEditTap,
            onDelete: () => showMaterialDeleteConfirmDialog(context, controller),
          ),
        ],
      ),
    );
  }
}

class _TitleSection extends StatelessWidget {
  final String title;

  const _TitleSection({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: Text(title, style: AppText.Header2),
      ),
    );
  }
}

/// Avatar + nama guru, deskripsi, dan tanggal unggah.
class _TeacherSection extends StatelessWidget {
  final String name;
  final String? photo;
  final int teacherId;
  final String description;
  final String uploadedDate;

  const _TeacherSection({
    required this.name,
    required this.photo,
    required this.teacherId,
    required this.description,
    required this.uploadedDate,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InfoAvatar(
                url: photo,
                name: name,
                size: 32,
                color: InfoAvatar.colorFor(teacherId),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(name, style: AppText.Body1_SemiBold)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            description.isEmpty ? 'Tidak ada deskripsi.' : description,
            style: AppText.SubHeader_Regular,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SvgPicture.asset(
                'assets/icons/upload_icon.svg',
                width: 23,
                height: 23,
                color: AppColors.black,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: AppText.Body1_Regular,
                    children: [
                      const TextSpan(text: 'Diunggah pada: '),
                      TextSpan(
                        text: uploadedDate,
                        style: AppText.Body1_SemiBold,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// FILE: preview gambar / ikon dokumen, klik untuk buka di luar aplikasi
// =====================================================================
bool _isImageFile(String value) {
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

class _FileGrid extends StatelessWidget {
  final List files;

  const _FileGrid({required this.files});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      const spacing = 12.0;
      final tileWidth = (constraints.maxWidth - spacing) / 2;

      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: files
            .map<Widget>((f) => _FileTile(file: f, width: tileWidth))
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
    // URL dari API berupa path relatif (/storage/...), jadikan URL penuh.
    final String url = resolveFileUrl(file.url.toString());
    final isImage = _isImageFile(name) || _isImageFile(url);

    return GestureDetector(
      onTap: () => openFileExternally(url),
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
              style: AppText.Body1_Regular,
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

// =====================================================================
// TOMBOL AKSI & DIVIDER
// =====================================================================
class _ActionButtons extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ActionButtons({required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(child: _OutlineButton(label: 'Edit materi', onPressed: onEdit)),
          const SizedBox(width: 12),
          Expanded(child: _OutlineButton(label: 'Hapus materi', onPressed: onDelete)),
        ],
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _OutlineButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: const BorderSide(color: AppColors.black, width: 1),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      child: Text(
        label,
        style: AppText.SubHeader_SemiBold,
      ),
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: CustomPaint(
        size: const Size(double.infinity, 1),
        painter: _DashedLinePainter(),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.black
      ..strokeWidth = 1;

    const dashWidth = 10.0;
    const dashSpace = 6.0;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}