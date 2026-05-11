import 'package:client_app/core/remote_config.dart';
import 'package:client_app/core/themes/app_theme.dart';
import 'package:client_app/core/token_service.dart';
import 'package:client_app/logic/providers/theme_provider.dart';
import 'package:client_app/presentation/pages/auth/social_signin_page.dart';
import 'package:client_app/presentation/pages/main_screen/main_screen.dart';
import 'package:client_app/logic/providers/remote_config_provider.dart';
import 'package:client_app/presentation/pages/intro/fill_profile_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/widget/global_bot_wrapper.dart'; 
import 'package:client_app/core/routes/app_routes.dart';
import 'package:showcaseview/showcaseview.dart'; 


// >>> THÊM DÒNG NÀY: Tạo chìa khóa điều hướng toàn cục <<<
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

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
        remoteConfigProvider.overrideWithValue(remoteService),
      ],
      child: const ClientApp(),
    ),
  );
}

class ClientApp extends ConsumerWidget {
  const ClientApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeAsync = ref.watch(themeProvider);
    final themeMode = themeAsync.value ?? ThemeMode.system;

    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      useInheritedMediaQuery: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Client App',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          debugShowCheckedModeBanner: false,
          
          // >>> GẮN CHÌA KHÓA VÀO ĐÂY <<<
          navigatorKey: navigatorKey,
          onGenerateRoute: AppRoutes.onGenerateRoute,

          builder: (context, widget) {
            return ShowCaseWidget(
              builder: (context) => GlobalBotWrapper(
                child: widget ?? const SizedBox.shrink(),
              ),
            );
          },
          home: child,
        );
      },
      child: const AuthChecker(),
    );
  }
}

class AuthChecker extends StatelessWidget {
  const AuthChecker({super.key});

  Future<bool> _checkToken() async {
    final token = await TokenService.getAccessToken();
    return token != null;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _checkToken(),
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

        final hasToken = snapshot.data ?? false;
        if (hasToken) {
          return const MainScreen();
        } else {
          return const SocialSigninPage();
        }
      },
    );
  }
}
