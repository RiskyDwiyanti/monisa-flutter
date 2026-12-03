import 'package:get/get.dart';
import 'package:monisa/app/data/services/presensi_service.dart';
import 'package:monisa/app/utils/file_launcher.dart';

enum StatusPresensi {
  hadir,
  izin,
  sakit,
  alpha,
  libur,
}

class PresensiHari {
  final int tanggal;
  final StatusPresensi status;
 
  PresensiHari({required this.tanggal, required this.status});
}

// model untuk rekap kehadiran
class RekapKehadiran {
  final int hadir;
  final int izin;
  final int sakit;
  final int alpha;
  final int libur;
 
  RekapKehadiran({
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alpha,
    required this.libur,
  });
}

// model untuk info presensi
class InfoPresensi {
  final DateTime tanggal;
  final String status;
  final String? jam;
  final String? lokasiKelas;
  final String? keterangan;
  final String? lampiran;

  InfoPresensi({
    required this.tanggal,
    required this.status,
    this.jam,
    this.lokasiKelas,
    this.keterangan,
    this.lampiran,
  });
}

class PresensiParentController extends GetxController {
  //TODO: Implement PresensiParentController
  final PresensiService _presensiService = PresensiService();
  final focusedMonth = DateTime(2026, 5).obs;
  final selectedSemester = 'Semester 4'.obs;
  final List<String> semesterList = [
    'Semester 1',
    'Semester 2',
    'Semester 3',
    'Semester 4',
    'Semester 5',
    'Semester 6',
  ];

  // Info presensi terkini
  static const _namaHari = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', "Jum'at", 'Sabtu', 'Minggu',
  ];
  static const _namaBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  final Rxn<InfoPresensi> infoPresensi = Rxn<InfoPresensi>();
  final RxBool isLoadingLatestAttendance = false.obs;

  String get hariIni {
    final t = infoPresensi.value?.tanggal;
    return t == null ? '-' : _namaHari[t.weekday - 1];
  }

  String get tanggalHariIni {
    final t = infoPresensi.value?.tanggal;
    return t == null ? '-' : '${t.day} ${_namaBulan[t.month - 1]} ${t.year}';
  }

  String get lokasiKelas => infoPresensi.value?.lokasiKelas ?? '-';
  String get waktuMasuk => infoPresensi.value?.jam ?? '-';
  String get keterangan => infoPresensi.value?.keterangan ?? '-';
  int get jumlahLampiran => (infoPresensi.value?.lampiran?.isNotEmpty ?? false) ? 1 : 0;

  final RxMap<DateTime, String> attendanceStatus = <DateTime, String>{}.obs;
  final RxBool isLoadingAttendance = false.obs;

  // Rekap
  final int rekapHadir = 125;
  final int rekapIzin = 4;
  final int rekapSakit = 3;
  final int rekapAlpha = 1;
  final int rekapLibur = 45;

  int get rekapTotal => rekapHadir + rekapIzin + rekapSakit + rekapAlpha + rekapLibur;

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();
    fetchAttendance(
      focusedMonth.value.year,
      focusedMonth.value.month,
    );

    fetchLatestAttendance();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  void increment() => count.value++;

  Future<void> fetchAttendance(int year, int month) async {
    try {
      isLoadingAttendance.value = true;

      final result = await _presensiService.getParentAttendances(
        year: year,
        month: month,
      );

      if (result['success'] == true && result['data'] != null) {
        final List rawList = result['data'] as List;
        final Map<DateTime, String> parsed = {};

        for (final item in rawList) {
          final tanggalStr = item['tanggal'];
          final status = item['status'];

          if (tanggalStr == null || status == null) continue;

          final date = DateTime.parse(tanggalStr.toString());
          parsed[DateTime(date.year, date.month, date.day)] =
              status.toString().toLowerCase();
        }

        // Hapus data lama utk bulan ini supaya tidak stale, lalu masukkan
        // hasil fetch terbaru.
        attendanceStatus.removeWhere(
          (key, value) => key.year == year && key.month == month,
        );
        attendanceStatus.addAll(parsed);
      } else {
        Get.snackbar(
          'Gagal',
          result['message'] ?? 'Gagal memuat data presensi.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      } catch (e) {
      Get.snackbar(
        'Error',
        'Terjadi kesalahan saat memuat data presensi.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingAttendance.value = false;
    }
  }

  Future<void> fetchLatestAttendance() async {
    try {
      isLoadingLatestAttendance.value = true;

      final result = await _presensiService.getLatestParentAttendance();
      print('LATEST RESULT: $result');

      if (result['success'] == true) {

        final data = result['data'];

        // Belum ada presensi
        if (data == null) {
          infoPresensi.value = null;
          return;
        }

        final tanggal = DateTime.parse(data['tanggal'].toString());

        infoPresensi.value = InfoPresensi(
          tanggal: tanggal,
          status: data['status']?.toString().toLowerCase() ?? '',
          jam: data['jam']?.toString(),
          lokasiKelas: data['rombel']?['name']?.toString(),
          keterangan: data['keterangan']?.toString(),
                    lampiran: _parseLampiran(data['lampiran_url'] ?? data['lampiran']),
        );
      } else {
        Get.snackbar(
          'Gagal',
          result['message'] ??
              'Gagal memuat presensi terbaru.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Terjadi kesalahan saat memuat presensi terbaru.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingLatestAttendance.value = false;
    }
  }

  /// Ubah path lampiran dari API menjadi URL penuh.
  String? _parseLampiran(dynamic value) {
    var raw = value?.toString().trim() ?? '';
    if (raw.isEmpty) return null;

    if (!raw.startsWith('http') && !raw.startsWith('/')) {
      raw = raw.startsWith('storage/') ? '/$raw' : '/storage/$raw';
    }
    return resolveFileUrl(raw);
  }

  /// Unduh lampiran lalu buka dengan aplikasi di luar Monisa.
  Future<void> openLampiran() async {
    final url = infoPresensi.value?.lampiran;
    if (url == null || url.isEmpty) return;

    print('Buka lampiran: $url');

    final segments = Uri.tryParse(url)?.pathSegments ?? const <String>[];
    await openFileExternally(
      url,
      fileName: segments.isNotEmpty ? segments.last : 'lampiran.jpg',
    );
  }

}

