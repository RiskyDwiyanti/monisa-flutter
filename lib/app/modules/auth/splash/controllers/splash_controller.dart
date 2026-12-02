import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:monisa/app/routes/app_pages.dart';

class SplashController extends GetxController with GetSingleTickerProviderStateMixin{
  //TODO: Implement SplashController
  late AnimationController animationController;
  late final Animation<double> fadeAnimation;
  late final Animation<double> scaleAnimation;

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900), 
    );

    fadeAnimation = CurvedAnimation(
      parent: animationController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    );

    scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Curves.easeOutBack,
      ),
    );
  }

  @override
  void onReady() {
    super.onReady();
    _startSplash();
  }

  Future<void> _startSplash() async {
    await animationController.forward();
    // Tahan logo sebentar sebelum pindah halaman
    await Future.delayed(const Duration(milliseconds: 800));
    if (!isClosed) Get.offNamed(Routes.SIGNIN);
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }

  void increment() => count.value++;
}
