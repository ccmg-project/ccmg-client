import 'package:client_app/config/assets/app_vectors.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/presentation/pages/main_screen/exam/exam_page.dart';
import 'package:client_app/presentation/pages/main_screen/home/home_container.dart';
import 'package:client_app/presentation/pages/main_screen/my_courses/my_courses_page.dart';
import 'package:client_app/presentation/pages/main_screen/profile/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'essay/essay_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

final GlobalKey homeContainerKey = GlobalKey();

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  bool _isDrawerOpen = false;

  final PageStorageBucket _bucket = PageStorageBucket();

  late final List<Widget> _pages;

  final List<_TabInfo> _tabs = const [
    _TabInfo('Trang chủ', AppVector.iconHome),
    _TabInfo('Bài học', AppVector.iconCourses),
    _TabInfo('Kiểm tra', AppVector.iconExam),
    _TabInfo('Tự luận', AppVector.iconEssay),
    _TabInfo('Tài khoản', AppVector.iconProfile),
  ];

  @override
  void initState() {
    super.initState();

    _pages = [
      HomeContainer(
        key: homeContainerKey,
        onDrawerStatusChanged: (isOpen) {
          if (mounted) {
            setState(() => _isDrawerOpen = isOpen);
          }
        },
      ),
      const MyCoursesPage(key: PageStorageKey('courses')),
      const ExamPage(key: PageStorageKey('exam')),
      const EssayPage(key: PageStorageKey('essay')),
      const ProfilePage(key: PageStorageKey('profile')),
    ];
  }

  // ================= UTIL =================
  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _closeDrawerIfNeeded() {
    final state = homeContainerKey.currentState;
    if (state != null) {
      try {
        (state as dynamic).closeDrawerIfOpen();
      } catch (_) {}
    }
  }

  void _onTabTap(int index) {
    if (index == _currentIndex) {
      if (index == 0) _closeDrawerIfNeeded();
      return;
    }

    _dismissKeyboard();
    _closeDrawerIfNeeded();

    setState(() => _currentIndex = index);
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: GestureDetector(
        onTap: _dismissKeyboard,
        child: PopScope(
          canPop: _currentIndex == 0,
          onPopInvoked: (didPop) {
            if (!didPop && _currentIndex != 0) {
              setState(() => _currentIndex = 0);
            }
          },
          child: Scaffold(
            backgroundColor: Colors.white,

            body: PageStorage(
              bucket: _bucket,
              child: IndexedStack(
                index: _currentIndex,
                children: _pages,
              ),
            ),

            bottomNavigationBar: _isDrawerOpen
                ? null
                : BottomNavigationBar(
                    currentIndex: _currentIndex,
                    onTap: _onTabTap,
                    type: BottomNavigationBarType.fixed,
                    elevation: 8,
                    backgroundColor: Colors.white,
                    selectedItemColor:
                        AppColor.iconSelected ?? Colors.blue,
                    unselectedItemColor:
                        AppColor.iconUnselected ?? Colors.grey,
                    selectedFontSize: 11,
                    unselectedFontSize: 11,
                    items: _tabs.map((tab) {
                      return BottomNavigationBarItem(
                        icon: _buildIcon(tab.icon, false),
                        activeIcon: _buildIcon(tab.icon, true),
                        label: tab.title,
                      );
                    }).toList(),
                  ),
          ),
        ),
      ),
    );
  }

  // ================= ICON =================
  Widget _buildIcon(String path, bool active) {
    return SvgPicture.asset(
      path,
      width: 24,
      height: 24,
      colorFilter: ColorFilter.mode(
        active
            ? (AppColor.iconSelected ?? Colors.blue)
            : (AppColor.iconUnselected ?? Colors.grey),
        BlendMode.srcIn,
      ),
    );
  }
}

// ================= MODEL =================
class _TabInfo {
  final String title;
  final String icon;

  const _TabInfo(this.title, this.icon);
}