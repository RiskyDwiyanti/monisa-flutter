import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:monisa/app/config/api_config.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Ubah path relatif dari API (/storage/...) menjadi URL penuh.
String resolveFileUrl(String url) {
  if (url.isEmpty) return url;
  return Uri.parse(ApiConfig.baseUrl).resolve(url).toString();
}

/// Buka file. Di HP: unduh dulu lalu buka dengan aplikasi pilihan.
/// Di web: buka di tab baru.
/// [fileName] penting diisi (pakai nama asli file) supaya ekstensinya benar.
Future<void> openFileExternally(String url, {String? fileName}) async {
  final resolved = resolveFileUrl(url);

  if (resolved.isEmpty) {
    Get.snackbar('Gagal', 'Tautan file tidak tersedia.');
    return;
  }

  final uri = Uri.tryParse(resolved);
  if (uri == null) {
    Get.snackbar('Gagal', 'Tautan file tidak valid.');
    return;
  }

  // Web tidak punya penyimpanan lokal, jadi tetap buka lewat browser.
  if (kIsWeb) {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) Get.snackbar('Gagal', 'Tidak dapat membuka file.');
    return;
  }

  Get.dialog(
    const Center(child: CircularProgressIndicator()),
    barrierDismissible: false,
  );

  try {
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }

    final dir = await getTemporaryDirectory();
    final name = _safeFileName(
      fileName ?? (uri.pathSegments.isNotEmpty ? uri.pathSegments.last : 'file'),
    );
    final file = File('${dir.path}/${resolved.hashCode}_$name');
    await file.writeAsBytes(response.bodyBytes);

    _closeLoading();

    final result = await OpenFilex.open(file.path);
    if (result.type == ResultType.noAppToOpen) {
      Get.snackbar('Gagal', 'Tidak ada aplikasi untuk membuka file ini.');
    } else if (result.type != ResultType.done) {
      Get.snackbar('Gagal', 'File tidak dapat dibuka.');
    }
  } catch (_) {
    _closeLoading();
    Get.snackbar('Gagal', 'Tidak dapat mengunduh file.');
  }
}

void _closeLoading() {
  if (Get.isDialogOpen == true) Get.back();
}

String _safeFileName(String name) =>
    name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');