import 'package:cloud_firestore/cloud_firestore.dart';

class Announcement {
  final String id;
  final String content;
  final bool isActive;
  final int priority;
  final String type; // 'info', 'warning', 'important'
  final DateTime createdAt;
  final DateTime? expiryDate;

  Announcement({
    required this.id,
    required this.content,
    required this.isActive,
    required this.priority,
    required this.type,
    required this.createdAt,
    this.expiryDate,
  });

  factory Announcement.fromMap(Map<String, dynamic> data, String id) {
    // Trong announcement.model.dart
    int parsedPriority = 0;
    if (data['priority'] is num) {
      // num bao gồm cả int và double
      parsedPriority = (data['priority'] as num).toInt();
    } else if (data['priority'] is String) {
      parsedPriority = int.tryParse(data['priority']) ?? 0;
    }

    return Announcement(
      id: id,
      content: data['content'] ?? '',
      isActive: data['isActive'] ?? false,
      priority: parsedPriority,
      type: data['type'] ?? 'info',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      expiryDate: (data['expiryDate'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'content': content,
      'isActive': isActive,
      'priority': priority,
      'type': type,
      'createdAt': Timestamp.fromDate(createdAt),
      'expiryDate': expiryDate != null ? Timestamp.fromDate(expiryDate!) : null,
    };
  }
}
