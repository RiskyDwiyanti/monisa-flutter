import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:monisa/app/modules/student/beranda/home/views/widgets/calendar.dart';
import 'package:monisa/app/modules/student/beranda/home/views/widgets/tugas_card.dart';
import 'package:monisa/app/modules/student/main/controllers/main_controller.dart';
import 'package:monisa/app/routes/app_pages.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.Lychee,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: AppColors.black,
                      width: 1,
                    ),
                  ),
                ),
                child: RefreshIndicator(
                  onRefresh: () => controller.fetchHomeData(silent: true),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(0, 0, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        _buildDaftarTugas(),
                        const SizedBox(height: 24),
                        _buildPresensi(),
                        const SizedBox(height: 24),
                        _buildKalenderKehadiran(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(left: 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 42, 20, 20),
        decoration: BoxDecoration(
          color: AppColors.Lychee,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Obx(() => Text(
                  'Selamat ${controller.getGreeting()}, ${controller.name.value}!',
                  style: AppText.Header1,
                )),
            ),
            GestureDetector(
              onTap: () {
                Get.toNamed(Routes.NOTIFICATION, arguments: {'role': 'student'});
              },
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.black, width: 1.5),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    'assets/icons/bell_icon.svg',
                    width: 22,
                    height: 22,
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDaftarTugas() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ======== HEADER ========
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Daftar Tugas', style: AppText.Header2),
                  GestureDetector(
                    onTap: () {
                      Get.toNamed(Routes.DAFTAR_TUGAS);
                    },
                    child: Text(
                      'Lihat Semua',
                      style: AppText.SubHeader_SemiBold.copyWith(
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text('Yuk kerjakan tugas-tugasmu!', style: AppText.SubHeader_Regular),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          final tasks = controller.tasks;

          // Loading awal (belum ada data sama sekali)
          if (controller.isLoading.value && tasks.isEmpty) {
            return const SizedBox(
              height: 170,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          // Kosong
          if (tasks.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Tidak ada tugas atau kuis yang perlu dikerjakan.',
                style: AppText.Body2,
              ),
            );
          }

          final count = tasks.length > 2 ? 2 : tasks.length;

          // Ada data
          return SizedBox(
            height: 170,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 20, right: 8),
              itemCount: count,
              itemBuilder: (_, i) {
                final t = tasks[i];

                return GestureDetector(
                  onTap: () => controller.openAndRefresh(
                      Routes.DETAIL_TUGAS,
                      arguments: t.toDetailArguments(),
                  ),
                  child: TugasCard(
                    title: t.title,
                    subject: t.subjectName,
                    deadline: t.deadlineLabel,
                    status: t.statusLabel,
                    bgColor: t.bgColor,
                  ),
                );
              },
            ),
          );
        },)
      ],
    );
  }

  Widget _buildPresensi() {
    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Presensi', style: AppText.Header2),
          const SizedBox(height: 4),
          Obx(() => Text(
                controller.presensiHariIni.value != null
                    ? 'Presensimu hari ini sudah tercatat.' : 'Jangan lupa catat presensimu hari ini, ya!',
                style: AppText.SubHeader_Regular,
              )),
          const SizedBox(height: 12),
          Obx(() {
            final p = controller.presensiHariIni.value;
            final open = controller.presensiDibuka.value;
            return _presensiCard(p, open);
          }),
        ],
      ),
    );
  }

  Widget _presensiCard(PresensiHariIni? p, bool open) {
    final done = p != null;
    final canScan = !done && open;

    return Container(
      height: 130,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Row(
          children: [
            // ===== STRIP =====
            Container(
              width: 18,
              decoration: BoxDecoration(
                color: done ? AppColors.Electric : AppColors.Tangerine,
                border: Border(
                  right: BorderSide(color: AppColors.black, width: 1),
                ),
              ),
            ),

            // ===== INFO =====
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (done)
                      RichText(
                        text: TextSpan(children: [
                          TextSpan(text: p.jamShort, style: AppText.Header2),
                          TextSpan(text: ' WIB', style: AppText.Body2),
                        ]),
                      )
                    else
                      Obx(() => RichText(
                            text: TextSpan(children: [
                              TextSpan(
                                text: controller.currentTime.value,
                                style: AppText.Header2,
                              ),
                              TextSpan(text: ' WIB', style: AppText.Body2),
                            ]),
                          )),
                    const SizedBox(height: 6),
                    Text(
                      done
                          ? 'Keterangan: ${p.statusLabel}'
                          : (open ? 'Belum presensi' : 'Presensi belum dibuka'),
                      style: AppText.SubHeader_Regular,
                    ),
                    if (done && p.lampiranUrl != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/icons/attachments_icon.svg',
                            width: 17,
                            height: 17,
                            color: AppColors.black,
                          ),
                          const SizedBox(width: 4),
                          Text('1 Lampiran', style: AppText.Body1_Regular),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // ===== GARIS PUTUS-PUTUS =====
            SizedBox(
              width: 20,
              height: double.infinity,
              child: CustomPaint(painter: _DashedLinePainter()),
            ),

            // ===== TOMBOL QR =====
            GestureDetector(
              onTap: canScan
                  ? () {
                      // TODO: ganti dengan route halaman scan/tambah presensi.
                      // Refresh setelah kembali agar kartu & kalender ikut berubah.
                      Get.toNamed(Routes.SCAN_QR)
                          ?.then((_) => controller.fetchHomeData(silent: true));
                    }
                  : null,
              child: Opacity(
                opacity: canScan || done ? 1 : 0.4,
                child: SizedBox(
                  width: 95,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      done
                          ? const Icon(Icons.check_circle_outline, size: 35)
                          : SvgPicture.asset(
                              'assets/icons/scanner_icon.svg',
                              width: 35,
                              height: 35,
                              color: AppColors.black,
                            ),
                      const SizedBox(height: 8),
                      Text(
                        done ? 'Sudah\nPresensi' : 'Scan QR\nPresensi',
                        textAlign: TextAlign.center,
                        style: AppText.Body1_SemiBold,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKalenderKehadiran() {
    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Kalender Kehadiran', style: AppText.Header2),
              GestureDetector(
                onTap: () {
                  Get.find<MainController>().changeIndex(2);
                },
                child: Text(
                  'Selengkapnya',
                  style: AppText.SubHeader_SemiBold.copyWith(
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('Cek histori kehadiranmu di sini.', style: AppText.SubHeader_Regular),
          const SizedBox(height: 12),
          Calendar(),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.black
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashHeight = 9.0;
    const dashSpace = 6.0;
    double startY = 0;

    while (startY < size.height - 0) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}