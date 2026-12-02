import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

class ParentDetailHeader extends StatelessWidget {
  const ParentDetailHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: const Icon(Icons.arrow_back, size: 26, color: AppColors.black),
          ),
          const SizedBox(width: 16),
          Text('Detail Tugas', style: AppText.Header1),
        ],
      ),
    );
  }
}

/// Foto siswa; kalau tidak ada, inisial dengan warna per siswa.
class ParentAvatar extends StatelessWidget {
  final String? url;
  final String name;
  final int seed;
  final double size;

  const ParentAvatar({
    super.key,
    required this.url,
    required this.name,
    required this.seed,
    this.size = 30,
  });

  static const _colors = [AppColors.Blush, AppColors.Sky, AppColors.Butter];

  @override
  Widget build(BuildContext context) {
    final bg = _colors[seed.abs() % _colors.length];

    final initial = Container(
      color: bg,
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: AppText.Body2.copyWith(fontWeight: FontWeight.w700),
      ),
    );

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: (url != null && url!.isNotEmpty)
          ? Image.network(
              url!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => initial,
            )
          : initial,
    );
  }
}

/// Kartu ringkasan: judul + nilai, lalu siswa dan tanggal dikirim.
class ParentSummaryCard extends StatelessWidget {
  final String title;
  final String badge; // contoh: 95/100
  final String studentName;
  final String? studentPhoto;
  final int studentId;
  final String? sentDate; // null = belum dikumpulkan

  const ParentSummaryCard({
    super.key,
    required this.title,
    required this.badge,
    required this.studentName,
    required this.studentPhoto,
    required this.studentId,
    required this.sentDate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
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
                  child: Text(badge, style: AppText.Body1_SemiBold),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.black),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ParentAvatar(url: studentPhoto, name: studentName, seed: studentId),
                    const SizedBox(width: 12),
                    Expanded(child: Text(studentName, style: AppText.Body1_SemiBold)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/upload_icon.svg',
                      width: 23,
                      height: 23,
                    ),
                    const SizedBox(width: 8),
                    if (sentDate != null)
                      Text.rich(
                        TextSpan(
                          style: AppText.Body1_Regular,
                          children: [
                            const TextSpan(text: 'Dikirim pada: '),
                            TextSpan(
                              text: sentDate,
                              style: AppText.Body1_SemiBold,
                            ),
                          ],
                        ),
                      )
                    else
                      Text('Belum dikumpulkan', style: AppText.Body2),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ParentErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ParentErrorState({super.key, required this.message, required this.onRetry});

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

/// Kotak pemberitahuan bergaris.
class ParentNoticeBox extends StatelessWidget {
  final String message;

  const ParentNoticeBox({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: Text(message, textAlign: TextAlign.center, style: AppText.Body2),
    );
  }
}