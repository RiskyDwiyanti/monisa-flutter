import 'package:flutter/material.dart';
import 'package:monisa/app/modules/notification/controllers/notification_controller.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

class NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  static const _grey = Color(0xFFBDBDBD);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.black, width: 1),
          ),
          child: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Avatar(notification: notification),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: RichText(text: _buildText()),
                    ),
                  ),
                ],
              ),
              if (!notification.isRead)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.Tangerine,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.black, width: 1),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  TextSpan _buildText() {
    final base = AppText.Body1_Regular.copyWith(color: AppColors.black);
    final bold = AppText.Body1_SemiBold;

    final spans = <InlineSpan>[];
    final message = notification.message;
    final highlights = notification.highlights;

    if (highlights.isEmpty) {
      spans.add(TextSpan(text: message, style: base));
    } else {
      final pattern = RegExp(highlights.map(RegExp.escape).join('|'));
      var cursor = 0;

      for (final m in pattern.allMatches(message)) {
        if (m.start > cursor) {
          spans.add(TextSpan(text: message.substring(cursor, m.start), style: base));
        }
        spans.add(TextSpan(text: m.group(0), style: bold));
        cursor = m.end;
      }
      if (cursor < message.length) {
        spans.add(TextSpan(text: message.substring(cursor), style: base));
      }
    }

    spans.add(TextSpan(
      text: ' - ${notification.timeAgo}',
      style: base.copyWith(color: _grey),
    ));

    return TextSpan(children: spans);
  }
}

class _Avatar extends StatelessWidget {
  final NotificationModel notification;

  const _Avatar({required this.notification});

  @override
  Widget build(BuildContext context) {
    final photo = notification.actorPhoto;

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.black, width: 1),
      ),
      child: ClipOval(
        child: photo != null
            ? Image.network(
                photo,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _fallback(),
              )
            : _fallback(),
      ),
    );
  }

  Widget _fallback() {
    final name = notification.actorName;

    return Container(
      color: AppColors.Sky,
      alignment: Alignment.center,
      child: notification.isSystem || name.isEmpty
          ? const Icon(Icons.notifications_none, size: 20, color: Colors.black)
          : Text(
              name[0].toUpperCase(),
              style: AppText.Body1_SemiBold.copyWith(color: AppColors.black),
            ),
    );
  }
}