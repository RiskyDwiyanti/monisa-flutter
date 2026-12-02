import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:monisa/app/modules/password/widget/password_widget.dart';

import '../controllers/change_password_controller.dart';

class ChangePasswordView extends GetView<ChangePasswordController> {
  const ChangePasswordView({super.key});
  @override
  Widget build(BuildContext context) {
    return PasswordPageScaffold(
      child: OutlinedCard(
        child: Form(
          key: controller.formKey,
          child: Column(
            children: [
              LabeledTextField(
                label: 'Password baru',
                controller: controller.passC,
                isPassword: true,
                textInputAction: TextInputAction.next,
                validator: controller.validatePassword,
              ),
              const SizedBox(height: 20),
              LabeledTextField(
                label: 'Konfirmasi ulang password baru',
                controller: controller.confirmC,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: controller.validateConfirm,
                onSubmitted: (_) => controller.submit(),
              ),
              const SizedBox(height: 24),
              Obx(
                () => PrimaryButton(
                  label: 'Ubah password',
                  loading: controller.isLoading.value,
                  onPressed: controller.submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
