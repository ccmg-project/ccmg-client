import '../../domain/entities/announcement.entity.dart';

class AnnouncementModel extends AnnouncementEntity {
  AnnouncementModel({
    required super.id,
    required super.title,
    super.targetUrl,
    required super.type,
    super.isActive,
    super.priority,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      targetUrl: json['targetUrl'] ?? '',
      type: json['type'] ?? 'general',
      isActive: json['isActive'] ?? true,
      priority: json['priority'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'targetUrl': targetUrl,
      'type': type,
      'isActive': isActive,
      'priority': priority,
    };
  }
}
