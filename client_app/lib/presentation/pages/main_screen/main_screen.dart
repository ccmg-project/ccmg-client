import 'package:showcaseview/showcaseview.dart';
import 'package:client_app/presentation/atoms/assets/app_vectors.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/presentation/pages/main_screen/exam/exam_page.dart';
import 'package:client_app/presentation/pages/main_screen/home/home_container.dart';
import 'package:client_app/presentation/pages/main_screen/my_courses/my_courses_page.dart';
import 'package:client_app/presentation/pages/main_screen/profile/profile_page.dart';
import 'package:client_app/presentation/pages/main_screen/courses/course_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:remixicon/remixicon.dart';
import 'essay/essay_page.dart';
import 'package:client_app/presentation/pages/main_screen/comingsoon/coming_soon_page.dart';
import 'package:client_app/core/localization/app_translation.dart';

class MainScreen extends ConsumerStatefulWidget {
  final bool startTour;
  const MainScreen({super.key, this.startTour = false});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  final GlobalKey _homeContainerKey = GlobalKey();
  int _currentIndex = 0;
  bool _isDrawerOpen = false;

  final PageStorageBucket _bucket = PageStorageBucket();
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = <Widget>[
      HomeContainer(
        key: _homeContainerKey,
        startTour: widget.startTour,
        onDrawerStatusChanged: (isOpen) {
          setState(() {
            _isDrawerOpen = isOpen;
          });
        },
      ),
      // const MyCoursesPage(key: PageStorageKey('MyCoursesPage')),
      const CourseListPage(key: PageStorageKey('CourseListPage')),
      const ExamPage(key: PageStorageKey('ExamPage')),
      const EssayPage(key: PageStorageKey('EssayPage')),
      const ProfilePage(key: PageStorageKey('ProfilePage')),
    ];
  }

  void _dismissKeyboard() {
    final currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Generate tabs dynamically to support real-time translation
    final List<_TabInfo> tabs = [
      _TabInfo(
        title: 'Trang chủ',
        icon: RemixIcons.home_4_line,
        activeIcon: RemixIcons.home_4_fill,
      ),
      _TabInfo(
        title: 'Chuyên đề',
        icon: RemixIcons.book_open_line,
        activeIcon: RemixIcons.book_open_fill,
      ),
      _TabInfo(
        title: 'Trắc nghiệm',
        icon: RemixIcons.pencil_line,
        activeIcon: RemixIcons.pencil_fill,
      ),
      _TabInfo(
        title: 'Tự luận',
        icon: RemixIcons.file_list_2_line,
        activeIcon: RemixIcons.file_list_2_fill,
      ),
      _TabInfo(
        title: 'Tài khoản',
        icon: RemixIcons.user_3_line,
        activeIcon: RemixIcons.user_3_fill,
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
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
          child: ShowCaseWidget(
            builder: (context) => Builder(
              builder: (context) {
                return Scaffold(
                  backgroundColor: Colors.white,
                  body: PageStorage(
                    bucket: _bucket,
                    child: IndexedStack(index: _currentIndex, children: _pages),
                  ),
                  bottomNavigationBar: _isDrawerOpen
                      ? null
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
                          items: List.generate(tabs.length, (i) {
                            final t = tabs[i];
                            return BottomNavigationBarItem(
                              icon: Icon(
                                t.icon,
                                size: 24,
                                color: AppColor.iconUnselected,
                              ),
                              activeIcon: Icon(
                                t.activeIcon,
                                size: 24,
                                color: AppColor.iconSelected,
                              ),
                              label: t.title,
                            );
                          }),
                          onTap: (i) {
                            if (i == _currentIndex) {
                              if (i == 0 && _homeContainerKey.currentState != null) {
                                (_homeContainerKey.currentState as dynamic)
                                    ?.closeDrawerIfOpen();
                              }
                              return;
                            }
                            _dismissKeyboard();

                            if (_homeContainerKey.currentState != null) {
                              (_homeContainerKey.currentState as dynamic)
                                  ?.closeDrawerIfOpen();
                            }
                            setState(() => _currentIndex = i);
                          },
                        ),
                );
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
  final IconData icon;
  final IconData activeIcon;
  const _TabInfo({
    required this.title,
    required this.icon,
    required this.activeIcon,
  });
}
