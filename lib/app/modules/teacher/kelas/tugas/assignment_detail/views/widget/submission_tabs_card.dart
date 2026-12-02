import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:monisa/app/modules/teacher/kelas/class_info/views/widget/info_widgets.dart';
import 'package:monisa/app/theme/app_colors.dart';
import 'package:monisa/app/theme/app_text.dart';

import '../../controllers/assignment_detail_controller.dart';

/// Kartu berisi tab "Selesai" / "Belum terkumpul" beserta daftar siswa.
class SubmissionTabsCard extends StatelessWidget {
  final AssignmentDetailController controller;
  final int maxScore;

  const SubmissionTabsCard({
    super.key,
    required this.controller,
    required this.maxScore,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selected = controller.selectedTab.value;

      return Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.black, width: 1),
        ),
        child: Column(
          children: [
            _TabBar(
              selectedIndex: selected,
              onChanged: controller.onTabChanged,
            ),
            if (selected == 0)
              _CompletedList(
                items: controller.completedSubmissions,
                maxScore: maxScore,
                onTap: controller.onSubmissionTap,
              )
            else
              _NotSubmittedList(
                items: controller.notSubmittedStudents,
                maxScore: maxScore,
              ),
          ],
        ),
      );
    });
  }
}

// ============== TAB BAR ==============
class _TabBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _TabBar({required this.selectedIndex, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.black, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              label: 'Selesai',
              isSelected: selectedIndex == 0,
              onTap: () => onChanged(0),
              isLeft: true,
            ),
          ),
          Expanded(
            child: _TabButton(
              label: 'Belum terkumpul',
              isSelected: selectedIndex == 1,
              onTap: () => onChanged(1),
              isLeft: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isLeft;

  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.isLeft,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.Tangerine : AppColors.white,
          borderRadius: BorderRadius.only(
            topLeft: isLeft ? const Radius.circular(19) : Radius.zero,
            topRight: !isLeft ? const Radius.circular(19) : Radius.zero,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppText.SubHeader_SemiBold.copyWith(
            color: isSelected ? AppColors.white : AppColors.black,
          ),
        ),
      ),
    );
  }
}

// ============== LIST ==============
class _CompletedList extends StatelessWidget {
  final List<SubmissionItem> items;
  final int maxScore;
  final ValueChanged<SubmissionItem> onTap;

  const _CompletedList({
    required this.items,
    required this.maxScore,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const _EmptyMessage('Belum ada siswa yang mengumpulkan.');
    }

    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          _StudentTile(
            id: items[i].studentId,
            name: items[i].studentName,
            trailing: '${items[i].score ?? '-'}/$maxScore',
            isLast: i == items.length - 1,
            onTap: () => onTap(items[i]),
          ),
      ],
    );
  }
}

class _NotSubmittedList extends StatelessWidget {
  final List<UnsubmittedStudent> items;
  final int maxScore;

  const _NotSubmittedList({required this.items, required this.maxScore});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const _EmptyMessage('Semua siswa sudah mengumpulkan.');
    }

    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          _StudentTile(
            id: items[i].id,
            name: items[i].name,
            trailing: '-/$maxScore',
            isLast: i == items.length - 1,
          ),
      ],
    );
  }
}

class _StudentTile extends StatelessWidget {
  final int id;
  final String name;
  final String trailing;
  final bool isLast;
  final VoidCallback? onTap;

  const _StudentTile({
    required this.id,
    required this.name,
    required this.trailing,
    required this.isLast,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: AppColors.black, width: 1),
                ),
        ),
        child: Row(
          children: [
            InfoAvatar(
              url: null,
              name: name,
              size: 50,
              color: InfoAvatar.colorFor(id),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(name, style: AppText.SubHeader_SemiBold)),
            Text(trailing, style: AppText.SubHeader_SemiBold),
          ],
        ),
      ),
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  final String text;

  const _EmptyMessage(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Text(text, style: AppText.Body1_SemiBold),
    );
  }
}