import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:monisa/app/modules/student/kelas/detail_tugas/views/widget/tugas_file_titles.dart';
import 'package:monisa/app/theme/app_colors.dart';

import '../../controllers/tambah_tugas_controller.dart';
import 'tugas_action_widgets.dart';

/// Bagian pengumpulan tugas: grid file di atas, tombol "Kirim tugas" di bawah.
class TugasUploadSection extends StatelessWidget {
  final TambahTugasController controller;

  const TugasUploadSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ===== GRID FILE =====
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
            border: Border(
              top: BorderSide(color: AppColors.black, width: 1),
              left: BorderSide(color: AppColors.black, width: 1),
              right: BorderSide(color: AppColors.black, width: 1),
            ),
          ),
          child: Obx(() {
            final files = controller.attachedFiles;

            return GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.25,
              children: [
                ...files.asMap().entries.map(
                      (e) => TugasFileCard(
                        key: ObjectKey(e.value), // cegah pratinjau tertukar saat hapus
                        file: e.value,
                        onRemove: () => controller.removeFile(e.key),
                      ),
                    ),
                TugasAddFileButton(onTap: controller.pickImage),
              ],
            );
          }),
        ),

        // ===== TOMBOL KIRIM =====
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
            border: Border.all(color: AppColors.black, width: 1),
          ),
          child: Obx(() => TugasPrimaryButton(
                label: 'Kirim tugas',
                isLoading: controller.isLoading.value,
                onTap: controller.kirim,
              )),
        ),
      ],
    );
  }
}