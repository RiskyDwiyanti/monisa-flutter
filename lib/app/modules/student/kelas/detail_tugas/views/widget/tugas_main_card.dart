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

  const TugasMainCard({
    super.key,
    required this.detail,
    required this.guruFade,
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