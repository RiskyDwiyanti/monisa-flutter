import 'package:get/get.dart';
import 'package:monisa/app/modules/notification/controllers/notification_controller.dart';

class NotificationRouter {
  // TODO: ganti dengan Routes.xxx milik project.
  static const _routes = <String, String>{
    // student
    'attendance': '/attendance',
    'assignment_detail': '/detail-tugas',
    'quiz_detail': '/detail-tugas',
    // teacher
    'assignment_submissions': '/assignment-submissions',
    'student_quiz_result': '/quiz-submission-detail',
    // parent
    'child_assignment': '/parent-detail-tugas',
    'child_quiz': '/parent-detail-tugas',
    'child_quiz_result': '/parent-detail-tugas',
    'child_attendance': '/presensi-parent',
  };

  static void open(NotificationModel n) {
    final screen = n.action['screen']?.toString();
    final route = _routes[screen];
    if (route == null) return;

    // action berisi teacher_class_id, assignment_id, quiz_id, attempt_id, student_id.
    Get.toNamed(route, arguments: n.action);
  }
}