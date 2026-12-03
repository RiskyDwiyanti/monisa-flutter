import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';
import 'package:monisa/app/utils/file_launcher.dart';

import '../../controllers/home_parent_controller.dart'; // sesuaikan path

class LatestAttendanceRow extends StatelessWidget {
  final LatestAttendanceModel data;

  const LatestAttendanceRow({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final status = data.status == StatusPresensi.none
        ? '-'
        : data.status.name[0].toUpperCase() + data.status.name.substring(1);
    final first = data.lampiran.isEmpty ? null : data.lampiran.first;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          _dateBox(),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${data.time} WIB', style: AppText.Body1_SemiBold),
                const SizedBox(height: 4),
                Text('Keterangan: $status', style: AppText.Body1_Regular),
                const SizedBox(height: 4),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: first == null ? null : () => _open(first),
                  child: Row(
                    children: [
                      const Icon(Icons.attach_file, size: 16),
                      const SizedBox(width: 4),
                      Text('${data.lampiranCount} Lampiran', style: AppText.Body2),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (first != null) ...[
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => _open(first),
              child: _frame(
                width: 90,
                height: 80,
                child: Image.network(
                  first,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Center(child: Icon(Icons.insert_drive_file)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _open(String url) {
    final segments = Uri.parse(url).pathSegments;
    openFileExternally(url,
        fileName: segments.isEmpty ? 'lampiran' : segments.last);
  }

  Widget _dateBox() {
    return _frame(
      width: 60,
      height: 70,
      child: Column(
        children: [
          Container(height: 14, color: AppColors.Tangerine),
          const Divider(height: 1, color: AppColors.black),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text('${data.date.day}', style: AppText.Header2),
                  Text(DateFormat('MMM', 'id_ID').format(data.date),
                      style: AppText.Body2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _frame({
    required double width,
    required double height,
    required Widget child,
  }) {
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.black),
      ),
      child: child,
    );
  }
}