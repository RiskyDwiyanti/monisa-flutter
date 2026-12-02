import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../controllers/student_quiz_controller.dart';

class StudentQuizView extends GetView<StudentQuizController> {
  const StudentQuizView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.questions.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.errorMessage.value != null &&
                    controller.questions.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            controller.errorMessage.value!,
                            textAlign: TextAlign.center,
                            style: AppText.Body2,
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: () => Get.back(),
                            child: Text('Kembali', style: AppText.Body1_SemiBold),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final q = controller.current;
                if (q == null) return const SizedBox.shrink();

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: _buildQuestionCard(q),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ============== HEADER ==============
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: const Icon(Icons.arrow_back, color: AppColors.black),
          ),
          const SizedBox(width: 12),
          Text('Kuis', style: AppText.Header1),
          const Spacer(),
          GestureDetector(
            onTap: _showNavigator,
            child: const Icon(Icons.apps, size: 30, color: AppColors.black),
          ),
          const SizedBox(width: 16),
          Obx(() => GestureDetector(
                onTap: controller.isSubmitting.value ? null : controller.onKirimTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.Tangerine,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.black, width: 1),
                  ),
                  child: controller.isSubmitting.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : Text(
                          'Kirim',
                          style: AppText.Body1_SemiBold
                              .copyWith(color: AppColors.white),
                        ),
                ),
              )),
        ],
      ),
    );
  }

  // ============== KARTU SOAL ==============
  Widget _buildQuestionCard(KuisQuestion q) {
    final index = controller.currentIndex.value;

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
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Text('Pertanyaan no. ${index + 1}', style: AppText.Header2),
                ),
                _navButton(Icons.chevron_left, controller.hasPrev, controller.prev),
                const SizedBox(width: 8),
                _navButton(Icons.chevron_right, controller.hasNext, controller.next),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.black),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(q.question, style: AppText.Body1_SemiBold),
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
                const SizedBox(height: 24),
                if (q.isEssay)
                  _buildEssayField(q)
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
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color, width: 1),
        ),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }

  Widget _buildOption(KuisQuestion q, KuisOption o) {
    return Obx(() {
      final selected = controller.isSelected(q, o);
      final fg = selected ? AppColors.white : AppColors.black;

      return GestureDetector(
        onTap: () => controller.toggleOption(q, o),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            color: selected ? AppColors.Tangerine : AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.black, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(o.text, style: AppText.Body2.copyWith(color: fg)),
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
      );
    });
  }

  Widget _buildEssayField(KuisQuestion q) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.black, width: 1),
    );

    return TextField(
      key: ValueKey('essay-${q.id}'),
      controller: controller.essayControllerFor(q),
      onChanged: (v) => controller.setEssay(q, v),
      minLines: 5,
      maxLines: 10,
      style: AppText.Body2,
      decoration: InputDecoration(
        hintText: 'Tulis jawabanmu di sini',
        hintStyle: AppText.Body2.copyWith(color: AppColors.black.withOpacity(0.4)),
        contentPadding: const EdgeInsets.all(16),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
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
                final q = controller.questions[i];
                final answered = controller.isAnswered(q);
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
                      color: answered ? AppColors.Tangerine : AppColors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.black,
                        width: isCurrent ? 2.5 : 1,
                      ),
                    ),
                    child: Text(
                      '${i + 1}',
                      style: AppText.Body1_SemiBold.copyWith(
                        color: answered ? AppColors.white : AppColors.black,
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
