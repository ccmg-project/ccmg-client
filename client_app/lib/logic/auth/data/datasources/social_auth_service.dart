import 'package:google_sign_in/google_sign_in.dart' as gsi;
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:client_app/env/env.dart';

class SocialAuthCredential {
  final String token;
  final String? name;

  SocialAuthCredential({required this.token, this.name});
}

class SocialAuthService {
  // Thay vì dùng Firebase (google-services.json), ta truyền thẳng Client ID vào đây
  final gsi.GoogleSignIn _googleSignIn = gsi.GoogleSignIn(
    // clientId: 'YOUR_IOS_CLIENT_ID', // Mở comment và thêm iOS Client ID nếu build cho iOS
    // serverClientId chính là Web Client ID, dùng để BE xác thực token
    serverClientId: Env.googleClientId,
    scopes: [
      'email',
      'https://www.googleapis.com/auth/userinfo.profile',
    ],
  );

  Future<SocialAuthCredential?> signInWithGoogle() async {
    try {
      final gsi.GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final gsi.GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      if (googleAuth.idToken == null) {
        developer.log('Google Auth succeeded but idToken is null (Hint: Check if serverClientId in .env is correct WEB Client ID, or check SHA-1 in Google Console)', name: 'SocialAuth', error: 'idToken is null');
        throw Exception('Đăng nhập Google thành công nhưng không lấy được Token. Vui lòng kiểm tra lại Web Client ID hoặc mã SHA-1 trên Google Cloud.');
      }
      
      developer.log('Google Sign In completed successfully!', name: 'SocialAuth');
      return SocialAuthCredential(token: googleAuth.idToken!);
    } catch (e, stack) {
      developer.log('Exception caught during Google Sign In', name: 'SocialAuth', error: e, stackTrace: stack);
      throw Exception('Lỗi Google Sign In: $e');
    }
  }

  Future<SocialAuthCredential?> signInWithFacebook() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['public_profile', 'email'],
      );

      if (result.status == LoginStatus.success && result.accessToken != null) {
        return SocialAuthCredential(token: result.accessToken!.tokenString);
      } else {
        developer.log('Facebook Sign In Failed', name: 'SocialAuth', error: result.message);
        throw Exception('Facebook Sign In Failed: ${result.message}');
      }
    } catch (e, stack) {
      developer.log('Exception caught during Facebook Sign In', name: 'SocialAuth', error: e, stackTrace: stack);
      throw Exception('Lỗi Facebook Sign In: $e');
    }
  }

  Future<SocialAuthCredential?> signInWithApple() async {
    try {
      final AuthorizationCredentialAppleID appleCredential =
          await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final String? token = appleCredential.identityToken;
      if (token == null) {
        print('Apple Sign In Failed: identityToken is null');
        return null;
      }

      // Assemble name if present (only available on first registration from Apple)
      String? fullName;
      final given = appleCredential.givenName;
      final family = appleCredential.familyName;
      if (given != null || family != null) {
        fullName = '${given ?? ''} ${family ?? ''}'.trim();
        if (fullName.isEmpty) fullName = null;
      }

      return SocialAuthCredential(token: token, name: fullName);
    } catch (e) {
      print('Error Apple Sign In: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await FacebookAuth.instance.logOut();
  }
}
