// Topic.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Topic {
  final String id;          
  final String name;
  final String description; // Mô tả về những gì sẽ học được trong topic này
  final String? imageUrl; // URL hình ảnh cho topic (nếu có)
  final Map<String, dynamic> doc; 

  final DateTime? createdAt; 
  final String? courseId;    

  Topic({
    required this.id,
    required this.name,
    required this.description,
    this.imageUrl,
    required this.doc,
    this.createdAt,
    this.courseId,
  });

  factory Topic.newTopic(String name, String description) {
    return Topic(
      id: '',
      name: name,
      description: description,
      doc: const {}, 
      createdAt: DateTime.now(),
    );
  }
  factory Topic.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    String? courseId,
  }) {
    final data = doc.data() ?? {};

    final ts = data['createdAt'];
    DateTime? created;
    if (ts is Timestamp) {
      created = ts.toDate();
    } else if (ts is DateTime) {
      created = ts;
    } else {
      created = null;
    }
    
    final Map<String, dynamic> rawDoc = data['doc'] is Map
        ? Map<String, dynamic>.from(data['doc'])
        : {};

    // Parse description với debug logging
    final descriptionValue = data['description'];
    final description = (descriptionValue ?? '').toString();

    return Topic(
      id: doc.id,
      name: (data['topicName'] ?? '').toString(),
      description: description,
      imageUrl: data['imageUrl']?.toString(),
      doc: rawDoc, 
      createdAt: created,
      courseId: courseId,
    );
  }

  Map<String, dynamic> toJson({bool includeCreatedAt = true}) {  
    return {
      'topicName': name,
      'description': description,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'doc': doc, 
      if (includeCreatedAt && createdAt != null)
        'createdAt': Timestamp.fromDate(createdAt!),
    };
  }

  Topic copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    Map<String, dynamic>? doc, 
    DateTime? createdAt,
    String? courseId,
  }) {
    return Topic(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      doc: doc ?? this.doc,
      createdAt: createdAt ?? this.createdAt,
      courseId: courseId ?? this.courseId,
    );
  }
}