import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:monisa/app/modules/student/kelas/daftar_tugas/controllers/daftar_tugas_controller.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

class TugasFilterSheet extends GetView<DaftarTugasController> {
  const TugasFilterSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 440,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: AppColors.black, width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ===== HEADER =====
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 20, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Filter', style: AppText.Header2),
                    GestureDetector(
                      onTap: Get.back,
                      child: Icon(Icons.close, color: AppColors.black),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: AppColors.black),

              // ===== ISI =====
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _section('Mata pelajaran', _subjects()),
                      const SizedBox(height: 28),
                      _section('Status', _statuses()),
                      const SizedBox(height: 28),
                      _section('Tenggat', _deadlines()),
                    ],
                  ),
                ),
              ),

              // ===== TOMBOL =====
              Divider(height: 1, thickness: 1, color: AppColors.black),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: GestureDetector(
                    onTap: controller.applyDraft,
                    child: Container(
                      width: double.infinity,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.Tangerine,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.black, width: 1),
                      ),
                      child: Text(
                        'Terapkan',
                        style: AppText.Body1_SemiBold
                            .copyWith(color: AppColors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppText.Body1_SemiBold),
        const SizedBox(height: 16),
        child,
      ],
    );
  }

  Widget _subjects() {
    return Obx(() {
      final options = controller.subjectOptions;

      return Wrap(
        spacing: 8,
        runSpacing: 12,
        children: [
          _chip(
            'Semua',
            controller.draftSubjects.isEmpty,
            controller.draftSubjects.clear,
          ),
          ...options.map((s) => _chip(
                s,
                controller.draftSubjects.contains(s),
                () => controller.toggleDraft(controller.draftSubjects, s),
              )),
        ],
      );
    });
  }

  Widget _statuses() {
    return Obx(() => Wrap(
          spacing: 8,
          runSpacing: 12,
          children: [
            _chip(
              'Semua',
              controller.draftStatuses.isEmpty,
              controller.draftStatuses.clear,
            ),
            ...DaftarTugasController.statusOptions.entries.map((e) => _chip(
                  e.value,
                  controller.draftStatuses.contains(e.key),
                  () => controller.toggleDraft(controller.draftStatuses, e.key),
                )),
          ],
        ));
  }

  Widget _deadlines() {
    return Obx(() => Wrap(
          spacing: 8,
          runSpacing: 12,
          children: DaftarTugasController.deadlineOptions.entries
              .map((e) => _chip(
                    e.value,
                    controller.draftDeadline.value == e.key,
                    () => controller.toggleDraftDeadline(e.key),
                  ))
              .toList(),
        ));
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.Sky : AppColors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: AppColors.black, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.black, width: 1),
                ),
                child: Icon(Icons.check, size: 14, color: AppColors.black),
              ),
              const SizedBox(width: 8),
            ],
            Text(label, style: AppText.Body2),
          ],
        ),
      ),
    );
  }
}