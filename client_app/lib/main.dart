import 'package:client_app/config/remote_config.dart';
import 'package:client_app/config/themes/app_theme.dart';
import 'package:client_app/pagetest.dart';
import 'package:client_app/presentation/pages/intro/login_form.dart';
import 'package:client_app/presentation/pages/main_screen/main_screen.dart';
import 'package:client_app/logic/providers/remote_config_provider.dart';
import 'package:client_app/presentation/pages/intro/fill_profile_page.dart';
// import 'package:client_app/presentation/pages/intro/signin_page.dart'; // Đã comment bớt trùng lặp
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// --- IMPORT GLOBAL BOT WRAPPER VÀO ĐÂY ---
import 'package:client_app/widget/global_bot_wrapper.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  // Khởi tạo Remote Config 1 lần duy nhất
  final remoteService = RemoteConfigService();
  await remoteService.init();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        // Inject instance đã init vào Riverpod
        remoteConfigProvider.overrideWithValue(remoteService),
      ],
      child: const ClientApp(),
    ),
  );
}

class ClientApp extends StatelessWidget {
  const ClientApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      useInheritedMediaQuery: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Client App',
          theme: AppTheme.appTheme,
          debugShowCheckedModeBanner: false,
          
          // >>> TÍCH HỢP CHATBOT VÀO BUILDER CỦA APP <<<
          builder: (context, widget) {
            // Bao bọc toàn bộ widget (giao diện) của app bằng GlobalBotWrapper
            return GlobalBotWrapper(
              child: widget,
            );
          },
          // >>> ================================== <<<

          home: child,
        );
      },
      child: const AuthChecker(),
    );
  }
}

class AuthChecker extends StatelessWidget {
  const AuthChecker({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Đã xảy ra lỗi kết nối.')),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const MainScreen();
        } else {
          return const LoginForm();
        }
      },
    );
  }
}