import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:monisa/app/modules/notification/views/widget/notification_card.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../controllers/notification_controller.dart';

class NotificationView extends GetView<NotificationController> {
  const NotificationView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 52, 24, 20),
              child: Row(
                children: [
                  InkWell(
                    onTap: Get.back,
                    child: const Icon(Icons.arrow_back, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Text('Notifikasi', style: AppText.Header1),
                ],
              ),
            ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Obx(() {
      if (controller.isLoading.value && controller.items.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.errorMessage.value != null && controller.items.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(controller.errorMessage.value!, style: AppText.Body1_SemiBold),
              const SizedBox(height: 12),
              TextButton(onPressed: controller.fetch, child: const Text('Coba lagi')),
            ],
          ),
        );
      }

      if (controller.items.isEmpty) {
        return RefreshIndicator(
          onRefresh: controller.fetch,
          child: ListView(
            children: [
              const SizedBox(height: 120),
              Center(child: Text('Belum ada notifikasi', style: AppText.Body1_SemiBold)),
            ],
          ),
        );
      }

      final rows = controller.rows;
      final loadingMore = controller.isLoadingMore.value;

      return RefreshIndicator(
        onRefresh: controller.fetch,
        child: ListView.builder(
          controller: controller.scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          itemCount: rows.length + (loadingMore ? 1 : 0),
          itemBuilder: (_, i) {
            if (i >= rows.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final row = rows[i];

            if (row is String) {
              return Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 12, bottom: 12),
                child: Text(row, style: AppText.SubHeader_SemiBold),
              );
            }

            final n = row as NotificationModel;
            return NotificationCard(
              notification: n,
              onTap: () => controller.onTapNotification(n),
            );
          },
        ),
      );
    });
  }

}
