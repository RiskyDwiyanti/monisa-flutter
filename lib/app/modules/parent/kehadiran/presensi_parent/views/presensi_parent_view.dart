import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:monisa/app/modules/parent/kehadiran/presensi_parent/views/widget/calendar_presensi_parent.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';
import 'dart:math' as math;

import '../controllers/presensi_parent_controller.dart';

class PresensiParentView extends GetView<PresensiParentController> {
  const PresensiParentView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 16),
                    _buildInfoCards(),
                    const SizedBox(height: 16),
                    CalendarPresensiParent(),
                    const SizedBox(height: 16),
                    _buildRekap(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ======================= HEADER =========================
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 40, bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Presensi', style: AppText.Header1),
        ],
      ),
    );
  }

  // ======================= INFO CARDS =========================
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.black, width: 1),
    );
  }

  Widget _buildInfoCards() {
    return Obx(() {
      // 1. Loading
      if (controller.isLoadingLatestAttendance.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: CircularProgressIndicator()),
        );
      }

      final info = controller.infoPresensi.value;

      // 2. Belum ada data presensi
      if (info == null) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(),
          child: Text(
            'Belum ada data presensi',
            style: AppText.Body1_Regular,
          ),
        );
      }

      // 3. Data ada
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Kartu kiri: hari, tanggal, kelas
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: _cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(controller.hariIni, style: AppText.Header2),
                    const SizedBox(height: 2),
                    Text(
                      controller.tanggalHariIni,
                      style: AppText.SubHeader_SemiBold,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      controller.lokasiKelas,
                      style: AppText.Body1_Regular,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Kartu kanan: jam, keterangan, lampiran
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: _cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: controller.waktuMasuk,
                        style: AppText.Header2,
                        children: [
                          if (info.jam != null)
                            TextSpan(
                              text: ' WIB',
                              style: AppText.SubHeader_Regular,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Keterangan: ${controller.keterangan}',
                      style: AppText.Body1_Regular,
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: controller.jumlahLampiran > 0
                          ? controller.openLampiran
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.attach_file, size: 16),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                '${controller.jumlahLampiran} Lampiran',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.Body1_Regular.copyWith(
                                  decoration: controller.jumlahLampiran > 0
                                      ? TextDecoration.underline
                                      : TextDecoration.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  // ======================= REKAP KEHADIRAN =========================
  Widget _buildRekap() {
    final total = controller.rekapTotal;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: Column(
        children: [
          // Header orange
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: const BoxDecoration(
              color: AppColors.Tangerine,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rekap Kehadiran',
                  style: AppText.Header2.copyWith(color: AppColors.white),
                ),
                Obx(() => GestureDetector(
                  onTap: _showSemesterPicker,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Text(
                          controller.selectedSemester.value,
                          style: AppText.body_grafik,
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.keyboard_arrow_down, size: 18),
                      ],
                    ),
                  ),
                )),
              ],
            ),
          ),

          // Donut + Legend
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Donut chart
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CustomPaint(
                    painter: _DonutPainter(controller: controller, total: total),
                  ),
                ),
                const SizedBox(width: 24),
                // Legend
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _legendItem(const Color(0xFF3D52D5), 'Hadir: ${controller.rekapHadir} hari'),
                    _legendItem(const Color(0xFFB0B8D1), 'Izin: ${controller.rekapIzin} hari'),
                    _legendItem(AppColors.Tangerine, 'Sakit: ${controller.rekapSakit} hari'),
                    _legendItem(const Color(0xFFE8C84A), 'Alpha: ${controller.rekapAlpha} hari'),
                    _legendItem(const Color(0xFFE8607A), 'Libur: ${controller.rekapLibur} hari'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(label, style: AppText.Body2),
        ],
      ),
    );
  }

  void _showSemesterPicker() {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Pilih Semester', style: AppText.Header2),
            const SizedBox(height: 12),
            ...controller.semesterList.map((s) => ListTile(
              title: Text(s, style: AppText.Body1_SemiBold),
              trailing: Obx(() => controller.selectedSemester.value == s
                  ? const Icon(Icons.check, color: AppColors.Tangerine)
                  : const SizedBox()),
              onTap: () {
                controller.selectedSemester.value = s;
                Get.back();
              },
            )),
          ],
        ),
      ),
    );
  }

}

// ======================= DONUT PAINTER =========================
class _DonutPainter extends CustomPainter {
  final PresensiParentController controller;
  final int total;

  _DonutPainter({required this.controller, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 22.0;
    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    final segments = [
      (controller.rekapHadir, AppColors.Electric),
      (controller.rekapIzin, AppColors.Sky),
      (controller.rekapSakit, AppColors.Tangerine),
      (controller.rekapAlpha, AppColors.Butter),
      (controller.rekapLibur, AppColors.Blush),
    ];

    double startAngle = -math.pi / 2;
    const gap = 0.03;

    for (final seg in segments) {
      final sweep = (seg.$1 / total) * 2 * math.pi - gap;
      if (sweep <= 0) continue;
      final paint = Paint()
        ..color = seg.$2
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep + gap;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => false;
}