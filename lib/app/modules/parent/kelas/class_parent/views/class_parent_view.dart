import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'package:get/get.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../controllers/class_parent_controller.dart';

class ClassParentView extends GetView<ClassParentController> {
  const ClassParentView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Daftar Tugas', style: AppText.Header1),
              ),
            ),
            _buildSearch(),
            const SizedBox(height: 16),
            _buildSortFilterRow(),
            const SizedBox(height: 16),
            Expanded(child: _buildList()),
          ],
        ),
      ),
    );
  }

  // ============== PENCARIAN ==============
  Widget _buildSearch() {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.black, width: 1),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        onChanged: (v) => controller.query.value = v,
        style: AppText.SubHeader_Regular,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Cari',
          hintStyle: AppText.SubHeader_Regular,
          prefixIcon: const Icon(Icons.search, color: AppColors.black),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          border: border,
          enabledBorder: border,
          focusedBorder: border,
        ),
      ),
    );
  }

  // ============== URUTKAN & FILTER ==============
  Widget _buildSortFilterRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Obx(() => _PillButton(
                icon: Icons.swap_vert,
                label: controller.newestFirst.value ? 'Terbaru' : 'Terlama',
                onTap: controller.toggleSort,
              )),
          Obx(() => _PillButton(
                icon: Icons.filter_list,
                label: 'Filter',
                badge: controller.activeFilterCount,
                onTap: _showFilterSheet,
              )),
        ],
      ),
    );
  }

  void _showFilterSheet() {
    controller.prepareFilterDraft();

    Get.bottomSheet(
      _FilterSheet(controller: controller),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  // ============== DAFTAR ==============
  Widget _buildList() {
    return Obx(() {
      if (controller.isLoading.value && controller.items.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.errorMessage.value != null && controller.items.isEmpty) {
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
                  onPressed: controller.fetchContents,
                  child: Text('Coba lagi', style: AppText.Body1_SemiBold),
                ),
              ],
            ),
          ),
        );
      }

      final list = controller.filtered;

      if (list.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              controller.items.isEmpty
                  ? 'Belum ada tugas atau kuis.'
                  : 'Tidak ada tugas yang cocok dengan pencarian atau filter.',
              textAlign: TextAlign.center,
              style: AppText.Body2,
            ),
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.fetchContents,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, index) => _TugasCard(
            item: list[index],
            onTap: () => controller.onItemTap(list[index]),
          ),
        ),
      );
    });
  }

}

// ============== KARTU TUGAS ==============
class _TugasCard extends StatelessWidget {
  final ParentTugasItem item;
  final VoidCallback onTap;

  const _TugasCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final textColor = item.color == AppColors.Blush ? AppColors.white : AppColors.black;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.black, width: 1),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: item.color,
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: AppText.Header2.copyWith(color: textColor),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          item.subject,
                          style: AppText.Body1_Regular.copyWith(color: textColor),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(color: AppColors.black, width: 1),
                    ),
                    child: Text(
                      item.statusLabel,
                      style: AppText.Body2.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: AppColors.black),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/hourglass_icon.svg',
                    width: 22,
                    height: 22,
                  ),
                  const SizedBox(width: 10),
                  Text('Tenggat', style: AppText.Body1_Regular),
                  const Spacer(),
                  Text(item.deadlineLabel, style: AppText.Body1_SemiBold),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============== TOMBOL PIL (URUTKAN / FILTER) ==============
class _PillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final int badge;
  final VoidCallback onTap;

  const _PillButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: AppColors.black, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 25, color: AppColors.black),
            const SizedBox(width: 6),
            Text(label, style: AppText.Body1_Regular),
            if (badge > 0) ...[
              const SizedBox(width: 8),
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.Sky,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.black, width: 1),
                ),
                child: Text(
                  '$badge',
                  style: AppText.Body2.copyWith(fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============== LEMBAR FILTER ==============
class _FilterSheet extends StatelessWidget {
  final ClassParentController controller;

  const _FilterSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ===== HEADER =====
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Row(
                children: [
                  Expanded(child: Text('Filter', style: AppText.Header2)),
                  GestureDetector(
                    onTap: () => Get.back(), // tutup tanpa menerapkan
                    child: const Icon(Icons.close, size: 26, color: AppColors.black),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: AppColors.black),

            // ===== ISI =====
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Obx(() => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _group('Mata pelajaran', [
                          _FilterChip(
                            label: 'Semua',
                            selected: controller.draftSubjects.isEmpty,
                            onTap: controller.draftSubjects.clear,
                          ),
                          ...controller.subjects.map((s) => _FilterChip(
                                label: s,
                                selected: controller.draftSubjects.contains(s),
                                onTap: () => controller.toggleDraft(
                                    controller.draftSubjects, s),
                              )),
                        ]),
                        _group('Status', [
                          _FilterChip(
                            label: 'Semua',
                            selected: controller.draftStatuses.isEmpty,
                            onTap: controller.draftStatuses.clear,
                          ),
                          ..._statusOptions.entries.map((e) => _FilterChip(
                                label: e.value,
                                selected: controller.draftStatuses.contains(e.key),
                                onTap: () => controller.toggleDraft(
                                    controller.draftStatuses, e.key),
                              )),
                        ]),
                        _group('Tenggat', [
                          ..._deadlineOptions.entries.map((e) => _FilterChip(
                                label: e.value,
                                selected: controller.draftDeadline.value == e.key,
                                onTap: () => controller.setDraftDeadline(e.key),
                              )),
                        ], isLast: true),
                      ],
                    )),
              ),
            ),

            // ===== TOMBOL TERAPKAN =====
            const Divider(height: 1, thickness: 1, color: AppColors.black),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    controller.applyFilters();
                    Get.back();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.Tangerine,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: AppColors.black, width: 1),
                    ),
                  ),
                  child: Text(
                    'Terapkan',
                    style: AppText.SubHeader_SemiBold.copyWith(color: AppColors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _statusOptions = {
    'done': 'Selesai',
    'assigned': 'Ditugaskan',
    'late': 'Terlambat',
  };

  static const _deadlineOptions = {
    'tomorrow': 'Besok',
    '3days': '< 3 Hari',
    'week': '1 Minggu',
  };

  Widget _group(String title, List<Widget> chips, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.SubHeader_SemiBold),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 12, children: chips),
        ],
      ),
    );
  }
}

// ============== CHIP FILTER ==============
class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: EdgeInsets.only(left: selected ? 6 : 16, right: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: AppColors.black, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppColors.Sky,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.black, width: 1),
                ),
                child: const Icon(Icons.check, size: 16, color: AppColors.black),
              ),
              const SizedBox(width: 8),
            ],
            Text(label, style: AppText.Body1_Regular),
          ],
        ),
      ),
    );
  }
}