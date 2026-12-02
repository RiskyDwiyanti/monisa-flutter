import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:monisa/app/data/services/change_password_service.dart';
import 'package:monisa/app/modules/password/widget/password_widget.dart';
import 'package:monisa/app/routes/app_pages.dart';

class VerifyOtpController extends GetxController {
  static const _resendSeconds = 60;

  final _service = Get.find<ChangePasswordService>();

  late final String email;
  final otpC = TextEditingController();
  final isLoading = false.obs;
  final secondsLeft = _resendSeconds.obs;
  Timer? _timer;

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();
    email = (Get.arguments?['email'] ?? '') as String;
    _startCountdown();
  }

  void _startCountdown() {
    _timer?.cancel();
    secondsLeft.value = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsLeft.value <= 1) {
        secondsLeft.value = 0;
        t.cancel();
      } else {
        secondsLeft.value--;
      }
    });
  }

  Future<void> resend() async {
    if (secondsLeft.value > 0) return;
    final res = await _service.forgotPassword(email: email);

    if (res['success'] == true) {
      otpC.clear();
      _startCountdown();
      showSnack('Kode OTP baru telah dikirim');
    } else {
      showSnack(res['message'], error: true);
    }
  }

  Future<void> verify() async {
    final otp = otpC.text;
    if (otp.length != 4) {
      showSnack('Masukkan 4 digit kode OTP', error: true);
      return;
    }
    if (isLoading.value) return;
    isLoading.value = true;
    final res = await _service.verifyOtp(email: email, otp: otp);
    isLoading.value = false;

    if (res['success'] == true && res['reset_token'] != null) {
      // offNamed: supaya tombol back tidak kembali ke OTP yang sudah dipakai
      Get.offNamed(Routes.CHANGE_PASSWORD, arguments: {
        'mode': 'reset',
        'email': email,
        'reset_token': res['reset_token'],
      });
    } else {
      otpC.clear();
      showSnack(res['message'], error: true);
    }
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    _timer?.cancel();
    otpC.dispose();
    super.onClose();
  }

  void increment() => count.value++;
}
