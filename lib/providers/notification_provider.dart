import 'package:flutter/material.dart';
import '../utils/database_helper.dart';

class Notification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;

  Notification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.data,
    this.isRead = false,
    required this.createdAt,
  });

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      body: json['body'],
      type: json['type'],
      data: json['data'] != null ? Map<String, dynamic>.from(json['data']) : null,
      isRead: json['isRead'] == 1,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'data': data,
      'isRead': isRead ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class NotificationProvider with ChangeNotifier {
  List<Notification> _notifications = [];
  bool _isLoading = false;
  String? _error;
  int _unreadCount = 0;

  List<Notification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get unreadCount => _unreadCount;

  Future<void> loadNotifications(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final db = await DatabaseHelper.instance.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'notifications',
        where: 'userId = ?',
        whereArgs: [userId],
        orderBy: 'createdAt DESC',
      );
      
      _notifications = List.generate(maps.length, (i) => Notification.fromJson(maps[i]));
      _unreadCount = _notifications.where((n) => !n.isRead).length;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load notifications: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createNotification(Notification notification) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final db = await DatabaseHelper.instance.database;
      await db.insert('notifications', notification.toJson());
      _notifications.insert(0, notification);
      if (!notification.isRead) {
        _unreadCount++;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to create notification: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> markAsRead(String notificationId) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.update(
        'notifications',
        {'isRead': 1},
        where: 'id = ?',
        whereArgs: [notificationId],
      );

      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = Notification(
          id: _notifications[index].id,
          userId: _notifications[index].userId,
          title: _notifications[index].title,
          body: _notifications[index].body,
          type: _notifications[index].type,
          data: _notifications[index].data,
          isRead: true,
          createdAt: _notifications[index].createdAt,
        );
        _unreadCount = _notifications.where((n) => !n.isRead).length;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = 'Failed to mark notification as read: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<bool> markAllAsRead(String userId) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.update(
        'notifications',
        {'isRead': 1},
        where: 'userId = ?',
        whereArgs: [userId],
      );

      _notifications = _notifications.map((n) => Notification(
        id: n.id,
        userId: n.userId,
        title: n.title,
        body: n.body,
        type: n.type,
        data: n.data,
        isRead: true,
        createdAt: n.createdAt,
      )).toList();
      
      _unreadCount = 0;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to mark all notifications as read: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteNotification(String notificationId) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.delete(
        'notifications',
        where: 'id = ?',
        whereArgs: [notificationId],
      );

      final notification = _notifications.firstWhere((n) => n.id == notificationId);
      _notifications.removeWhere((n) => n.id == notificationId);
      
      if (!notification.isRead) {
        _unreadCount--;
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete notification: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAllNotifications(String userId) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.delete(
        'notifications',
        where: 'userId = ?',
        whereArgs: [userId],
      );

      _notifications.clear();
      _unreadCount = 0;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete all notifications: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  List<Notification> getUnreadNotifications() {
    return _notifications.where((n) => !n.isRead).toList();
  }

  List<Notification> getNotificationsByType(String type) {
    return _notifications.where((n) => n.type == type).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
