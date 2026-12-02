import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:monisa/app/data/services/change_password_service.dart';
import 'package:monisa/app/modules/password/widget/password_widget.dart';
import 'package:monisa/app/routes/app_pages.dart';

class ForgotPasswordController extends GetxController {
  final _service = Get.find<ChangePasswordService>();

  final formKey = GlobalKey<FormState>();
  final emailC = TextEditingController();
  final isLoading = false.obs;

  String? validateEmail(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Email wajib diisi';
    if (!GetUtils.isEmail(value)) return 'Format email tidak valid';
    return null;
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    isLoading.value = true;
    final email = emailC.text.trim().toLowerCase();
    final res = await _service.forgotPassword(email: email);
    isLoading.value = false;

    if (res['success'] == true) {
      Get.toNamed(Routes.VERIFY_OTP, arguments: {'email': email});
    } else {
      showSnack(res['message'], error: true);
    }
  }

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    emailC.dispose();
    super.onClose();
  }

  void increment() => count.value++;
}
