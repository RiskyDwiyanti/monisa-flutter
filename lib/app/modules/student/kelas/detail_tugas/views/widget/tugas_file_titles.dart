import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../../controllers/tambah_tugas_controller.dart';

/// Pratinjau satu file yang akan dikumpulkan, dengan tombol hapus.
class TugasFileCard extends StatefulWidget {
  final AttachedFile file;
  final VoidCallback onRemove;

  const TugasFileCard({super.key, required this.file, required this.onRemove});

  @override
  State<TugasFileCard> createState() => _TugasFileCardState();
}

class _TugasFileCardState extends State<TugasFileCard> {
  // Dibaca sekali supaya gambar tidak berkedip setiap daftar file berubah.
  late final Future<Uint8List> _bytes = widget.file.xFile.readAsBytes();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.black, width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: double.infinity,
                color: const Color(0xFFF0EBE0),
                child: FutureBuilder<Uint8List>(
                  future: _bytes,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      return Image.memory(snapshot.data!, fit: BoxFit.cover);
                    }
                    if (snapshot.hasError) {
                      return const Center(
                        child: Icon(Icons.broken_image,
                            size: 40, color: Colors.black38),
                      );
                    }
                    return const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                widget.file.name,
                style: AppText.Body2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: widget.onRemove,
              child: const Icon(Icons.close, size: 16, color: Colors.black54),
            ),
          ],
        ),
      ],
    );
  }
}

/// Kotak "+" untuk menambah file.
class TugasAddFileButton extends StatelessWidget {
  final VoidCallback onTap;

  const TugasAddFileButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.black, width: 1),
        ),
        child: const Center(
          child: Icon(Icons.add, size: 36, color: AppColors.black),
        ),
      ),
    );
  }
}