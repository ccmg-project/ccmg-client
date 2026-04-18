class EssayPrompt {
  final String id;
  final String content;
  final List<String> keywords;
  final String group;
  final String category;
  final bool isVerified;

  EssayPrompt({
    required this.id,
    required this.content,
    required this.keywords,
    required this.group,
    required this.category,
    this.isVerified = false,
  });

  factory EssayPrompt.fromJson(Map<String, dynamic> json) {
    // Ánh xạ từ category của Backend (CO_SO, CHUYEN_MON) sang group của UI
    String groupName = "Kiến thức cơ sở";
    if (json['category'] == "CO_SO") {
      groupName = "Kiến thức cơ sở";
    } else if (json['category'] == "CHUYEN_MON") {
      groupName = "Kiến thức chuyên môn";
    } else if (json['group'] != null) {
      groupName = json['group'];
    }

    return EssayPrompt(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      content: json['content'] ?? '',
      keywords: List<String>.from(json['keywords'] ?? []),
      group: groupName,
      category: json['category'] ?? 'Chung',
      isVerified: json['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'keywords': keywords,
      'group': group,
      'category': category,
      'isVerified': isVerified,
    };
  }
}

class EssaySubmission {
  final String essayId;
  final String content;
  final List<String> attachmentUrls;

  EssaySubmission({
    required this.essayId,
    required this.content,
    this.attachmentUrls = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'essayId': essayId,
      'content': content,
      'attachmentUrls': attachmentUrls,
    };
  }
}
