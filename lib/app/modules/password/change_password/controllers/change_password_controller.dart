import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:monisa/app/data/services/change_password_service.dart';
import 'package:monisa/app/modules/password/widget/password_widget.dart';
import 'package:monisa/app/routes/app_pages.dart';

class ChangePasswordController extends GetxController {
  final _service = ChangePasswordService();

  final formKey = GlobalKey<FormState>();
  final passC = TextEditingController();
  final confirmC = TextEditingController();
  final isLoading = false.obs;

  late final bool isReset;
  String _email = '';
  String _resetToken = '';

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    isReset = args is Map && args['mode'] == 'reset';
    if (isReset) {
      _email = args['email'] as String;
      _resetToken = args['reset_token'] as String;
    }
  }

  String? validatePassword(String? v) {
    final value = v ?? '';
    if (value.isEmpty) return 'Password baru wajib diisi';
    if (value.length < 8) return 'Password minimal 8 karakter';
    if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d).+$').hasMatch(value)) {
      return 'Password harus mengandung huruf dan angka';
    }
    return null;
  }

  String? validateConfirm(String? v) {
    if ((v ?? '').isEmpty) return 'Konfirmasi password wajib diisi';
    if (v != passC.text) return 'Konfirmasi password tidak cocok';
    return null;
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    isLoading.value = true;
    final res = isReset
        ? await _service.resetPassword(
            email: _email,
            resetToken: _resetToken,
            password: passC.text,
            passwordConfirmation: confirmC.text,
          )
        : await _service.changePassword(
            password: passC.text,
            passwordConfirmation: confirmC.text,
          );
    isLoading.value = false;

    if (res['success'] != true) {
      showSnack(res['message'], error: true);
      return;
    }

    if (isReset) {
      // Backend sudah mencabut semua token lama -> harus login ulang.
      Get.offAllNamed(Routes.SIGNIN);
      showSnack('Password berhasil diubah. Silakan login kembali.');
    } else {
      Get.back();
      showSnack('Password berhasil diubah');
    }
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    passC.dispose();
    confirmC.dispose();
    super.onClose();
  }

  void increment() => count.value++;
}
