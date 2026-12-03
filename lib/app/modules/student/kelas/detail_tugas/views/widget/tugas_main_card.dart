import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../../controllers/detail_tugas_controller.dart';

/// Kartu utama: judul + status, guru, deskripsi, dan info tanggal.
/// [guruFade] menganimasikan bagian guru (menghilang saat form upload muncul).
class TugasMainCard extends StatelessWidget {
  final TugasDetail detail;
  final Animation<double> guruFade;
  final ValueChanged<TugasFile> onOpenFile;

  const TugasMainCard({
    super.key,
    required this.detail,
    required this.guruFade,
    required this.onOpenFile,
  });

  @override
  Widget build(BuildContext context) {
    final desc = detail.description;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TitleRow(detail: detail),
          const Divider(color: Colors.black, height: 1, thickness: 1),
          _TeacherSection(detail: detail, fade: guruFade),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              desc.isEmpty ? 'Tidak ada deskripsi.' : desc,
              style: AppText.SubHeader_Regular,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 1),
            child: _DashedDivider(),
          ),
          _MetaSection(detail: detail),
          if (detail.files.isNotEmpty) ...[
            const _DashedDivider(),
            _FileGrid(files: detail.files, onOpenFile: onOpenFile),
          ],
        ],
      ),
    );
  }
}

// ============== JUDUL + STATUS ==============
class _TitleRow extends StatelessWidget {
  final TugasDetail detail;

  const _TitleRow({required this.detail});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(detail.title, style: AppText.Header2)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black, width: 1),
            ),
            child: Text(detail.statusLabel, style: AppText.Body1_SemiBold),
          ),
        ],
      ),
    );
  }
}

// ============== GURU ==============
class _TeacherSection extends StatelessWidget {
  final TugasDetail detail;
  final Animation<double> fade;

  const _TeacherSection({required this.detail, required this.fade});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: fade,
      builder: (context, child) => Opacity(
        opacity: fade.value,
        child: SizeTransition(
          sizeFactor: fade,
          axisAlignment: -1,
          child: child,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Row(
          children: [
            _TeacherAvatar(
              name: detail.teacherName,
              photoUrl: detail.teacherAvatarUrl,
              avatarColor: detail.avatarColor,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(detail.teacherName, style: AppText.Body1_SemiBold),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeacherAvatar extends StatelessWidget {
  final String name;
  final String photoUrl;
  final Color avatarColor;

  const _TeacherAvatar({
    required this.name,
    required this.photoUrl,
    required this.avatarColor,
  });

  @override
  Widget build(BuildContext context) {
    ImageProvider? image;
    if (photoUrl.startsWith('http')) {
      image = NetworkImage(photoUrl);
    } else if (photoUrl.isNotEmpty) {
      image = AssetImage(photoUrl); // tetap mendukung aset lokal
    }

    return CircleAvatar(
      radius: 18,
      backgroundColor: avatarColor,
      backgroundImage: image,
      onBackgroundImageError: image == null ? null : (_, __) {},
      child: image == null
          ? Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: AppText.Body1_SemiBold,
            )
          : null,
    );
  }
}

// ============== INFO TANGGAL ==============
class _MetaSection extends StatelessWidget {
  final TugasDetail detail;

  const _MetaSection({required this.detail});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _MetaRow(
            icon: 'assets/icons/share_icon.svg',
            label: 'Diunggah pada:',
            value: detail.uploadedLabel,
          ),
          if (detail.deadlineLabel != null) ...[
            const SizedBox(height: 10),
            _MetaRow(
              icon: 'assets/icons/hourglass_icon.svg',
              label: 'Tenggat:',
              value: detail.deadlineLabel!,
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final String icon;
  final String label;
  final String value;

  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(icon, width: 23, height: 23),
        const SizedBox(width: 8),
        Text(label, style: AppText.Body1_Regular),
        const SizedBox(width: 4),
        Flexible(child: Text(value, style: AppText.Body1_SemiBold)),
      ],
    );
  }
}

// ============== GARIS PUTUS-PUTUS ==============
class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      const dashWidth = 9.0;
      const dashSpace = 4.0;
      final count =
          (constraints.constrainWidth() / (dashWidth + dashSpace)).floor();

      return Row(
        children: List.generate(
          count,
          (_) => Padding(
            padding: const EdgeInsets.only(right: dashSpace),
            child: Container(width: dashWidth, height: 1, color: AppColors.black),
          ),
        ),
      );
    });
  }
}

// ============== LAMPIRAN FILE ==============
class _FileGrid extends StatelessWidget {
  final List<TugasFile> files;
  final ValueChanged<TugasFile> onOpenFile;

  const _FileGrid({required this.files, required this.onOpenFile});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(23, 24, 23, 24),
      child: LayoutBuilder(builder: (context, constraints) {
        const spacing = 12.0;
        final width = (constraints.maxWidth - spacing) / 2;

        return Wrap(
          spacing: spacing,
          runSpacing: 16,
          children: files
              .map((f) => SizedBox(
                    width: width,
                    child: _FileThumb(file: f, onTap: () => onOpenFile(f)),
                  ))
              .toList(),
        );
      }),
    );
  }
}

class _FileThumb extends StatelessWidget {
  final TugasFile file;
  final VoidCallback onTap;

  const _FileThumb({required this.file, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 100,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.black, width: 1),
            ),
            child: file.isImage && file.url.isNotEmpty
                ? Image.network(
                    file.url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder(),
                  )
                : _placeholder(),
          ),
          const SizedBox(height: 8),
          Text(
            file.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppText.Body1_Regular,
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    final (color, label) = switch (file.extension) {
      'pdf' => (const Color(0xFFD32F2F), 'PDF'),
      'doc' || 'docx' => (const Color(0xFF1976D2), 'DOC'),
      'xls' || 'xlsx' || 'csv' => (const Color(0xFF2E7D32), 'XLS'),
      'ppt' || 'pptx' => (const Color(0xFFE65100), 'PPT'),
      _ => (const Color(0xFF616161), 'FILE'),
    };

    return Container(
      color: color.withOpacity(0.08),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.insert_drive_file, size: 40, color: color),
          Text(label, style: AppText.Body1_SemiBold.copyWith(color: color)),
        ],
      ),
    );
  }
}