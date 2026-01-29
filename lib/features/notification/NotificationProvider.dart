import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/notification/notification_model.dart';
import 'package:g_project/features/notification/notification_service.dart';
import 'package:g_project/features/notification/api_service.dart';

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
      return NotificationNotifier();
    });

class NotificationState {
  final List<AppNotification> notifications;
  final int unreadCount;
  final bool isLoading;
  final String? error;

  NotificationState({
    this.notifications = const [],
    this.unreadCount = 0,
    this.isLoading = false,
    this.error,
  });

  NotificationState copyWith({
    List<AppNotification>? notifications,
    int? unreadCount,
    bool? isLoading,
    String? error,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// notification_provider.dart
class NotificationNotifier extends StateNotifier<NotificationState> {
  NotificationNotifier() : super(NotificationState(isLoading: true)) {
    loadNotifications();
    _listenToFcm();
  }

  Future<void> loadNotifications() async {
    try {
      final rawData = await NotificationApiService.getNotifications();

      final List<AppNotification> parsedNotifications =
          (rawData['notifications'] as List)
              .map((json) => AppNotification.fromJson(json))
              .toList();

      state = state.copyWith(
        notifications: parsedNotifications,
        unreadCount: rawData['unread_count'] as int,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await NotificationApiService.markAsRead(id);
      // تحديث محلي بدون reload كامل (أسرع وأحسن)
      state = state.copyWith(
        notifications:
            state.notifications.map((n) {
              return n.id == id
                  ? AppNotification(
                    id: n.id,
                    message: n.message,
                    orderId: n.orderId,
                    createdAt: n.createdAt,
                    readAt: DateTime.now(), // أو null → حسب الـ API
                  )
                  : n;
            }).toList(),
        unreadCount: state.unreadCount - 1,
      );
    } catch (e) {
      // ممكن تعملي snackbar
    }
  }

  void _listenToFcm() {
    NotificationService.onNotificationReceived.listen((_) {
      loadNotifications(); // أو ممكن تعملي insert في الأول لو عايزة
    });
  }

  @override
  void dispose() {
    // مهم جدًا عشان مفيش memory leak
    super.dispose();
  }
}
