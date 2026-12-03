import 'package:get/get.dart';
import 'package:monisa/app/data/services/presensi_service.dart';
import 'package:monisa/app/utils/file_launcher.dart';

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

class PresensiController extends GetxController {
  final PresensiService _presensiService = PresensiService();
  final focusedMonth = DateTime.now().obs;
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
  final hariIni = ''.obs;
  final tanggalHariIni = ''.obs;
  final lokasiKelas = 'Belum Presensi'.obs;
  final waktuMasuk = 'Belum Presensi'.obs;
  final keterangan = '-'.obs;
  final jumlahLampiran = 0.obs;
  final lampiranUrl = ''.obs;
  final sudahPresensi = false.obs;

  static const _hari = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', "Jum'at", 'Sabtu', 'Minggu',
  ];

  static const _bulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  final RxMap<DateTime, String> attendanceStatus = <DateTime, String>{}.obs;
  final RxBool isLoadingAttendance = false.obs;

  // Rekap (statis)
  final int rekapHadir = 125;
  final int rekapIzin = 4;
  final int rekapSakit = 3;
  final int rekapAlpha = 1;
  final int rekapLibur = 45;

  int get rekapTotal => rekapHadir + rekapIzin + rekapSakit + rekapAlpha + rekapLibur;

  @override
  void onInit() {
    super.onInit();
    fetchToday();
  }

  void _setToday(DateTime now) {
    hariIni.value = _hari[now.weekday - 1];
    tanggalHariIni.value = '${now.day} ${_bulan[now.month - 1]} ${now.year}';
  }

  String _rombelName(Map? item) {
    if (item == null) return '-';
    final name = item['rombel_name'] ??
        (item['rombel'] is Map ? item['rombel']['name'] : null);
    return name?.toString() ?? '-';
  }

  String _capitalize(String s) =>
      s.isEmpty ? '-' : s[0].toUpperCase() + s.substring(1);

  /// Isi kartu info dengan presensi hari ini.
  Future<void> fetchToday() async {
    final now = DateTime.now();
    _setToday(now);

    try {
      final result = await _presensiService.getAttendances(
        year: now.year,
        month: now.month,
      );

      if (result['success'] != true || result['data'] is! List) return;

      final list = (result['data'] as List).whereType<Map>().toList();

      Map? today;
      Map? latest; // data diurutkan terbaru lebih dulu

      for (final item in list) {
        final d = DateTime.tryParse(item['tanggal']?.toString() ?? '');
        if (d == null) continue;

        latest ??= item;

        if (d.year == now.year && d.month == now.month && d.day == now.day) {
          today = item;
          break;
        }
      }

      // Rombel diambil dari presensi hari ini, atau presensi terakhir bulan ini.
      lokasiKelas.value = _rombelName(today ?? latest);

      if (today != null) {
        sudahPresensi.value = true;
        waktuMasuk.value = today['jam']?.toString() ?? '--:--:--';
        keterangan.value = _capitalize(today['status']?.toString() ?? '');
        lampiranUrl.value = _parseLampiran(today);
        jumlahLampiran.value = (today['lampiran_url'] ?? today['lampiran']) != null ? 1 : 0;
      } else {
        sudahPresensi.value = false;
        waktuMasuk.value = '--:--:--';
        keterangan.value = '-';
        lampiranUrl.value = '';
        jumlahLampiran.value = 0;
      }
    } catch (e) {
      print('fetchToday error: $e');
    }
  }

    /// Ambil URL lampiran. Mendukung URL penuh maupun path storage Laravel.
  String _parseLampiran(Map item) {
    var raw = (item['lampiran_url'] ?? item['lampiran'])?.toString().trim() ?? '';
    if (raw.isEmpty) return '';

    if (!raw.startsWith('http') && !raw.startsWith('/')) {
      raw = raw.startsWith('storage/') ? '/$raw' : '/storage/$raw';
    }
    return resolveFileUrl(raw);
  }

  /// Buka lampiran presensi di luar aplikasi.
  Future<void> openLampiran() async {
    final url = lampiranUrl.value;
    if (url.isEmpty) return;

    final segments = Uri.tryParse(url)?.pathSegments ?? const <String>[];
    await openFileExternally(
      url,
      fileName: segments.isNotEmpty ? segments.last : 'lampiran',
    );
  }

  Future<void> fetchAttendance(int year, int month) async {
    try {
      isLoadingAttendance.value = true;

      final result = await _presensiService.getAttendances(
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

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }
}
