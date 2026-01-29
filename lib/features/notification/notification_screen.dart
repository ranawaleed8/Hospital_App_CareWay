// notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/notification/NotificationProvider.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

// notifications_screen.dart
class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('ar', timeago.ArMessages());
    // تحديث أول ما تفتح الصفحة
    ref.read(notificationProvider.notifier).loadNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationProvider);
    return Scaffold(
      backgroundColor: Color(0xFFFFFFFF),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'الإشعارات',
          style: TextStyle(
            color: Color(0xFF11699C),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.double_arrow_outlined, // 👈 أيقونة الإغلاق
              color: Color(0xFF11699C),
              size: 28,
            ),
            onPressed: () {
              Navigator.pop(context); // 👈 يقفل الصفحة
            },
          ),
        ],
      ),
      body:
          state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : state.error != null
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 80,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(state.error!),
                    ElevatedButton(
                      onPressed:
                          () =>
                              ref
                                  .read(notificationProvider.notifier)
                                  .loadNotifications(),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              )
              : state.notifications.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.notifications_off_outlined,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'لا توجد إشعارات حاليًا',
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              )
              : RefreshIndicator(
                onRefresh:
                    () =>
                        ref
                            .read(notificationProvider.notifier)
                            .loadNotifications(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: state.notifications.length,
                  itemBuilder: (context, index) {
                    final n = state.notifications[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 9,
                      color: Colors.white,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: Stack(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor:
                                  n.isRead
                                      ? Colors.grey.shade300
                                      : Color(0x6711699C),
                              child: Icon(
                                Icons.local_shipping,
                                color:
                                    n.isRead ? Colors.grey : Color(0xFF11699C),
                                size: 28,
                              ),
                            ),
                            if (!n.isRead)
                              Positioned(
                                right: 4,
                                top: 4,
                                child: Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        title: Text(
                          n.message,
                          style: TextStyle(
                            fontWeight:
                                n.isRead ? FontWeight.w500 : FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            timeago.format(n.createdAt, locale: 'ar'),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                        ),
                        trailing:
                            n.isRead
                                ? null
                                : IconButton(
                                  icon: const Icon(
                                    Icons.mark_email_read_outlined,
                                    color: Color(0xFF11699C),
                                  ),
                                  onPressed:
                                      () => ref
                                          .read(notificationProvider.notifier)
                                          .markAsRead(n.id),
                                ),
                        onTap: () {
                          if (!n.isRead) {
                            ref
                                .read(notificationProvider.notifier)
                                .markAsRead(n.id);
                          }
                          // Navigator to order details
                        },
                      ),
                    );
                  },
                ),
              ),
    );
  }
}
