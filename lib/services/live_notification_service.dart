import 'package:flutter/foundation.dart';

enum NotificationType {
  assignment,
  statusChange,
  timerAlert,
  csComment,
  deployment,
  qaResult,
}

class LiveNotificationItem {
  final String id;
  final String title;
  final String message;
  final String ticketNumber;
  final NotificationType type;
  final DateTime timestamp;
  bool isRead;

  LiveNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.ticketNumber,
    required this.type,
    required this.timestamp,
    this.isRead = false,
  });

  String get timeAgo {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class LiveNotificationService extends ChangeNotifier {
  static final LiveNotificationService _instance = LiveNotificationService._internal();
  factory LiveNotificationService() => _instance;

  final List<LiveNotificationItem> _notifications = [];

  LiveNotificationService._internal() {
    _seedDefaultNotifications();
  }

  List<LiveNotificationItem> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void _seedDefaultNotifications() {
    final now = DateTime.now();
    _notifications.addAll([
      LiveNotificationItem(
        id: 'notif_1',
        title: 'New Ticket Assigned to You',
        message: 'Manager assigned ticket #ITD-2026-081 (AWB Bulk Upload CSV Failure) to Developer Pratik Nikam.',
        ticketNumber: 'ITD-2026-081',
        type: NotificationType.assignment,
        timestamp: now.subtract(const Duration(minutes: 4)),
      ),
      LiveNotificationItem(
        id: 'notif_2',
        title: 'QA Testing Passed',
        message: 'QA Tester Rohini marked #ITD-2026-079 (Rate Calculator API v2) as PASS and ready for deployment.',
        ticketNumber: 'ITD-2026-079',
        type: NotificationType.qaResult,
        timestamp: now.subtract(const Duration(minutes: 22)),
      ),
      LiveNotificationItem(
        id: 'notif_3',
        title: 'Production Deployment Complete',
        message: 'Dev Lead deployed #ITD-2026-077 (Dispatch Manifest PDF Bug) to Production Cluster.',
        ticketNumber: 'ITD-2026-077',
        type: NotificationType.deployment,
        timestamp: now.subtract(const Duration(hours: 1, minutes: 15)),
      ),
      LiveNotificationItem(
        id: 'notif_4',
        title: 'Urgent CS Comment',
        message: 'CS Lead: "Tata Motors operations requested hotfix release by 4:00 PM today."',
        ticketNumber: 'ITD-2026-076',
        type: NotificationType.csComment,
        timestamp: now.subtract(const Duration(hours: 2, minutes: 30)),
        isRead: true,
      ),
      LiveNotificationItem(
        id: 'notif_5',
        title: 'Status Updated to In Progress',
        message: 'Ticket #ITD-2026-075 live development timer started.',
        ticketNumber: 'ITD-2026-075',
        type: NotificationType.statusChange,
        timestamp: now.subtract(const Duration(hours: 4)),
        isRead: true,
      ),
    ]);
  }

  void addNotification({
    required String title,
    required String message,
    required String ticketNumber,
    required NotificationType type,
  }) {
    final item = LiveNotificationItem(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      message: message,
      ticketNumber: ticketNumber,
      type: type,
      timestamp: DateTime.now(),
    );
    _notifications.insert(0, item);
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllAsRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void clearAll() {
    _notifications.clear();
    notifyListeners();
  }
}
