import 'package:client_app/config/remote_config.dart';
import 'package:client_app/config/themes/app_theme.dart';
import 'package:client_app/pagetest.dart';
import 'package:client_app/presentation/pages/intro/login_form.dart';
import 'package:client_app/presentation/pages/main_screen/main_screen.dart';
import 'package:client_app/logic/providers/remote_config_provider.dart';
import 'package:client_app/presentation/pages/intro/fill_profile_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/widget/global_bot_wrapper.dart';
import 'package:http/http.dart' as http;
import 'package:client_app/config/app_config.dart';
import 'package:client_app/core/services/token_service.dart';

// >>> THÊM DÒNG NÀY: Tạo chìa khóa điều hướng toàn cục <<<
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Test connection to backend - added for terminal logging
  try {
    print('=============================================');
    print('⏳ Đang thử kết nối đến Backend tại: ${ApiConfig.baseUrl} ...');
    final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/api-docs')).timeout(const Duration(seconds: 5));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      print('✅ KẾT NỐI BACKEND THÀNH CÔNG!');
      print('✅ Mã trạng thái: ${response.statusCode}');
      print('✅ Trả về: Đã gọi được đến Swagger UI API-DOCS của hệ thống');
    } else {
      print('⚠️ KẾT NỐI ĐƯỢC nhưng server trả về lỗi: ${response.statusCode}');
    }
  } catch (e) {
    print('❌ LỖI KẾT NỐI TỚI BACKEND: $e');
  }
  print('=============================================');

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
          
          // >>> GẮN CHÌA KHÓA VÀO ĐÂY <<<
          navigatorKey: navigatorKey,

          builder: (context, widget) {
            return GlobalBotWrapper(
              child: widget,
            );
          },
          home: child,
        );
      },
      child: const AuthChecker(),
    );
  }
}

class AuthChecker extends StatefulWidget {
  const AuthChecker({super.key});

  @override
  State<AuthChecker> createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  bool _isLoading = true;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final token = await TokenService.getAccessToken();
    if (!mounted) return;
    setState(() {
      _isAuthenticated = token != null && token.isNotEmpty;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_isAuthenticated) {
      return const MainScreen();
    } else {
      return const LoginForm();
    }
  }
}