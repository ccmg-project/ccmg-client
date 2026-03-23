import 'package:client_app/logic/models/announcement.model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AnnouncementController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Announcement>> getActiveAnnouncements() {
    return _firestore
        .collection('announcements')
        .where('isActive', isEqualTo: true)
        .orderBy('priority', descending: true)
        .snapshots()
        .map((snapshot) {
          print('🔥 FOUND ${snapshot.docs.length} DOCUMENTS');
          return snapshot.docs.map((doc) {
            try {
              final data = doc.data();
              print('📄 Processing doc: ${doc.id} - $data');
              return Announcement.fromMap(data, doc.id);
            } catch (e) {
              print('❌ ERROR PARSING DOC ${doc.id}: $e');
              // Return a dummy announcement to indicate error in UI
              return Announcement(
                id: doc.id,
                content: "Lỗi data: $e",
                isActive: true,
                priority: 0,
                type: 'warning',
                createdAt: DateTime.now(),
              );
            }
          }).toList();
        });
  }

  Future<void> createTestAnnouncement() {
    return _firestore.collection('announcements').add({
      'content':
          '🔥 Tin nhắn test từ App (Bấm lúc ${DateTime.now().hour}:${DateTime.now().minute})',
      'isActive': true,
      'priority': 100,
      'type': 'important',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
