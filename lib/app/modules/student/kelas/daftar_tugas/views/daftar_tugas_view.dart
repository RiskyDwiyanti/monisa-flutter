import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'package:get/get.dart';
import 'package:monisa/app/modules/student/kelas/daftar_tugas/views/widget/tugas_filter_sheet.dart';
import 'package:monisa/app/modules/student/kelas/daftar_tugas/views/widget/tugas_list_card.dart';
import 'package:monisa/app/routes/app_pages.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../controllers/daftar_tugas_controller.dart';

class DaftarTugasView extends GetView<DaftarTugasController> {
  const DaftarTugasView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body:  SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            const SizedBox(height: 26),
            _buildToolbar(),
            const SizedBox(height: 26),
            Expanded(child: _buildTugasList()),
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
            child: Icon(Icons.arrow_back, color: AppColors.black),
          ),
          const SizedBox(width: 12),
          Text(
            'Daftar Tugas',
            style: AppText.Header1,
          ),
        ],
      ),
    );
  }

  // ============== SEARCH BAR ==============
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: controller.searchFocus.requestFocus,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.black, width: 1),
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/icons/search_icon.svg',
                width: 24,
                height: 24,
                color: AppColors.black,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: controller.searchController,
                  focusNode: controller.searchFocus,
                  onChanged: controller.onSearchChanged,
                  textInputAction: TextInputAction.search,
                  style: AppText.SubHeader_Regular,
                  decoration: InputDecoration(
                    hintText: 'Cari',
                    hintStyle: AppText.SubHeader_Regular,
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              Obx(() => controller.searchQuery.value.isEmpty
                  ? const SizedBox.shrink()
                  : GestureDetector(
                      onTap: controller.clearSearch,
                      child: Icon(Icons.close, size: 20, color: AppColors.black),
                    )),
            ],
          ),
        ),
      ),
    );
  }

  // ============== FILTER ==============
  Widget _buildToolbar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ===== SORT BUTTON =====
          GestureDetector(
            onTap: controller.toggleSort,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: AppColors.black, width: 1),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/sort_icon.svg',
                    width: 25,
                    height: 25,
                    color: AppColors.black,
                  ),
                  const SizedBox(width: 6),
                  Obx(() => Text(
                        controller.sortNewest.value ? 'Terbaru' : 'Terlama',
                        style: AppText.Body1_Regular,
                      )),
                ],
              ),
            ),
          ),

          // ===== FILTER BUTTON =====
          GestureDetector(
            onTap: () {
              controller.prepareDraft();
              Get.bottomSheet(
                const TugasFilterSheet(),
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: AppColors.black, width: 1),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/filter_icon.svg',
                    width: 24,
                    height: 24,
                    color: AppColors.black,
                  ),
                  const SizedBox(width: 6),
                  Text('Filter', style: AppText.Body1_Regular),
                  Obx(() {
                    if (controller.activeFilterCount.value == 0) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: CircleAvatar(
                        radius: 10,
                        backgroundColor: AppColors.Sky,
                        child: Text(
                          '${controller.activeFilterCount.value}',
                          style: AppText.Body1_SemiBold.copyWith(
                            color: AppColors.black,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTugasList() {
    return Obx(() {
      if (controller.isLoading.value && controller.allTugas.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.errorMessage.value != null && controller.allTugas.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(controller.errorMessage.value!, style: AppText.Body2),
              const SizedBox(height: 12),
              TextButton(
                onPressed: controller.fetchTugas,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        );
      }

      final list = controller.filteredTugas;

      return RefreshIndicator(
        onRefresh: controller.fetchTugas,
        child: list.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 80),
                  Center(
                    child: Text(
                      controller.allTugas.isEmpty
                          ? 'Belum ada tugas atau kuis.'
                          : 'Tidak ada tugas yang sesuai filter.',
                      style: AppText.Body2,
                    ),
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final t = list[index];

                  return TugasListCard(
                    title: t.title,
                    subject: t.subjectName,
                    deadline: t.deadlineLabel,
                    status: t.statusLabel,
                    bgColor: t.bgColor,
                    onTap: () {
                      Get.toNamed(
                        Routes.DETAIL_TUGAS,
                        arguments: t.toDetailArguments(),
                      )?.then((_) => controller.fetchTugas());
                    },
                  );
                },
              ),
      );
    });
  }

}
