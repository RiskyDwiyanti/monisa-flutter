import 'package:get/get.dart';

import '../modules/auth/signin/bindings/signin_binding.dart';
import '../modules/auth/signin/views/signin_view.dart';
import '../modules/auth/splash/bindings/splash_binding.dart';
import '../modules/auth/splash/views/splash_view.dart';
import '../modules/password/change_password/bindings/change_password_binding.dart';
import '../modules/password/change_password/views/change_password_view.dart';
import '../modules/password/forgot_password/bindings/forgot_password_binding.dart';
import '../modules/password/forgot_password/views/forgot_password_view.dart';
import '../modules/notification/bindings/notification_binding.dart';
import '../modules/notification/views/notification_view.dart';
import '../modules/parent/home_parent/bindings/home_parent_binding.dart';
import '../modules/parent/home_parent/views/home_parent_view.dart';
import '../modules/parent/kehadiran/presensi_parent/bindings/presensi_parent_binding.dart';
import '../modules/parent/kehadiran/presensi_parent/views/presensi_parent_view.dart';
import '../modules/parent/kelas/class_parent/bindings/class_parent_binding.dart';
import '../modules/parent/kelas/class_parent/views/class_parent_view.dart';
import '../modules/parent/kelas/tugas/parent_assignment_detail/bindings/parent_assignment_detail_binding.dart';
import '../modules/parent/kelas/tugas/parent_assignment_detail/views/parent_assignment_detail_view.dart';
import '../modules/parent/kelas/tugas/parent_quiz_detail/bindings/parent_quiz_detail_binding.dart';
import '../modules/parent/kelas/tugas/parent_quiz_detail/views/parent_quiz_detail_view.dart';
import '../modules/parent/main_parent/bindings/main_parent_binding.dart';
import '../modules/parent/main_parent/views/main_parent_view.dart';
import '../modules/parent/profil/profile_parent/bindings/profile_parent_binding.dart';
import '../modules/parent/profil/profile_parent/views/profile_parent_view.dart';
import '../modules/student/beranda/home/bindings/home_binding.dart';
import '../modules/student/beranda/home/views/home_view.dart';
import '../modules/student/kehadiran/presensi/bindings/presensi_binding.dart';
import '../modules/student/kehadiran/presensi/views/presensi_view.dart';
import '../modules/student/kehadiran/sqan_qr_presensi/bindings/sqan_qr_presensi_binding.dart';
import '../modules/student/kehadiran/sqan_qr_presensi/views/sqan_qr_presensi_view.dart';
import '../modules/student/kehadiran/tambah_presensi/bindings/tambah_presensi_binding.dart';
import '../modules/student/kehadiran/tambah_presensi/views/tambah_presensi_view.dart';
import '../modules/student/kelas/class/bindings/class_binding.dart';
import '../modules/student/kelas/class/views/class_view.dart';
import '../modules/student/kelas/daftar_tugas/bindings/daftar_tugas_binding.dart';
import '../modules/student/kelas/daftar_tugas/views/daftar_tugas_view.dart';
import '../modules/student/kelas/detail_tugas/bindings/detail_tugas_binding.dart';
import '../modules/student/kelas/detail_tugas/views/detail_tugas_view.dart';
import '../modules/student/kelas/kelas_selected/bindings/kelas_selected_binding.dart';
import '../modules/student/kelas/kelas_selected/views/kelas_selected_view.dart';
import '../modules/student/kelas/materi/materi_selected/bindings/materi_selected_binding.dart';
import '../modules/student/kelas/materi/materi_selected/views/materi_selected_view.dart';
import '../modules/student/kelas/qr_sharing/bindings/qr_sharing_binding.dart';
import '../modules/student/kelas/qr_sharing/views/qr_sharing_view.dart';
import '../modules/student/kelas/scan_qr/bindings/scan_qr_binding.dart';
import '../modules/student/kelas/scan_qr/views/scan_qr_view.dart';
import '../modules/student/kelas/student_quiz/bindings/student_quiz_binding.dart';
import '../modules/student/kelas/student_quiz/views/student_quiz_view.dart';
import '../modules/student/main/bindings/main_binding.dart';
import '../modules/student/main/views/main_view.dart';
import '../modules/student/profile/bindings/profile_binding.dart';
import '../modules/student/profile/views/profile_view.dart';
import '../modules/teacher/beranda/home_teacher/bindings/home_teacher_binding.dart';
import '../modules/teacher/beranda/home_teacher/views/home_teacher_view.dart';
import '../modules/teacher/kehadiran/detail_presensi/bindings/detail_presensi_binding.dart';
import '../modules/teacher/kehadiran/detail_presensi/views/detail_presensi_view.dart';
import '../modules/teacher/kehadiran/presensi_teacher/bindings/presensi_teacher_binding.dart';
import '../modules/teacher/kehadiran/presensi_teacher/views/presensi_teacher_view.dart';
import '../modules/teacher/kelas/class_student_detail/bindings/class_student_detail_binding.dart';
import '../modules/teacher/kelas/class_student_detail/views/class_student_detail_view.dart';
import '../modules/teacher/kelas/class_teacher/bindings/class_teacher_binding.dart';
import '../modules/teacher/kelas/class_teacher/views/class_teacher_view.dart';
import '../modules/teacher/kelas/form_add_class/bindings/form_add_class_binding.dart';
import '../modules/teacher/kelas/form_add_class/views/form_add_class_view.dart';
import '../modules/teacher/kelas/materi/material_detail/bindings/material_detail_binding.dart';
import '../modules/teacher/kelas/materi/material_detail/views/material_detail_view.dart';
import '../modules/teacher/kelas/materi/material_form/bindings/material_form_binding.dart';
import '../modules/teacher/kelas/materi/material_form/views/material_form_view.dart';
import '../modules/teacher/kelas/quiz/quiz_form/bindings/quiz_form_binding.dart';
import '../modules/teacher/kelas/quiz/quiz_form/views/quiz_form_view.dart';
import '../modules/teacher/kelas/quiz/quiz_submission_detail/bindings/quiz_submission_detail_binding.dart';
import '../modules/teacher/kelas/quiz/quiz_submission_detail/views/quiz_submission_detail_view.dart';
import '../modules/teacher/kelas/teacher_kelas_selected/bindings/teacher_kelas_selected_binding.dart';
import '../modules/teacher/kelas/teacher_kelas_selected/views/teacher_kelas_selected_view.dart';
import '../modules/teacher/kelas/teacher_qr_sharing/bindings/teacher_qr_sharing_binding.dart';
import '../modules/teacher/kelas/teacher_qr_sharing/views/teacher_qr_sharing_view.dart';
import '../modules/teacher/kelas/tentang_kelas/bindings/tentang_kelas_binding.dart';
import '../modules/teacher/kelas/tentang_kelas/views/tentang_kelas_view.dart';
import '../modules/teacher/kelas/tugas/assignment_detail/bindings/assignment_detail_binding.dart';
import '../modules/teacher/kelas/tugas/assignment_detail/views/assignment_detail_view.dart';
import '../modules/teacher/kelas/tugas/assignment_form/bindings/assignment_form_binding.dart';
import '../modules/teacher/kelas/tugas/assignment_form/views/assignment_form_view.dart';
import '../modules/teacher/kelas/tugas/assignment_submission_detail/bindings/assignment_submission_detail_binding.dart';
import '../modules/teacher/kelas/tugas/assignment_submission_detail/views/assignment_submission_detail_view.dart';
import '../modules/teacher/main/main_teacher/bindings/main_teacher_binding.dart';
import '../modules/teacher/main/main_teacher/views/main_teacher_view.dart';
import '../modules/teacher/profile/profile_teacher/bindings/profile_teacher_binding.dart';
import '../modules/teacher/profile/profile_teacher/views/profile_teacher_view.dart';
import '../modules/password/verify_otp/bindings/verify_otp_binding.dart';
import '../modules/password/verify_otp/views/verify_otp_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: Routes.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.SPLASH,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Routes.SIGNIN,
      page: () => const SigninView(),
      binding: SigninBinding(),
    ),
    GetPage(
      name: Routes.MAIN,
      page: () => const MainView(),
      binding: MainBinding(),
    ),
    GetPage(
      name: Routes.CLASS,
      page: () => const ClassView(),
      binding: ClassBinding(),
    ),
    GetPage(
      name: Routes.PROFILE,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: Routes.QR_SHARING,
      page: () => const QrSharingView(),
      binding: QrSharingBinding(),
    ),
    GetPage(
      name: Routes.SCAN_QR,
      page: () => const ScanQrView(),
      binding: ScanQrBinding(),
    ),
    GetPage(
      name: Routes.DAFTAR_TUGAS,
      page: () => const DaftarTugasView(),
      binding: DaftarTugasBinding(),
    ),
    GetPage(
      name: Routes.KELAS_SELECTED,
      page: () => const KelasSelectedView(),
      binding: KelasSelectedBinding(),
    ),
    GetPage(
      name: Routes.DETAIL_TUGAS,
      page: () => const DetailTugasView(),
      binding: DetailTugasBinding(),
    ),
    GetPage(
      name: Routes.PRESENSI,
      page: () => const PresensiView(),
      binding: PresensiBinding(),
    ),
    GetPage(
      name: Routes.SQAN_QR_PRESENSI,
      page: () => const SqanQrPresensiView(),
      binding: SqanQrPresensiBinding(),
    ),
    GetPage(
      name: Routes.TAMBAH_PRESENSI,
      page: () => TambahPresensiView(),
      binding: TambahPresensiBinding(),
    ),
    GetPage(
      name: Routes.MAIN_TEACHER,
      page: () => const MainTeacherView(),
      binding: MainTeacherBinding(),
    ),
    GetPage(
      name: Routes.HOME_TEACHER,
      page: () => const HomeTeacherView(),
      binding: HomeTeacherBinding(),
    ),
    GetPage(
      name: Routes.CLASS_TEACHER,
      page: () => const ClassTeacherView(),
      binding: ClassTeacherBinding(),
    ),
    GetPage(
      name: Routes.PRESENSI_TEACHER,
      page: () => const PresensiTeacherView(),
      binding: PresensiTeacherBinding(),
    ),
    GetPage(
      name: Routes.PROFILE_TEACHER,
      page: () => const ProfileTeacherView(),
      binding: ProfileTeacherBinding(),
    ),
    GetPage(
      name: Routes.PRESENSI_PARENT,
      page: () => const PresensiParentView(),
      binding: PresensiParentBinding(),
    ),
    GetPage(
      name: Routes.MAIN_PARENT,
      page: () => const MainParentView(),
      binding: MainParentBinding(),
    ),
    GetPage(
      name: Routes.CLASS_PARENT,
      page: () => const ClassParentView(),
      binding: ClassParentBinding(),
    ),
    GetPage(
      name: Routes.PROFILE_PARENT,
      page: () => const ProfileParentView(),
      binding: ProfileParentBinding(),
    ),
    GetPage(
      name: _Paths.HOME_PARENT,
      page: () => const HomeParentView(),
      binding: HomeParentBinding(),
    ),
    GetPage(
      name: _Paths.DETAIL_PRESENSI,
      page: () => const DetailPresensiView(),
      binding: DetailPresensiBinding(),
    ),
    GetPage(
      name: Routes.FORM_ADD_CLASS,
      page: () => const FormAddClassView(),
      binding: FormAddClassBinding(),
    ),
    GetPage(
      name: Routes.TEACHER_KELAS_SELECTED,
      page: () => const TeacherKelasSelectedView(),
      binding: TeacherKelasSelectedBinding(),
    ),
    GetPage(
      name: Routes.MATERIAL_FORM,
      page: () => const MaterialFormView(),
      binding: MaterialFormBinding(),
    ),
    GetPage(
      name: Routes.ASSIGNMENT_FORM,
      page: () => const AssignmentFormView(),
      binding: AssignmentFormBinding(),
    ),
    GetPage(
      name: Routes.QUIZ_FORM,
      page: () => const QuizFormView(),
      binding: QuizFormBinding(),
    ),
    GetPage(
      name: Routes.MATERIAL_DETAIL,
      page: () => const MaterialDetailView(),
      binding: MaterialDetailBinding(),
    ),
    GetPage(
      name: Routes.ASSIGNMENT_DETAIL,
      page: () => const AssignmentDetailView(),
      binding: AssignmentDetailBinding(),
    ),
    GetPage(
      name: Routes.ASSIGNMENT_SUBMISSION_DETAIL,
      page: () => const AssignmentSubmissionDetailView(),
      binding: AssignmentSubmissionDetailBinding(),
    ),
    GetPage(
      name: Routes.QUIZ_SUBMISSION_DETAIL,
      page: () => const QuizSubmissionDetailView(),
      binding: QuizSubmissionDetailBinding(),
    ),
    GetPage(
      name: Routes.TENTANG_KELAS,
      page: () => const TentangKelasView(),
      binding: TentangKelasBinding(),
    ),
    GetPage(
      name: Routes.CLASS_STUDENT_DETAIL,
      page: () => const ClassStudentDetailView(),
      binding: ClassStudentDetailBinding(),
    ),
    GetPage(
      name: Routes.TEACHER_QR_SHARING,
      page: () => const TeacherQrSharingView(),
      binding: TeacherQrSharingBinding(),
    ),
    GetPage(
      name: Routes.MATERI_SELECTED,
      page: () => const MateriSelectedView(),
      binding: MateriSelectedBinding(),
    ),
    GetPage(
      name: Routes.STUDENT_QUIZ,
      page: () => const StudentQuizView(),
      binding: StudentQuizBinding(),
    ),
    GetPage(
      name: Routes.PARENT_QUIZ_DETAIL,
      page: () => const ParentQuizDetailView(),
      binding: ParentQuizDetailBinding(),
    ),
    GetPage(
      name: Routes.PARENT_ASSIGNMENT_DETAIL,
      page: () => const ParentAssignmentDetailView(),
      binding: ParentAssignmentDetailBinding(),
    ),
    GetPage(
      name: Routes.NOTIFICATION,
      page: () => const NotificationView(),
      binding: NotificationBinding(),
    ),
    GetPage(
      name: Routes.FORGOT_PASSWORD,
      page: () => const ForgotPasswordView(),
      binding: ForgotPasswordBinding(),
    ),
    GetPage(
      name: Routes.VERIFY_OTP,
      page: () => const VerifyOtpView(),
      binding: VerifyOtpBinding(),
    ),
    GetPage(
      name: Routes.CHANGE_PASSWORD,
      page: () => const ChangePasswordView(),
      binding: ChangePasswordBinding(),
    ),
  ];
}
