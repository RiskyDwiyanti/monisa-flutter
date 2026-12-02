import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:monisa/app/modules/parent/home_parent/controllers/home_parent_controller.dart';
import 'package:monisa/app/modules/student/beranda/home/views/widgets/tugas_card.dart';
import 'package:monisa/app/routes/app_pages.dart';
import 'package:monisa/app/theme/app_text.dart';

class TaskListSection extends StatelessWidget {
  final HomeParentController controller;
  const TaskListSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Daftar Tugas', style: AppText.Header2),
            GestureDetector(
              onTap: () {
                Get.toNamed(Routes.CLASS_PARENT);
              },
              child: Text(
                'Lihat semua',
                style: AppText.SubHeader_SemiBold.copyWith(
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text('Monitor pekerjaan anak anda.', style: AppText.SubHeader_Regular),
        const SizedBox(height: 12),
        SizedBox(
          height: 190,
          child: Obx(() {
            // Loading hanya saat data belum pernah masuk
            if (controller.isLoading.value &&
                controller.homeData.value == null) {
              return const Center(child: CircularProgressIndicator());
            }

            final tugas = controller.tugasList;
            if (tugas.isEmpty) {
              return Center(
                child: Text(
                  'Belum ada tugas atau quiz.',
                  style: AppText.SubHeader_Regular,
                ),
              );
            }

            return ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: tugas.length,
              itemBuilder: (context, index) {
                final item = tugas[index];
                return GestureDetector(
                  onTap: () => controller.onItemTap(item),
                  child: TugasCard(
                    title: item.title,
                    subject: item.isQuiz ? 'Quiz · ${item.subjectName}' : item.subjectName,
                    status: item.statusLabel,
                    bgColor: item.bgColor,
                    deadline: item.deadlineLabel,
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}