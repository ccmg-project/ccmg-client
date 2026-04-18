import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:client_app/logic/models/user.model.dart';
import 'package:client_app/core/token_service.dart';
import 'package:client_app/logic/auth/data/datasources/auth_remote_data_source.dart';

class AppUser {
  final String userId;
  final String? userName;
  final String? email;

  AppUser({required this.userId, this.userName, this.email});

  factory AppUser.fromFirestore(Map<String, dynamic> data, String userId) {
    return AppUser(
      userId: userId,
      // Ưu tiên displayName, nếu không có thì dùng userName
      userName: (data['displayName'] ?? data['userName']) as String?,
      email: data['email'] as String?,
    );
  }
}

class UserController {
  static final UserController _instance = UserController._internal();
  factory UserController() => _instance;

  UserController._internal()
    : _auth = FirebaseAuth.instance,
      _db = FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  String? get currentUserId => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _currentUserDoc() {
    final uid = currentUserId;
    if (uid == null) {
      throw Exception('Người dùng chưa đăng nhập.');
    }
    return _db.collection('users').doc(uid);
  }

  Future<String?> getDisplayName() async {
    // 1. Ưu tiên lấy tên từ NestJS (đã lưu trong TokenService)
    String? nestName = await TokenService.getUserName();
    
    // 2. Nếu không có trong máy, thử lấy từ Backend (nếu đã đăng nhập NestJS)
    if (nestName == null || nestName.trim().isEmpty) {
      final hasToken = await TokenService.getAccessToken() != null;
      if (hasToken) {
        try {
          // Lấy AuthRepository thông qua cách ứng dụng của bạn đang khởi tạo
          // (Tôi sẽ dùng AuthRemoteDataSource trực tiếp để đảm bảo lấy được dữ liệu)
          final remote = AuthRemoteDataSource();
          final user = await remote.getMe();
          nestName = user.name;
          await TokenService.saveUserName(nestName);
          debugPrint('getDisplayName: Đã đồng bộ tên từ Backend NestJS = $nestName');
        } catch (e) {
          debugPrint('getDisplayName: Không thể đồng bộ tên từ Backend: $e');
        }
      }
    }

    if (nestName != null && nestName.trim().isNotEmpty) {
      debugPrint('getDisplayName: Lấy tên từ NestJS = $nestName');
      return nestName.trim();
    }

    final uid = currentUserId;

    if (uid == null) {
      debugPrint('getDisplayName: chưa có user đăng nhập.');
      return null;
    }

    try {
      final docRef = _currentUserDoc();
      final docSnap = await docRef.get();

      if (!docSnap.exists) {
        debugPrint(
          'getDisplayName: user $uid chưa có document trong Firestore (collection users).',
        );
        return null;
      }

      final data = docSnap.data();
      debugPrint('getDisplayName: data = $data');

      if (data == null) return null;

      final name = (data['displayName'] ?? data['userName']) as String?;
      if (name != null && name.trim().isNotEmpty) {
        debugPrint('getDisplayName: found name = $name');
        return name.trim();
      }

      debugPrint(
        'getDisplayName: không tìm thấy field displayName hoặc userName hợp lệ.',
      );
      return null;
    } catch (e, stack) {
      debugPrint('🔥 Lỗi khi getDisplayName: $e');
      debugPrint('STACK: $stack');
      return null;
    }
  }

  /// Cập nhật displayName trong Firestore (field "displayName")
  Future<void> updateDisplayName(String newName) async {
    final uid = currentUserId;
    if (uid == null) {
      throw Exception('Người dùng chưa đăng nhập.');
    }

    try {
      await _currentUserDoc().set({
        'displayName': newName,
        'userName': newName, // Cập nhật cả userName nếu cần đồng bộ
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      debugPrint('✅ updateDisplayName OK cho user $uid');
    } catch (e, stack) {
      debugPrint('🔥 Lỗi khi updateDisplayName: $e');
      debugPrint('STACK: $stack');
      rethrow;
    }
  }

  Future<UserModel?> getProfile() async {
    final uid = currentUserId;
    if (uid == null) return null;

    try {
      final snap = await _currentUserDoc().get();
      if (!snap.exists || snap.data() == null) return null;
      // Dùng UserModel.fromFirestore
      return UserModel.fromFirestore(snap.data()!);
    } catch (e, stack) {
      debugPrint('🔥 Lỗi khi getProfile: $e');
      debugPrint('STACK: $stack');
      return null;
    }
  }

  /// Cập nhật toàn bộ thông tin profile
  Future<void> updateUserProfile(UserModel userModel) async {
    final uid = currentUserId;
    if (uid == null) {
      throw Exception('Người dùng chưa đăng nhập.');
    }
    if (userModel.uid != uid) {
      throw Exception('User ID không khớp.');
    }

    try {
      // Chuyển đổi sang map và lưu
      await _currentUserDoc().set(
        userModel.toFirestore(),
        SetOptions(merge: true),
      );
      debugPrint('✅ updateUserProfile OK cho user $uid');
    } catch (e, stack) {
      debugPrint('🔥 Lỗi khi updateUserProfile: $e');
      debugPrint('STACK: $stack');
      rethrow;
    }
  }
}
