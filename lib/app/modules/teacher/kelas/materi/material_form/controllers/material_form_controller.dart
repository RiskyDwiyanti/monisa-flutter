import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:monisa/app/data/services/teacher/teacher_materi_service.dart';
import 'package:monisa/app/modules/teacher/kelas/content_draft/controllers/teacher_content_draft_controller.dart' show MaterialFileRef;
import 'package:monisa/app/modules/teacher/kelas/content_draft/controllers/teacher_topic_picker_controller.dart' show TopicOption;
import 'package:monisa/app/modules/teacher/kelas/content_draft/views/widget/teacher_topic_picker_dialog.dart';

class MaterialFormController extends GetxController {
  /// Batas file per materi (sama dengan batas di API).
  static const int maxFiles = 3;

  /// 20 MB, sama dengan `max:20480` (KB) di API.
  static const int maxFileBytes = 20 * 1024 * 1024;

  final _service = TeacherMateriService();

  late final int classId;
  int? materialId; // null = mode tambah, terisi = mode edit

  final judulC = TextEditingController();
  final deskripsiC = TextEditingController();

  final selectedTopic = Rxn<TopicOption>();
  final pickedFiles = <PlatformFile>[].obs; // file baru yang mau ditambahkan
  final existingFiles = <MaterialFileRef>[].obs; // file yang sudah ada di server
  final deletingFileIds = <int>{}.obs; // file yang sedang dihapus

  final isSubmitting = false.obs;
  final isSavingDraft = false.obs;

  bool _exitHandled = false;
  bool _needsRefresh = false;

  bool get isEditMode => materialId != null;

  // ===== Slot file =====
  int get usedSlots => existingFiles.length + pickedFiles.length;
  int get remainingSlots => maxFiles - usedSlots;
  bool get canAddFile => remainingSlots > 0;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments as Map<String, dynamic>? ?? {};
    classId = args['classId'] as int? ?? 0;
    materialId = args['materialId'] as int?;

    // Pre-fill kalau mode edit (datang dari draft dialog)
    if (isEditMode) {
      judulC.text = (args['title'] ?? '').toString();
      deskripsiC.text = (args['description'] ?? '').toString();

      final topicId = args['topicId'] as int?;
      final topicName = args['topicName'] as String?;
      if (topicId != null && topicName != null) {
        selectedTopic.value = TopicOption(id: topicId, name: topicName);
      }

      final files = args['files'] as List? ?? [];
      existingFiles.assignAll(files.whereType<MaterialFileRef>());
    }
  }

  @override
  void onClose() {
    judulC.dispose();
    deskripsiC.dispose();
    super.onClose();
  }

  Future<void> onPickTopic(BuildContext context) async {
    final result = await openTeacherTopicPickerDialog(
      context,
      classId: classId,
      selectedTopicId: selectedTopic.value?.id,
    );
    if (result != null) {
      selectedTopic.value = result;
    }
  }

  Future<void> pickFiles() async {
    final remaining = remainingSlots;
    if (remaining <= 0) {
      Get.snackbar('Batas file', 'Maksimal $maxFiles file PDF.');
      return;
    }

    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result == null) return;

    final accepted = <PlatformFile>[];
    var tooBig = 0;

    for (final f in result.files) {
      if (!f.name.toLowerCase().endsWith('.pdf')) continue; // jaga-jaga
      if (f.size > maxFileBytes) {
        tooBig++;
        continue;
      }
      accepted.add(f);
    }

    pickedFiles.addAll(accepted.take(remaining));

    final notes = <String>[];
    if (tooBig > 0) notes.add('$tooBig file melebihi 20 MB dan dilewati.');
    if (accepted.length > remaining) {
      notes.add('Hanya $remaining file lagi yang bisa ditambahkan.');
    }
    if (notes.isNotEmpty) Get.snackbar('Perhatian', notes.join('\n'));
  }

  void removeFile(PlatformFile file) {
    pickedFiles.remove(file);
  }

  /// Hapus file yang sudah ada di server (mode edit).
  Future<void> deleteExistingFile(MaterialFileRef file) async {
    if (materialId == null || deletingFileIds.contains(file.id)) return;

    deletingFileIds.add(file.id);

    final result = await _service.deleteMaterialFile(
      classId: classId,
      materialId: materialId!,
      fileId: file.id,
    );

    deletingFileIds.remove(file.id);

    if (result['success'] == true) {
      existingFiles.removeWhere((f) => f.id == file.id);
      _needsRefresh = true; // halaman detail perlu dimuat ulang
    } else {
      Get.snackbar(
        'Gagal',
        result['message']?.toString() ?? 'Gagal menghapus file.',
      );
    }
  }

  bool get _isFormEmpty =>
      judulC.text.trim().isEmpty &&
      deskripsiC.text.trim().isEmpty &&
      pickedFiles.isEmpty;

  Future<void> submitPublish() async {
    if (judulC.text.trim().isEmpty) {
      Get.snackbar('Lengkapi data', 'Judul materi wajib diisi.');
      return;
    }
    if (selectedTopic.value == null) {
      Get.snackbar('Lengkapi data', 'Pilih topik terlebih dahulu.');
      return;
    }

    isSubmitting.value = true;

    final result = isEditMode
        ? await _service.updateMaterial(
            classId: classId,
            materialId: materialId!,
            topicId: selectedTopic.value!.id,
            title: judulC.text.trim(),
            description:
                deskripsiC.text.trim().isEmpty ? null : deskripsiC.text.trim(),
            isPublished: true,
            newFiles: pickedFiles,
          )
        : await _service.createMaterial(
            classId: classId,
            topicId: selectedTopic.value!.id,
            title: judulC.text.trim(),
            description:
                deskripsiC.text.trim().isEmpty ? null : deskripsiC.text.trim(),
            isPublished: true,
            files: pickedFiles,
          );

    isSubmitting.value = false;

    if (result['success'] == true) {
      _exitHandled = true;
      Get.back(result: true);
      Get.snackbar(
          'Berhasil', result['message']?.toString() ?? 'Materi dipublikasikan.');
    } else {
      Get.snackbar('Gagal', result['message']?.toString() ?? 'Terjadi kesalahan.');
    }
  }

  Future<void> handleExit() async {
    if (_exitHandled) {
      Get.back();
      return;
    }
    _exitHandled = true;

    // Mode edit: kalau tidak ada perubahan file baru dan field tidak diubah drastis,
    // tetap simpan sebagai draft (update, is_published tetap false) supaya progres tersimpan.
    if (!isEditMode && _isFormEmpty) {
      Get.back();
      return;
    }

    if (selectedTopic.value == null) {
      Get.back();
      return;
    }

    isSavingDraft.value = true;

    final result = isEditMode
        ? await _service.updateMaterial(
            classId: classId,
            materialId: materialId!,
            topicId: selectedTopic.value!.id,
            title: judulC.text.trim().isEmpty ? '(Tanpa judul)' : judulC.text.trim(),
            description:
                deskripsiC.text.trim().isEmpty ? null : deskripsiC.text.trim(),
            isPublished: false,
            newFiles: pickedFiles,
          )
        : await _service.createMaterial(
            classId: classId,
            topicId: selectedTopic.value!.id,
            title: judulC.text.trim().isEmpty ? '(Tanpa judul)' : judulC.text.trim(),
            description:
                deskripsiC.text.trim().isEmpty ? null : deskripsiC.text.trim(),
            isPublished: false,
            files: pickedFiles,
          );

    isSavingDraft.value = false;

    if (result['success'] == true) {
      Get.snackbar('Tersimpan', 'Materi disimpan sebagai draf.');
    }
    Get.back();
  }
}