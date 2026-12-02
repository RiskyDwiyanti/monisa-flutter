import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:monisa/app/data/services/student/student_assignment_service.dart';
import 'package:monisa/app/modules/student/kelas/detail_tugas/controllers/detail_tugas_controller.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

class AttachedFile {
  final String name;
  final XFile xFile;

  AttachedFile({required this.name, required this.xFile});
}

class TambahTugasController extends GetxController {
  static const int maxFiles = 3; // sama dengan batas di API

  final _service = StudentAssignmentService();

  late final int classId;
  late final int assignmentId;

  final attachedFiles = <AttachedFile>[].obs;
  final ImagePicker _picker = ImagePicker();
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    classId = args['classId'] as int? ?? 0;
    assignmentId = args['id'] as int? ?? 0;
  }

  Future<void> pickImage() async {
    if (attachedFiles.length >= maxFiles) {
      Get.snackbar('Batas file', 'Maksimal $maxFiles file.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image != null) {
        // Ambil nama file tanpa ekstensi
        final rawName = image.name;
        final name = rawName.contains('.')
            ? rawName.substring(0, rawName.lastIndexOf('.'))
            : rawName;

        attachedFiles.add(AttachedFile(name: name, xFile: image));
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memilih gambar',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void removeFile(int index) {
    if (index >= 0 && index < attachedFiles.length) {
      attachedFiles.removeAt(index);
    }
  }

  Future<void> _submit() async {
    isLoading.value = true;

    final result = await _service.submitAssignment(
      classId: classId,
      assignmentId: assignmentId,
      files: attachedFiles.map((f) => f.xFile).toList(),
    );

    isLoading.value = false;

    if (result['success'] == true) {
      attachedFiles.clear();
      Get.snackbar('Berhasil', result['message']?.toString() ?? 'Tugas dikumpulkan.');

      // Muat ulang detail supaya status dan tampilan pengumpulan ikut berubah.
      if (Get.isRegistered<DetailTugasController>()) {
        Get.find<DetailTugasController>().fetchDetail();
      }
    } else {
      Get.snackbar('Gagal', _errorText(result));
    }
  }

  /// Pesan error API, termasuk error validasi pertama kalau ada.
  String _errorText(Map<String, dynamic> result) {
    final errors = result['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
    }
    return result['message']?.toString() ?? 'Gagal mengumpulkan tugas.';
  }

  void kirim() {
    if (attachedFiles.isEmpty) {
      Get.snackbar('Belum ada file', 'Tambahkan minimal satu file.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    showDialog(
      context: Get.context!,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (_) => GestureDetector(
        onTap: () => Get.back(),
        child: Material(
          color: Colors.transparent,
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 32),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.black, width: 1),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Kirim jawaban?",
                      style: AppText.SubHeader_SemiBold,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Pastikan kamu sudah yakin dengan jawabanmu.",
                      style: AppText.SubHeader_Regular,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Get.back(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.black, width: 1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  "Batal",
                                  style: AppText.SubHeader_SemiBold
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Get.back();
                              _submit();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: AppColors.Tangerine,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.black, width: 1),
                              ),
                              child: Center(
                                child: Text(
                                  "Kirim".tr,
                                  style: AppText.SubHeader_SemiBold.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  
}