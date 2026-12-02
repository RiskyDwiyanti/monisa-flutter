part of 'app_pages.dart';
// DO NOT EDIT. This is code generated via package:get_cli/get_cli.dart

abstract class Routes {
  Routes._();
  static const HOME = _Paths.STUDENT + _Paths.HOME;
  static const SPLASH = _Paths.AUTH + _Paths.SPLASH;
  static const SIGNIN = _Paths.AUTH + _Paths.SIGNIN;
  static const MAIN = _Paths.MAIN;
  static const CLASS = _Paths.STUDENT + _Paths.CLASS;
  static const PROFILE = _Paths.STUDENT + _Paths.PROFILE;
  static const QR_SHARING = _Paths.STUDENT + _Paths.QR_SHARING;
  static const SCAN_QR = _Paths.STUDENT + _Paths.SCAN_QR;
  static const DAFTAR_TUGAS = _Paths.STUDENT + _Paths.DAFTAR_TUGAS;
  static const KELAS_SELECTED = _Paths.STUDENT + _Paths.KELAS_SELECTED;
  static const DETAIL_TUGAS = _Paths.STUDENT + _Paths.DETAIL_TUGAS;
  static const PRESENSI = _Paths.STUDENT + _Paths.PRESENSI;
  static const SQAN_QR_PRESENSI = _Paths.STUDENT + _Paths.SQAN_QR_PRESENSI;
  static const TAMBAH_PRESENSI = _Paths.STUDENT + _Paths.TAMBAH_PRESENSI;
  static const MAIN_TEACHER = _Paths.TEACHER + _Paths.MAIN_TEACHER;
  static const HOME_TEACHER = _Paths.TEACHER + _Paths.HOME_TEACHER;
  static const CLASS_TEACHER = _Paths.TEACHER + _Paths.CLASS_TEACHER;
  static const PRESENSI_TEACHER = _Paths.TEACHER + _Paths.PRESENSI_TEACHER;
  static const PROFILE_TEACHER = _Paths.TEACHER + _Paths.PROFILE_TEACHER;
  static const PRESENSI_PARENT = _Paths.PARENT + _Paths.PRESENSI_PARENT;
  static const MAIN_PARENT = _Paths.PARENT + _Paths.MAIN_PARENT;
  static const CLASS_PARENT = _Paths.PARENT + _Paths.CLASS_PARENT;
  static const PROFILE_PARENT = _Paths.PARENT + _Paths.PROFILE_PARENT;
  static const HOME_PARENT = _Paths.PARENT + _Paths.HOME_PARENT;
  static const DETAIL_PRESENSI =
      _Paths.TEACHER + _Paths.KEHADIRAN + _Paths.DETAIL_PRESENSI;
  static const FORM_ADD_CLASS =
      _Paths.TEACHER + _Paths.KELAS + _Paths.FORM_ADD_CLASS;
  static const TEACHER_KELAS_SELECTED =
      _Paths.TEACHER + _Paths.KELAS + _Paths.TEACHER_KELAS_SELECTED;
  static const MATERIAL_FORM =
      _Paths.TEACHER + _Paths.KELAS + _Paths.MATERI + _Paths.MATERIAL_FORM;
  static const ASSIGNMENT_FORM =
      _Paths.TEACHER + _Paths.KELAS + _Paths.TUGAS + _Paths.ASSIGNMENT_FORM;
  static const QUIZ_FORM = _Paths.TEACHER + _Paths.KELAS + _Paths.QUIZ_FORM;
  static const TEACHER_MATERIAL_DETAIL = _Paths.TEACHER +
      _Paths.KELAS +
      _Paths.MATERI +
      _Paths.TEACHER_MATERIAL_DETAIL;
  static const MATERIAL_DETAIL =
      _Paths.TEACHER + _Paths.KELAS + _Paths.MATERI + _Paths.MATERIAL_DETAIL;
  static const ASSIGNMENT_DETAIL =
      _Paths.TEACHER + _Paths.KELAS + _Paths.ASSIGNMENT_DETAIL;
  static const ASSIGNMENT_SUBMISSION_DETAIL =
      _Paths.TEACHER + _Paths.KELAS + _Paths.ASSIGNMENT_SUBMISSION_DETAIL;
  static const QUIZ_SUBMISSION_DETAIL =
      _Paths.TEACHER + _Paths.KELAS + _Paths.QUIZ_SUBMISSION_DETAIL;
  static const TENTANG_KELAS =
      _Paths.TEACHER + _Paths.KELAS + _Paths.TENTANG_KELAS;
  static const CLASS_STUDENT_DETAIL =
      _Paths.TEACHER + _Paths.KELAS + _Paths.CLASS_STUDENT_DETAIL;
  static const TEACHER_QR_SHARING =
      _Paths.TEACHER + _Paths.KELAS + _Paths.TEACHER_QR_SHARING;
  static const DETAIL_MATERI =
      _Paths.STUDENT + _Paths.KELAS + _Paths.DETAIL_MATERI;
  static const MATERI_SELECTED =
      _Paths.STUDENT + _Paths.KELAS + _Paths.MATERI_SELECTED;
  static const STUDENT_QUIZ =
      _Paths.STUDENT + _Paths.KELAS + _Paths.STUDENT_QUIZ;
  static const PARENT_QUIZ_DETAIL =
      _Paths.PARENT + _Paths.TUGAS + _Paths.PARENT_QUIZ_DETAIL;
  static const PARENT_ASSIGNMENT_DETAIL =
      _Paths.PARENT + _Paths.TUGAS + _Paths.PARENT_ASSIGNMENT_DETAIL;
  static const NOTIFICATION = _Paths.NOTIFICATION;
  static const FORGOT_PASSWORD = _Paths.FORGOT_PASSWORD;
  static const VERIFY_OTP = _Paths.VERIFY_OTP;
  static const CHANGE_PASSWORD = _Paths.CHANGE_PASSWORD;
}

