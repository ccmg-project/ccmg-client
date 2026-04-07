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

// --- IMPORT CHATBOT ---
import 'package:client_app/widget/chatbot_sheet.dart'; 

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

final GlobalKey homeContainerKey = GlobalKey();

// THÊM: with TickerProviderStateMixin để dùng Animation cho Bot
class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isDrawerOpen = false;

  final PageStorageBucket _bucket = PageStorageBucket();
  late final List<Widget> _pages;

  // ==========================================
  // BIẾN TRẠNG THÁI CHO BONG BÓNG BOT (CHUYỂN TỪ HOME SANG ĐÂY)
  // ==========================================
  Offset _botPosition = const Offset(0, 0); 
  bool _isBotInitialized = false; 
  bool _isBotActive = false; 
  bool _showBotIcon = true; 
  bool _showHideArea = false; 
  bool _isOverHideArea = false; 
  bool _isBotMinimized = false;

  final double _botIconSize = 70.0;
  final double _hideAreaSize = 70.0;
  final GlobalKey _hideAreaKey = GlobalKey(); 

  late AnimationController _snapController;
  late Animation<Offset> _snapAnimation;
  // ==========================================

  @override
  void initState() {
    super.initState();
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

    // KHỞI TẠO ANIMATION CHO BOT
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _snapController.addListener(() {
      setState(() {
        _botPosition = _snapAnimation.value;
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Đặt vị trí ban đầu của Bot (Nâng lên xíu để không đè thanh Bottom Nav)
    if (!_isBotInitialized) {
      _botPosition = Offset(
        MediaQuery.of(context).size.width - _botIconSize, 
        MediaQuery.of(context).size.height - _botIconSize - 120, 
      );
      _isBotInitialized = true;
    }
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  // ==========================================
  // HÀM XỬ LÝ LOGIC CỦA BOT (CHUYỂN TỪ HOME SANG ĐÂY)
  // ==========================================
  void _snapToEdge() {
    if (!mounted) return;
    final screenWidth = MediaQuery.of(context).size.width;
    double targetX = (_botPosition.dx + _botIconSize / 2 < screenWidth / 2) ? 0 : screenWidth - _botIconSize; 

    _snapAnimation = Tween<Offset>(
      begin: _botPosition,
      end: Offset(targetX, _botPosition.dy), 
    ).animate(CurvedAnimation(parent: _snapController, curve: Curves.easeOutBack));
    
    _snapController.forward(from: 0.0);
  }

  bool _checkIfOverHideArea() {
    final RenderBox? hideAreaBox = _hideAreaKey.currentContext?.findRenderObject() as RenderBox?;
    if (hideAreaBox != null) {
      final hideAreaPosition = hideAreaBox.localToGlobal(Offset.zero);
      final botCenterX = _botPosition.dx + _botIconSize / 2;
      final botCenterY = _botPosition.dy + _botIconSize / 2;
      final hideAreaCenterX = hideAreaPosition.dx + _hideAreaSize / 2;
      final hideAreaCenterY = hideAreaPosition.dy + _hideAreaSize / 2;
      final double distance = (Offset(botCenterX, botCenterY) - Offset(hideAreaCenterX, hideAreaCenterY)).distance;
      return distance <= _hideAreaSize / 2 + 20;
    }
    return false;
  }
  // ==========================================

  final List<_TabInfo> _tabs = const [
    _TabInfo(title: 'Trang chủ', svgPath: AppVector.iconHome),
    _TabInfo(title: 'Bài học', svgPath: AppVector.iconCourses),
    _TabInfo(title: 'Trắc nghiệm', svgPath: AppVector.iconExam),
    _TabInfo(title: 'Tự luận', svgPath: AppVector.iconEssay),
    _TabInfo(title: 'Tài khoản', svgPath: AppVector.iconProfile),
  ];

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
          // --- BỌC TOÀN BỘ APP TRONG STACK ĐỂ BOT LUÔN NỔI LÊN TRÊN ---
          child: Stack(
            children: [
              // LỚP DƯỚI: TOÀN BỘ GIAO DIỆN APP CỦA BẠN (CÓ THANH MENU)
              Scaffold(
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
                        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
                        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w400, fontSize: 11),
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
                              colorFilter: const ColorFilter.mode(AppColor.iconUnselected, BlendMode.srcIn),
                            ),
                            activeIcon: SvgPicture.asset(
                              t.svgPath,
                              width: 24,
                              height: 24,
                              colorFilter: const ColorFilter.mode(AppColor.iconSelected, BlendMode.srcIn),
                            ),
                            label: t.title,
                          );
                        }),
                        onTap: (i) {
                          if (i == _currentIndex) {
                            if (i == 0 && homeContainerKey.currentState != null) {
                              (homeContainerKey.currentState as dynamic)?.closeDrawerIfOpen();
                            }
                            return;
                          }
                          _dismissKeyboard();

                          if (homeContainerKey.currentState != null) {
                            (homeContainerKey.currentState as dynamic)?.closeDrawerIfOpen();
                          }
                          setState(() => _currentIndex = i);
                        },
                      ),
              ),

              // LỚP TRÊN CÙNG: CON BOT LƠ LỬNG
              // 1. Vùng X thả để ẩn
              if (_showHideArea)
                Positioned(
                  bottom: 70.0, // Nâng cao hơn xíu để né thanh bottom bar
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          key: _hideAreaKey,
                          width: _hideAreaSize,
                          height: _hideAreaSize,
                          decoration: BoxDecoration(
                            color: _isOverHideArea 
                                ? Colors.redAccent.withOpacity(0.9)
                                : const Color(0xFF4B4C5D).withOpacity(0.9), 
                            shape: BoxShape.circle,
                            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))]
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 36),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: _isOverHideArea ? Colors.redAccent.withOpacity(0.9) : const Color(0xFF4B4C5D).withOpacity(0.9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text("Thả để ẩn", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
                        )
                      ],
                    ),
                  ),
                ),

              // 2. Bong bóng Bot bình thường
              if (_showBotIcon && !_isBotMinimized)
                Positioned(
                  left: _botPosition.dx,
                  top: _botPosition.dy,
                  child: GestureDetector(
                    onPanStart: (details) {
                      _snapController.stop(); 
                      setState(() {
                        _showHideArea = true; 
                        _isBotActive = false; 
                        _isOverHideArea = false; 
                      });
                    },
                    onPanUpdate: (details) {
                      setState(() {
                        double newX = _botPosition.dx + details.delta.dx;
                        double newY = _botPosition.dy + details.delta.dy;
                        double screenWidth = MediaQuery.of(context).size.width;
                        double screenHeight = MediaQuery.of(context).size.height;
                        
                        newY = newY.clamp(40.0, screenHeight - _botIconSize - 80.0);
                        
                        _botPosition = Offset(newX, newY);
                        _isOverHideArea = _checkIfOverHideArea();
                      });
                    },
                    onPanEnd: (details) {
                      setState(() => _showHideArea = false); 

                      if (_checkIfOverHideArea()) { 
                        setState(() => _isBotMinimized = true); 
                      } else {
                        _snapToEdge();
                      }
                    },
                    onTap: () {
                      setState(() => _isBotActive = true); 
                      ChatBotSheet.show(context, onDismiss: () {
                        if(mounted) setState(() => _isBotActive = false);
                      });
                    },
                    child: ColorFiltered(
                      colorFilter: ColorFilter.matrix(_isBotActive ? _normalMatrix : _grayscaleMatrix),
                      child: Image.asset('assets/logo/BOT_Final.png', width: _botIconSize, height: _botIconSize, fit: BoxFit.cover),
                    ),
                  ),
                ),

              // 3. Bot thu nhỏ (Tab dính mép)
              if (_showBotIcon && _isBotMinimized)
                Positioned(
                  right: 0, 
                  top: _botPosition.dy, 
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _isBotMinimized = false;
                        _botPosition = Offset(MediaQuery.of(context).size.width - _botIconSize, _botPosition.dy);
                      });
                    },
                    child: Container(
                      width: 44, 
                      height: 52, 
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.horizontal(left: Radius.circular(26)),
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(-2, 2))],
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4.0),
                          child: ColorFiltered(
                            colorFilter: const ColorFilter.matrix(_grayscaleMatrix), 
                            child: Image.asset('assets/logo/BOT_Final.png', width: 28, height: 28),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // MA TRẬN MÀU
  static const List<double> _grayscaleMatrix = [
    0.2126, 0.7152, 0.0722, 0, 0, 
    0.2126, 0.7152, 0.0722, 0, 0, 
    0.2126, 0.7152, 0.0722, 0, 0, 
    0,      0,      0,      1, 0, 
  ];
  static const List<double> _normalMatrix = [
    1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 
  ];
}

class _TabInfo {
  final String title;
  final String svgPath;
  const _TabInfo({required this.title, required this.svgPath});
}