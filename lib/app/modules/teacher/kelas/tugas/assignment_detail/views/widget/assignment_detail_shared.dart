import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:monisa/app/modules/teacher/kelas/class_info/views/widget/info_widgets.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

BoxDecoration detailCardDecoration() => BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.black, width: 1),
    );

String formatDetailDate(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  final time =
      '${d.hour.toString().padLeft(2, '0')}.${d.minute.toString().padLeft(2, '0')}';
  return '${d.day} ${months[d.month - 1]} ${d.year}, $time';
}

/// Judul + badge status (Ditugaskan / Draf).
class DetailTitleRow extends StatelessWidget {
  final String title;
  final bool isPublished;

  const DetailTitleRow({
    super.key,
    required this.title,
    required this.isPublished,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppText.Header2)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: AppColors.black, width: 1),
            ),
            child: Text(
              isPublished ? 'Ditugaskan' : 'Draf',
              style: AppText.Body1_SemiBold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Avatar + nama guru, lalu deskripsi.
class DetailTeacherDescription extends StatelessWidget {
  final String teacherName;
  final String? teacherPhoto;
  final int teacherId;
  final String description;

  const DetailTeacherDescription({
    super.key,
    required this.teacherName,
    required this.teacherPhoto,
    required this.teacherId,
    required this.description,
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
                url: teacherPhoto,
                name: teacherName,
                size: 32,
                color: InfoAvatar.colorFor(teacherId),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(teacherName, style: AppText.Body1_SemiBold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            description.isEmpty ? 'Tidak ada deskripsi.' : description,
            style: AppText.SubHeader_Regular,
          ),
        ],
      ),
    );
  }
}

/// Satu baris info: ikon + "Label: **nilai**".
class DetailInfoLine extends StatelessWidget {
  final String iconAsset;
  final String label;
  final String value;

  const DetailInfoLine({
    super.key,
    required this.iconAsset,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(
          iconAsset, 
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
                TextSpan(text: '$label: '),
                TextSpan(
                  text: value,
                  style: AppText.Body1_SemiBold,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Tombol Edit & Hapus.
class DetailActionButtons extends StatelessWidget {
  final String editLabel;
  final String deleteLabel;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const DetailActionButtons({
    super.key,
    required this.editLabel,
    required this.deleteLabel,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(child: _OutlineButton(label: editLabel, onPressed: onEdit)),
          const SizedBox(width: 12),
          Expanded(
            child: _OutlineButton(label: deleteLabel, onPressed: onDelete),
          ),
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
        padding: const EdgeInsets.symmetric(vertical: 20),
      ),
      child: Text(
        label,
        style: AppText.SubHeader_SemiBold.copyWith(color: AppColors.black),
      ),
    );
  }
}

class DetailDashedDivider extends StatelessWidget {
  const DetailDashedDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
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
    const dashWidth = 8.0;
    const dashSpace = 4.0;
    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}