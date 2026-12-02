import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:monisa/app/data/services/notification_service.dart';
import 'package:monisa/app/modules/notification/views/widget/notification_router.dart';

// Model
// Isi dengan origin server, karena Storage::url() mengembalikan path relatif (/storage/...).
const String kStorageBaseUrl = '';

class NotificationModel {
  final String id;
  final String type;
  final String title;
  final String message;
  final Map<String, dynamic> actor;
  final Map<String, dynamic> context;
  final Map<String, dynamic> action;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.actor,
    required this.context,
    required this.action,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> map(dynamic v) =>
        v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

    return NotificationModel(
      id: json['id'].toString(),
      type: json['type']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      actor: map(json['actor']),
      context: map(json['context']),
      action: map(json['action']),
      isRead: json['is_read'] == true,
      createdAt: DateTime.parse(json['created_at'].toString()).toLocal(),
    );
  }

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        type: type,
        title: title,
        message: message,
        actor: actor,
        context: context,
        action: action,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
      );

  bool get isSystem => actor['role'] == 'system';

  String? get actorPhoto {
    final p = actor['photo']?.toString();
    if (p == null || p.isEmpty) return null;
    return p.startsWith('http') ? p : '$kStorageBaseUrl$p';
  }

  String get actorName => actor['name']?.toString() ?? '';

  // Teks yang dicetak tebal pada pesan (nama kelas & nama tugas/kuis).
  List<String> get highlights => [
        context['class_name'],
        context['activity_name'],
        context['assignment_title'],
        context['quiz_title'],
      ].whereType<String>().where((e) => e.isNotEmpty).toList();

  String get timeAgo {
    final d = DateTime.now().difference(createdAt);
    if (d.inMinutes < 1) return 'baru saja';
    if (d.inMinutes < 60) return '${d.inMinutes}m';
    if (d.inHours < 24) return '${d.inHours}j';
    if (d.inDays < 7) return '${d.inDays}h';
    return '${d.inDays ~/ 7}mgg';
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  String get sectionLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(createdAt.year, createdAt.month, createdAt.day);
    final diff = today.difference(day).inDays;

    if (diff <= 0) return 'Hari ini';
    if (diff == 1) return 'Kemarin';
    return '${day.day} ${_months[day.month - 1]} ${day.year}';
  }
}

class NotificationPage {
  final List<NotificationModel> items;
  final int currentPage;
  final int lastPage;

  NotificationPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
  });

  factory NotificationPage.fromJson(Map<String, dynamic> json) {
    final meta = json['meta'] ?? {};
    return NotificationPage(
      items: (json['data'] as List? ?? [])
          .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      currentPage: meta['current_page'] ?? 1,
      lastPage: meta['last_page'] ?? 1,
    );
  }
}

class NotificationController extends GetxController {
  final NotificationService _service = NotificationService();

  late final String role;

  final items = <NotificationModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final errorMessage = RxnString();

  final scrollController = ScrollController();

  int _page = 1;
  int _lastPage = 1;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;
    role = (args is Map ? args['role'] : args)?.toString() ?? 'student';

    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 200) {
        loadMore();
      }
    });

    fetch();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  /// Daftar baris untuk ListView: String = judul grup, NotificationModel = kartu.
  List<Object> get rows {
    final result = <Object>[];
    String? last;

    for (final n in items) {
      final label = n.sectionLabel;
      if (label != last) {
        result.add(label);
        last = label;
      }
      result.add(n);
    }
    return result;
  }

  Future<void> fetch() async {
    isLoading.value = true;
    errorMessage.value = null;

    final res = await _service.getNotifications(role: role, page: 1);

    if (res['success'] == true) {
      final page = NotificationPage.fromJson({
        'data': res['data'],
        'meta': res['meta'],
      });
      _page = page.currentPage;
      _lastPage = page.lastPage;
      items.assignAll(page.items);
    } else {
      errorMessage.value = res['message']?.toString();
    }

    isLoading.value = false;
  }

  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || _page >= _lastPage) return;

    isLoadingMore.value = true;

    final res = await _service.getNotifications(role: role, page: _page + 1);

    if (res['success'] == true) {
      final page = NotificationPage.fromJson({
        'data': res['data'],
        'meta': res['meta'],
      });
      _page = page.currentPage;
      _lastPage = page.lastPage;
      items.addAll(page.items);
    }

    isLoadingMore.value = false;
  }

  Future<void> onTapNotification(NotificationModel n) async {
    if (!n.isRead) {
      final index = items.indexWhere((e) => e.id == n.id);
      if (index != -1) items[index] = n.copyWith(isRead: true);
      _service.markAsRead(role: role, id: n.id);
    }
    NotificationRouter.open(n);
  }

  Future<void> markAllAsRead() async {
    items.assignAll(items.map((e) => e.copyWith(isRead: true)).toList());
    await _service.markAllAsRead(role: role);
  }

}
