import 'package:get/get.dart';

import '../controllers/parent_quiz_detail_controller.dart';

class ParentQuizDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ParentQuizDetailController>(
      () => ParentQuizDetailController(),
    );
  }
}
