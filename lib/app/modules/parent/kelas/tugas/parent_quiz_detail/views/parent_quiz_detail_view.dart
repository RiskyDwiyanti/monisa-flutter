import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'package:get/get.dart';
import 'package:monisa/app/modules/parent/widget/parent_detail_widgets.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../controllers/parent_quiz_detail_controller.dart';

class ParentQuizDetailView extends GetView<ParentQuizDetailController> {
  const ParentQuizDetailView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ParentDetailHeader(),
            Expanded(
              child: Obx(() {
                final d = controller.detail.value;

                if (controller.isLoading.value && d == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.errorMessage.value != null && d == null) {
                  return ParentErrorState(
                    message: controller.errorMessage.value!,
                    onRetry: controller.fetchDetail,
                  );
                }

                if (d == null) return const SizedBox.shrink();

                final q = controller.current;

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    children: [
                      ParentSummaryCard(
                        title: d.title,
                        badge: d.badge,
                        studentName: d.studentName,
                        studentPhoto: d.studentPhoto,
                        studentId: d.studentId,
                        sentDate: d.sentLabel,
                      ),
                      const SizedBox(height: 16),
                      if (!d.hasAttempt)
                        const ParentNoticeBox(message: 'Anak belum mengerjakan kuis ini.')
                      else if (q == null)
                        const ParentNoticeBox(message: 'Kuis ini belum memiliki soal.')
                      else
                        _buildQuestionCard(q),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ============== KARTU SOAL ==============
  Widget _buildQuestionCard(ParentQuizQuestion q) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== NAVIGASI =====
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                _navButton(Icons.chevron_left, controller.hasPrev, controller.prev),
                const SizedBox(width: 8),
                _navButton(Icons.chevron_right, controller.hasNext, controller.next),
                const Spacer(),
                GestureDetector(
                  onTap: _showNavigator,
                  child: SvgPicture.asset(
                    'assets/icons/grid_icon.svg',
                    width: 24,
                    height: 24,
                  )
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.black),

          // ===== ISI SOAL =====
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pertanyaan no. ${controller.currentIndex.value + 1}',
                        style: AppText.Header2,
                      ),
                    ),
                    Text(q.pointLabel, style: AppText.Body1_Regular),
                  ],
                ),
                const SizedBox(height: 20),
                Text(q.question, style: AppText.SubHeader_SemiBold),
                if (q.image != null && q.image!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      q.image!,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (q.isEssay)
                  _buildEssayAnswer(q)
                else
                  ...q.options.map((o) => _buildOption(q, o)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _navButton(IconData icon, bool enabled, VoidCallback onTap) {
    final color = enabled ? AppColors.black : AppColors.black.withOpacity(0.25);

    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color, width: 1),
        ),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }

  // Pilihan ganda: tanda centang di kanan. Pilihan ganda kompleks: kotak centang di kiri.
  Widget _buildOption(ParentQuizQuestion q, ParentQuizOption o) {
    final fg = o.selected ? AppColors.white : AppColors.black;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: o.selected ? AppColors.Tangerine : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: Row(
        children: [
          if (q.isMultiple) ...[
            Icon(
              o.selected ? Icons.check_box_outlined : Icons.check_box_outline_blank,
              size: 22,
              color: fg,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(o.text, style: AppText.Body1_SemiBold.copyWith(color: fg)),
                if (o.image != null && o.image!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      o.image!,
                      height: 100,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!q.isMultiple && o.selected) Icon(Icons.check, size: 22, color: fg),
        ],
      ),
    );
  }

  Widget _buildEssayAnswer(ParentQuizQuestion q) {
    final answer = (q.essayAnswer ?? '').trim();

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: Text(
        answer.isEmpty ? 'Tidak dijawab.' : answer,
        style: AppText.Body1_Regular,
      ),
    );
  }

  // ============== NAVIGATOR SOAL ==============
  void _showNavigator() {
    Get.bottomSheet(
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Obx(() => Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(controller.questions.length, (i) {
                final isCurrent = i == controller.currentIndex.value;

                return GestureDetector(
                  onTap: () {
                    controller.goTo(i);
                    Get.back();
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isCurrent ? AppColors.Tangerine : AppColors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.black, width: 1),
                    ),
                    child: Text(
                      '${i + 1}',
                      style: AppText.Body1_SemiBold.copyWith(
                        color: isCurrent ? AppColors.white : AppColors.black,
                      ),
                    ),
                  ),
                );
              }),
            )),
      ),
    );
  }
}
