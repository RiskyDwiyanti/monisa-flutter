import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:monisa/app/modules/password/widget/password_widget.dart';

import '../controllers/forgot_password_controller.dart';

class ForgotPasswordView extends GetView<ForgotPasswordController> {
  const ForgotPasswordView({super.key});
  @override
  Widget build(BuildContext context) {
    return PasswordPageScaffold(
      title: 'Lupa Password',
      child: Column(
        children: [
          OutlinedCard(
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Masukkan email akun kamu. Kami akan mengirimkan kode OTP untuk mengubah password.',
                    style: TextStyle(fontSize: 16, height: 1.4),
                  ),
                  const SizedBox(height: 24),
                  LabeledTextField(
                    label: 'Email',
                    controller: controller.emailC,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    validator: controller.validateEmail,
                    onSubmitted: (_) => controller.submit(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Obx(
            () => PrimaryButton(
              label: 'Kirim kode OTP',
              loading: controller.isLoading.value,
              onPressed: controller.submit,
            ),
          ),
        ],
      ),
    );
  }
}
