import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:monisa/app/modules/student/kelas/detail_tugas/controllers/detail_tugas_controller.dart';
import 'package:monisa/app/modules/student/kelas/detail_tugas/controllers/tambah_tugas_controller.dart';
import 'package:monisa/app/modules/student/kelas/detail_tugas/views/widget/detail_tugas_header.dart';
import 'package:monisa/app/modules/student/kelas/detail_tugas/views/widget/tugas_action_widgets.dart';
import 'package:monisa/app/modules/student/kelas/detail_tugas/views/widget/tugas_error_state.dart';
import 'package:monisa/app/modules/student/kelas/detail_tugas/views/widget/tugas_main_card.dart';
import 'package:monisa/app/modules/student/kelas/detail_tugas/views/widget/tugas_spring_curve.dart';
import 'package:monisa/app/modules/student/kelas/detail_tugas/views/widget/tugas_submission_card.dart';
import 'package:monisa/app/modules/student/kelas/detail_tugas/views/widget/tugas_upload_section.dart';
import 'package:monisa/app/theme/app_colors.dart';

// import '../controllers/detail_tugas_controller.dart';
// import '../controllers/tambah_tugas_controller.dart';

class DetailTugasView extends GetView<DetailTugasController> {
  const DetailTugasView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            DetailTugasHeader(
              title: 'Detail Tugas',
            ),
            Expanded(child: _DetailTugasBody(controller: controller)),
          ],
        ),
      ),
    );
  }
}

// ============================== BODY ==============================

class _DetailTugasBody extends StatefulWidget {
  final DetailTugasController controller;

  const _DetailTugasBody({required this.controller});

  @override
  State<_DetailTugasBody> createState() => _DetailTugasBodyState();
}

class _DetailTugasBodyState extends State<_DetailTugasBody>
    with SingleTickerProviderStateMixin {
  bool _showUpload = false;

  late final AnimationController _animCtrl;
  late final Animation<double> _slideAnim;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _guruFadeAnim;
  late final TambahTugasController _tugasCtrl;
  late final Worker _detailWorker;

  DetailTugasController get ctrl => widget.controller;

  @override
  void initState() {
    super.initState();

    // Diambil sekarang (bukan saat tombol ditekan) supaya controller dibuat
    // ketika Get.arguments halaman ini masih valid.
    _tugasCtrl = Get.find<TambahTugasController>();

    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );

    const springCurve = TugasSpringCurve(stiffness: 256, damping: 24);

    _slideAnim = Tween<double>(begin: 80.0, end: 0.0).animate(
      CurvedAnimation(parent: _animCtrl, curve: springCurve),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animCtrl,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );
    _guruFadeAnim = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animCtrl,
        curve: const Interval(0.0, 0.35, curve: Curves.easeIn),
      ),
    );

    // Setelah tugas berhasil dikumpulkan, form ditutup dan bagian guru muncul lagi.
    _detailWorker = ever<TugasDetail?>(ctrl.detail, (d) {
      if (d?.submission != null && _showUpload && mounted) {
        setState(() => _showUpload = false);
        _animCtrl.reverse();
      }
    });
  }

  @override
  void dispose() {
    _detailWorker.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  void _onTambahTugasTap() {
    setState(() => _showUpload = true);
    _animCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final d = ctrl.detail.value;

      if (ctrl.isLoading.value && d == null) {
        return const Center(child: CircularProgressIndicator());
      }

      if (ctrl.errorMessage.value != null && d == null) {
        return TugasErrorState(
          message: ctrl.errorMessage.value!,
          onRetry: ctrl.fetchDetail,
        );
      }

      if (d == null) return const SizedBox.shrink();

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TugasMainCard(
              detail: d, 
              guruFade: _guruFadeAnim,
              onOpenFile: ctrl.openFile,
            ),
            const SizedBox(height: 16),
            _buildAction(d),
          ],
        ),
      );
    });
  }

  /// Memilih bagian di bawah kartu utama sesuai kondisi tugas/kuis.
  Widget _buildAction(TugasDetail d) {
    // 1. Kuis -> ditangani terpisah, tidak pernah masuk ke alur upload
    if (d.isQuiz) return _buildQuizAction(d);

    // 2. Tugas sudah dikumpulkan -> tampilkan jawaban & nilai
    if (d.submission != null) {
      return TugasSubmissionCard(
        detail: d,
        submission: d.submission!,
        onOpenFile: ctrl.openFile,
      );
    }

    // 3. Tenggat lewat -> tidak bisa dikerjakan
    if (d.isPastDeadline) {
      return const TugasNoticeBox(
        message: 'Batas waktu pengumpulan telah berakhir.',
      );
    }

    // 4. Tugas biasa -> tombol Tambahkan tugas / form upload
    return _buildUploadFlow();
  }

  Widget _buildQuizAction(TugasDetail d) {
    return Obx(() {
      final done = ctrl.isQuizDone;

      if (!done && d.isPastDeadline) {
        return const TugasNoticeBox(
          message: 'Batas waktu pengerjaan kuis telah berakhir.',
        );
      }

      return Column(
        children: [
          // Nilai kuis (jika data pengerjaan dikirim API)
          if (d.submission != null) ...[
            TugasSubmissionCard(
              detail: d,
              submission: d.submission!,
              onOpenFile: ctrl.openFile,
            ),
            const SizedBox(height: 16),
          ],
          TugasPrimaryButton(
            label: done ? 'Sudah dikerjakan' : 'Kerjakan',
            onTap: done ? null : ctrl.onKerjakan,
          ),
        ],
      );
    });
  }

  Widget _buildUploadFlow() {
    if (!_showUpload) {
      return TugasPrimaryButton(
        label: 'Tambahkan tugas',
        icon: Icons.add,
        onTap: _onTambahTugasTap,
      );
    }

    return AnimatedBuilder(
      animation: _animCtrl,
      builder: (context, child) => FadeTransition(
        opacity: _fadeAnim,
        child: Transform.translate(
          offset: Offset(0, _slideAnim.value),
          child: child,
        ),
      ),
      child: TugasUploadSection(controller: _tugasCtrl),
    );
  }
}