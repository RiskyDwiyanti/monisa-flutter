import 'package:get/get.dart';

import '../controllers/parent_assignment_detail_controller.dart';

class ParentAssignmentDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ParentAssignmentDetailController>(
      () => ParentAssignmentDetailController(),
    );
  }
}
