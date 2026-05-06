class AnnouncementEntity {
  final String id;
  final String title;
  final String targetUrl;
  final String type;
  final bool isActive;
  final int priority;

  AnnouncementEntity({
    required this.id,
    required this.title,
    this.targetUrl = '',
    required this.type,
    this.isActive = true,
    this.priority = 0,
  });
}
