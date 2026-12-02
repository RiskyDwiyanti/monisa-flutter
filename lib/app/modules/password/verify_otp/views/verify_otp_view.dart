import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:monisa/app/modules/password/widget/password_widget.dart';

import '../controllers/verify_otp_controller.dart';

class VerifyOtpView extends GetView<VerifyOtpController> {
  const VerifyOtpView({super.key});
  @override
  Widget build(BuildContext context) {
    return PasswordPageScaffold(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.black),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Verifikasi kode OTP',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                const Divider(height: 1, color: Colors.black),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        'Kami telah mengirimkan kode OTP pada ${controller.email}. '
                        'Mohon masukkan kode tersebut melalui kolom di bawah ini.',
                        style: const TextStyle(fontSize: 18, height: 1.4),
                      ),
                      const SizedBox(height: 28),
                      OtpBoxes(
                        controller: controller.otpC,
                        onCompleted: (_) => controller.verify(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Colors.black),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Obx(() {
                    final s = controller.secondsLeft.value;
                    return Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'Kode belum terkirim? ',
                          style: TextStyle(fontSize: 18),
                        ),
                        InkWell(
                          onTap: s == 0 ? controller.resend : null,
                          child: Text(
                            s == 0 ? 'Minta kembali' : 'Minta kembali ($s dtk)',
                            style: TextStyle(
                              fontSize: 18,
                              decoration: TextDecoration.underline,
                              color: s == 0 ? Colors.black : Colors.black45,
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Obx(
            () => PrimaryButton(
              label: 'Verifikasi',
              loading: controller.isLoading.value,
              onPressed: controller.verify,
            ),
          ),
        ],
      ),
    );
  }
}
