import 'package:client_app/logic/models/user.model.dart';
import 'package:client_app/logic/services/social_auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController(FirebaseAuth.instance, FirebaseFirestore.instance);
});

class AuthController {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final _secureStorage = const FlutterSecureStorage();
  final _socialAuthService = SocialAuthService();

  AuthController(this._firebaseAuth, this._firestore);

  UserModel _mapFirebaseUserToModel(User? user) {
    if (user == null) {
      throw Exception('Firebase User is null after successful operation.');
    }
    return UserModel.fromFirebaseUser(user);
  }

  Future<UserModel> register({
    required String email,
    required String password,
    required String userName,
    required DateTime bod,
    required String phoneNumber,
    required String gender,
  }) async {
    try {
      // 1. Tạo account trên Firebase Auth
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        throw Exception('FAIL_TO_GET_USER_INFO');
      }

      final uid = firebaseUser.uid;
      debugPrint('Đăng ký thành công: Email $email, UID $uid');

      // 2. Lưu thông tin người dùng vào Firestore (collection: users)
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': email,
        'userName': userName,
        'phoneNumber': phoneNumber,
        'gender': gender,
        'bod': Timestamp.fromDate(bod), // lưu DateTime thành Timestamp
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('Đã lưu thông tin user vào Firestore cho UID: $uid');

      // 3. Trả về UserModel tùy chỉnh
      return _mapFirebaseUserToModel(firebaseUser);
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthError(e);
    } on FirebaseException catch (e) {
      debugPrint('🔥 FIRESTORE ERROR: ${e.code} - ${e.message}');
      throw Exception('FIRESTORE_ERROR: ${e.message}');
    } catch (e) {
      throw Exception('UNKNOWN_ERROR: ${e.toString()}');
    }
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      debugPrint(
        'Đăng nhập thành công: Email $email, UID ${userCredential.user?.uid}',
      );

      return _mapFirebaseUserToModel(userCredential.user);
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      throw Exception('UNKNOWN_ERROR: ${e.toString()}');
    }
  }

  /// Đăng nhập bằng Apple ID, call backend API /v1/auth/social-login.
  /// Lưu accessToken và refreshToken vào secure storage.
  Future<void> signInWithApple() async {
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );

    final identityToken = credential.identityToken;
    if (identityToken == null) {
      throw Exception('Apple identity token is null');
    }

    // Apple chỉ trả name ở lần đăng nhập đầu tiên
    final name = [
      credential.givenName,
      credential.familyName,
    ].where((s) => s != null && s.isNotEmpty).join(' ').trim();

    final result = await _socialAuthService.socialLogin(
      provider: 'apple',
      token: identityToken,
      name: name.isNotEmpty ? name : null,
    );

    await _secureStorage.write(key: 'accessToken', value: result.accessToken);
    await _secureStorage.write(key: 'refreshToken', value: result.refreshToken);

    debugPrint('Apple Sign In thành công: ${result.email}');
  }

  /// Phương thức Đăng xuất (Sign Out).
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  Exception _handleFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return Exception('WEAK_PASSWORD'); // Mật khẩu quá yếu
      case 'email-already-in-use':
        return Exception('EMAIL_IN_USE'); // Email đã được sử dụng
      case 'user-not-found':
        return Exception('USER_NOT_FOUND'); // Không tìm thấy người dùng
      case 'wrong-password':
        return Exception('WRONG_PASSWORD'); // Sai mật khẩu
      case 'invalid-email':
        return Exception('INVALID_EMAIL'); // Email không hợp lệ
      default:
        return Exception('AUTH_ERROR: ${e.message}');
    }
  }
}
