import 'package:google_sign_in/google_sign_in.dart' as gsi;
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:client_app/env/env.dart';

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

  Future<String?> signInWithGoogle() async {
    try {
      final gsi.GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final gsi.GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      return googleAuth.idToken;
    } catch (e) {
      print('Error Google Sign In: $e');
      return null;
    }
  }

  Future<String?> signInWithFacebook() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['public_profile', 'email'],
      );

      if (result.status == LoginStatus.success) {
        return result.accessToken?.tokenString;
      } else {
        print('Facebook Sign In Failed: ${result.message}');
        return null;
      }
    } catch (e) {
      print('Error Facebook Sign In: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await FacebookAuth.instance.logOut();
  }
}
