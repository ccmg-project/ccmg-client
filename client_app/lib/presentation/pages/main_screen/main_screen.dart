import 'package:client_app/presentation/atoms/assets/app_vectors.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/presentation/pages/main_screen/exam/exam_page.dart';
import 'package:client_app/presentation/pages/main_screen/home/home_container.dart';
import 'package:client_app/presentation/pages/main_screen/my_courses/my_courses_page.dart';
import 'package:client_app/presentation/pages/main_screen/profile/profile_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_svg/svg.dart';
import 'essay/essay_page.dart';
import 'package:client_app/presentation/pages/main_screen/comingsoon/coming_soon_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

final GlobalKey homeContainerKey = GlobalKey();

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  bool _isDrawerOpen = false; // Trạng thái Drawer của HomeContainer

  // Lưu trạng thái cuộn/scroll từng tab
  final PageStorageBucket _bucket = PageStorageBucket();

  // Danh sách page (fragment)
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // Khởi tạo _pages bên trong initState để có thể truyền callback
    _pages = <Widget>[
      HomeContainer(
        key: homeContainerKey,
        onDrawerStatusChanged: (isOpen) {
          setState(() {
            _isDrawerOpen = isOpen;
          });
        },
      ),
      const MyCoursesPage(key: PageStorageKey('MyCoursesPage')),
      const ExamPage(key: PageStorageKey('ExamPage')),
      const EssayPage(key: PageStorageKey('EssayPage')),
      const ProfilePage(key: PageStorageKey('ProfilePage')),
    ];
  }

  // Thông tin tab (tiêu đề, icon)
  final List<_TabInfo> _tabs = const [
    _TabInfo(
      title: 'Trang chủ',
      svgPath: AppVector.iconHome,
      activeSvgPath: AppVector.iconHomeActive,
    ),
    _TabInfo(
      title: 'Chuyên đề',
      svgPath: AppVector.iconCourses,
      activeSvgPath: AppVector.iconCoursesActive,
    ),
    _TabInfo(
      title: 'Trắc nghiệm',
      svgPath: AppVector.iconExam,
      activeSvgPath: AppVector.iconExamActive,
    ),
    _TabInfo(
      title: 'Tự luận',
      svgPath: AppVector.iconEssay,
      activeSvgPath: AppVector.iconEssayActive,
    ),
    _TabInfo(
      title: 'Tài khoản',
      svgPath: AppVector.iconProfile,
      activeSvgPath: AppVector.iconProfileActive,
    ),
  ];

  // Đóng bàn phím khi đổi tab / chạm nền
  void _dismissKeyboard() {
    final currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark, // Android: icon đen
        statusBarBrightness: Brightness.light, // iOS: icon đen
      ),
      child: GestureDetector(
        onTap: _dismissKeyboard,
        child: PopScope(
          canPop: _currentIndex == 0,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (_currentIndex != 0) {
              setState(() => _currentIndex = 0);
            }
          },
          child: Scaffold(
            backgroundColor: Colors.white,
            body: PageStorage(
              bucket: _bucket,
              child: IndexedStack(index: _currentIndex, children: _pages),
            ),
            bottomNavigationBar: _isDrawerOpen
                ? null // Ẩn BottomNavigationBar khi Drawer mở
                : BottomNavigationBar(
                    backgroundColor: AppColor.inputBackgroundColor,
                    elevation: 8,
                    currentIndex: _currentIndex,
                    selectedItemColor: AppColor.iconSelected,
                    unselectedItemColor: AppColor.iconUnselected,
                    selectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 11,
                    ),
                    type: BottomNavigationBarType.fixed,
                    showSelectedLabels: true,
                    showUnselectedLabels: true,
                    selectedFontSize: 11,
                    unselectedFontSize: 11,
                    items: List.generate(_tabs.length, (i) {
                      final t = _tabs[i];
                      return BottomNavigationBarItem(
                        icon: SvgPicture.asset(
                          t.svgPath,
                          width: 24,
                          height: 24,
                          colorFilter: const ColorFilter.mode(
                            AppColor.iconUnselected,
                            BlendMode.srcIn,
                          ),
                        ),
                        activeIcon: SvgPicture.asset(
                          t.activeSvgPath,
                          width: 24,
                          height: 24,
                        ),
                        label: t.title,
                      );
                    }),
                    onTap: (i) {
                      if (i == 1) { // Bài học
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ComingSoonPage()),
                        );
                        return;
                      }

                      if (i == _currentIndex) {
                        if (i == 0 && homeContainerKey.currentState != null) {
                          // SỬ DỤNG 'as dynamic' ĐỂ TRUY CẬP HÀM PRIVATE
                          (homeContainerKey.currentState as dynamic)
                              ?.closeDrawerIfOpen();
                        }
                        return;
                      }
                      _dismissKeyboard();

                      if (homeContainerKey.currentState != null) {
                        // SỬ DỤNG 'as dynamic' ĐỂ TRUY CẬP HÀM PRIVATE
                        (homeContainerKey.currentState as dynamic)
                            ?.closeDrawerIfOpen();
                      }
                      setState(() => _currentIndex = i);
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _TabInfo {
  final String title;
  final String svgPath;
  final String activeSvgPath;
  const _TabInfo({
    required this.title,
    required this.svgPath,
    required this.activeSvgPath,
  });
}