abstract class _Paths {
  _Paths._();
  static const AUTH = '/auth';
  static const STUDENT = '/student';
  static const TEACHER = '/teacher';
  static const PARENT = '/parent';
  static const KEHADIRAN = '/kehadiran';
  static const KELAS = '/kelas';
  static const MATERI = '/materi';
  static const TUGAS = '/tugas';
  static const HOME = '/home';
  static const SPLASH = '/splash';
  static const SIGNIN = '/signin';
  static const MAIN = '/main';
  static const CLASS = '/class';
  static const PROFILE = '/profile';
  static const QR_SHARING = '/qr-sharing';
  static const SCAN_QR = '/scan-qr';
  static const DAFTAR_TUGAS = '/daftar-tugas';
  static const KELAS_SELECTED = '/kelas-selected';
  static const DETAIL_TUGAS = '/detail-tugas';
  static const PRESENSI = '/presensi';
  static const SQAN_QR_PRESENSI = '/sqan-qr-presensi';
  static const TAMBAH_PRESENSI = '/tambah-presensi';
  static const MAIN_TEACHER = '/main-teacher';
  static const HOME_TEACHER = '/home-teacher';
  static const CLASS_TEACHER = '/class-teacher';
  static const PRESENSI_TEACHER = '/presensi-teacher';
  static const PROFILE_TEACHER = '/profile-teacher';
  static const PRESENSI_PARENT = '/presensi-parent';
  static const MAIN_PARENT = '/main-parent';
  static const CLASS_PARENT = '/class-parent';
  static const PROFILE_PARENT = '/profile-parent';
  static const HOME_PARENT = '/home-parent';
  static const DETAIL_PRESENSI = '/detail-presensi';
  static const FORM_ADD_CLASS = '/form-add-class';
  static const TEACHER_KELAS_SELECTED = '/teacher-kelas-selected';
  static const MATERIAL_FORM = '/material-form';
  static const ASSIGNMENT_FORM = '/assignment-form';
  static const QUIZ_FORM = '/quiz-form';
  static const TEACHER_MATERIAL_DETAIL = '/teacher-material-detail';
  static const MATERIAL_DETAIL = '/material-detail';
  static const ASSIGNMENT_DETAIL = '/assignment-detail';
  static const ASSIGNMENT_SUBMISSION_DETAIL = '/assignment-submission-detail';
  static const QUIZ_SUBMISSION_DETAIL = '/quiz-submission-detail';
  static const TENTANG_KELAS = '/tentang-kelas';
  static const CLASS_STUDENT_DETAIL = '/class-student-detail';
  static const TEACHER_QR_SHARING = '/teacher-qr-sharing';
  static const DETAIL_MATERI = '/detail-materi';
  static const MATERI_SELECTED = '/materi-selected';
  static const STUDENT_QUIZ = '/student-quiz';
  static const PARENT_QUIZ_DETAIL = '/parent-quiz-detail';
  static const PARENT_ASSIGNMENT_DETAIL = '/parent-assignment-detail';
  static const NOTIFICATION = '/notification';
  static const FORGOT_PASSWORD = '/forgot-password';
  static const VERIFY_OTP = '/verify-otp';
  static const CHANGE_PASSWORD = '/change-password';
}
