import 'package:animations/animations.dart';
import 'package:client_app/presentation/pages/main_screen/home/flashcard.dart';
import 'package:client_app/presentation/pages/main_screen/home/home_page.dart';
import 'package:client_app/presentation/pages/main_screen/home/dictionary.dart';
import 'package:flutter/material.dart';
import 'package:client_app/widget/drawer/home_drawer.dart';

// --- IMPORT CHATBOT ---
import 'package:client_app/widget/chatbot_sheet.dart'; 

import '../menu_drawer/exam_history/all_exam_history.dart';

typedef ToggleDrawerCallback = void Function();

class HomeContainer extends StatefulWidget {
  final void Function(bool isOpen)? onDrawerStatusChanged;
  const HomeContainer({super.key, this.onDrawerStatusChanged});

  @override
  State<HomeContainer> createState() => _HomeContainerState();
}

class _HomeContainerState extends State<HomeContainer>
    with TickerProviderStateMixin { 
  int _selectedPage = 0;
  bool _drawerOpen = false;
  late AnimationController _drawerIconController;
  late Animation<Offset> _drawerSlideAnimation;
  late Animation<double> _barrierFadeAnimation;
  double _drawerWidth = 0;

  late List<Widget> _pages;

  Offset _botPosition = const Offset(0, 0); 
  bool _isBotInitialized = false; 
  bool _isBotActive = false; 
  bool _showBotIcon = true; 
  bool _showHideArea = false; 
  bool _isOverHideArea = false; 
  
  // --- TÍNH NĂNG MỚI: TRẠNG THÁI THU NHỎ (TAB SÁT MÉP) ---
  bool _isBotMinimized = false;

  final double _botIconSize = 70.0;
  final double _hideAreaSize = 70.0;
  final GlobalKey _hideAreaKey = GlobalKey(); 

  late AnimationController _snapController;
  late Animation<Offset> _snapAnimation;

  @override
  void initState() {
    super.initState();
    _drawerIconController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 300),
          reverseDuration: const Duration(milliseconds: 300),
        )..addStatusListener((status) {
          if (status == AnimationStatus.dismissed ||
              status == AnimationStatus.completed) {
            setState(() {});
          }
        });

    _drawerSlideAnimation =
        Tween<Offset>(
          begin: const Offset(0, -1),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _drawerIconController,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
        );

    _barrierFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _drawerIconController,
        curve: Curves.fastOutSlowIn,
      ),
    );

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
    _drawerWidth = MediaQuery.of(context).size.width;
    
    if (!_isBotInitialized) {
      _botPosition = Offset(
        MediaQuery.of(context).size.width - _botIconSize, 
        MediaQuery.of(context).size.height - _botIconSize - 180, 
      );
      _isBotInitialized = true;
    }
  }

  void _backToHomePage() {
    if (_selectedPage != 0) {
      setState(() => _selectedPage = 0);
    }
  }

  @override
  void dispose() {
    _drawerIconController.dispose();
    _snapController.dispose(); 
    super.dispose();
  }

  void closeDrawerIfOpen() {
    if (_drawerOpen) {
      setState(() {
        _drawerOpen = false;
      });
      widget.onDrawerStatusChanged?.call(false);
      _drawerIconController.reverse();
    }
  }

  void _toggleDrawer() {
    setState(() {
      _drawerOpen = !_drawerOpen;
      widget.onDrawerStatusChanged?.call(_drawerOpen);
      if (_drawerOpen) {
        _drawerIconController.forward();
      } else {
        _drawerIconController.reverse();
      }
    });
  }

  void _onDrawerItemSelected(DrawerItem item) async {
    setState(() => _drawerOpen = false);
    widget.onDrawerStatusChanged?.call(false);
    await _drawerIconController.reverse();

    switch (item) {
      case DrawerItem.home:
        setState(() => _selectedPage = 0);
        break;
      case DrawerItem.flashcard:
        setState(() => _selectedPage = 1);
        break;
      case DrawerItem.dictionary:
        setState(() => _selectedPage = 2);
        break;
      case DrawerItem.examhistory:
        setState(() => _selectedPage = 3);
        break;
      case DrawerItem.logout:
        break;
    }
  }

  void _snapToEdge() {
    if (!mounted) return;
    final screenWidth = MediaQuery.of(context).size.width;
    
    double targetX = (_botPosition.dx + _botIconSize / 2 < screenWidth / 2)
        ? 0 
        : screenWidth - _botIconSize; 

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

  @override
  Widget build(BuildContext context) {
    _pages = [
      HomePage(onOpenDrawer: _toggleDrawer),
      FlashcardPage(onBackToHome: _backToHomePage),
      DictionaryPage(onBackToHome: _backToHomePage),
      TotalHistoryPage(onBackToHome: _backToHomePage),
    ];

    return Stack(
      children: [
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: _drawerWidth,
          child: HomeDrawer(
            loading: false,
            onClose: _toggleDrawer,
            onItemSelected: _onDrawerItemSelected,
          ),
        ),

        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          transform: Matrix4.diagonal3Values(1.0, 1.0, 1.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_drawerOpen ? 25 : 0),
            boxShadow: _drawerOpen
                ? [const BoxShadow(color: Colors.black26, blurRadius: 20)]
                : [],
          ),
          child: Stack(
            children: [
              // GIAO DIỆN CHÍNH
              AbsorbPointer(
                absorbing: _drawerOpen,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_drawerOpen ? 25 : 0),
                  child: Scaffold(
                    body: PageTransitionSwitcher(
                      duration: const Duration(milliseconds: 1000),
                      reverse: false,
                      transitionBuilder: (child, animation, secondaryAnimation) {
                        final entryOffsetAnimation = Tween<Offset>(
                          begin: const Offset(0, -0.1),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                        );
                        final entryFadeAnimation = CurvedAnimation(parent: animation, curve: Curves.easeOut);
                        final exitFadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
                          CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeOut),
                        );

                        return FadeTransition(
                          opacity: exitFadeAnimation,
                          child: SlideTransition(
                            position: entryOffsetAnimation,
                            child: FadeTransition(opacity: entryFadeAnimation, child: child),
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey(_selectedPage),
                        child: _pages[_selectedPage],
                      ),
                    ),
                  ),
                ),
              ),

              // VÙNG THẢ ĐỂ ẨN
              if (_showHideArea)
                Positioned(
                  bottom: 50.0,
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
                            color: _isOverHideArea 
                                ? Colors.redAccent.withOpacity(0.9)
                                : const Color(0xFF4B4C5D).withOpacity(0.9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text("Thả để ẩn", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
                        )
                      ],
                    ),
                  ),
                ),

              // BONG BÓNG BOT (KHI CHƯA BỊ THU NHỎ)
              if (!_drawerOpen && _showBotIcon && !_isBotMinimized)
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
                        // THAY ĐỔI: Thay vì biến mất hoàn toàn, đổi sang trạng thái thu nhỏ
                        setState(() {
                           _isBotMinimized = true;
                        }); 
                      } else {
                        _snapToEdge();
                      }
                    },
                    onTap: () {
                      setState(() => _isBotActive = true); 
                      ChatBotSheet.show(context, onDismiss: () {
                        if(mounted) {
                          setState(() => _isBotActive = false);
                        }
                      });
                    },
                    child: ColorFiltered(
                      colorFilter: ColorFilter.matrix(
                        _isBotActive ? _normalMatrix : _grayscaleMatrix 
                      ),
                      child: Image.asset(
                        'assets/logo/BOT_Final.png', 
                        width: _botIconSize, 
                        height: _botIconSize,
                        fit: BoxFit.cover, 
                      ),
                    ),
                  ),
                ),
                
              // --- TÍNH NĂNG MỚI: TAB THU NHỎ SÁT MÉP PHẢI ---
              if (!_drawerOpen && _showBotIcon && _isBotMinimized)
                Positioned(
                  right: 0, // Gắn sát mép phải
                  top: _botPosition.dy, // Giữ nguyên chiều cao lúc thả
                  child: GestureDetector(
                    onTap: () {
                      // Bấm vào để khôi phục lại Bot to
                      setState(() {
                        _isBotMinimized = false;
                        // Gắn tọa độ về sát mép phải cho an toàn
                        _botPosition = Offset(MediaQuery.of(context).size.width - _botIconSize, _botPosition.dy);
                      });
                    },
                    child: Container(
                      width: 44, // Rộng vừa đủ
                      height: 52, // Cao vừa đủ
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        // Bo tròn 2 góc bên trái để dính vào tường bên phải
                        borderRadius: BorderRadius.horizontal(left: Radius.circular(26)),
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(-2, 2))
                        ],
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4.0),
                          child: ColorFiltered(
                            colorFilter: const ColorFilter.matrix(_grayscaleMatrix), // Hiển thị màu xám cho đỡ chói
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

        // BARRIER VÀ DRAWER
        if (_drawerOpen || _drawerIconController.isAnimating)
          Positioned.fill(
            child: FadeTransition(
              opacity: _barrierFadeAnimation,
              child: GestureDetector(
                onTap: _toggleDrawer,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  color: Colors.black54,
                ),
              ),
            ),
          ),

        if (_drawerOpen || _drawerIconController.isAnimating)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: _drawerWidth,
            child: SlideTransition(
              position: _drawerSlideAnimation,
              child: HomeDrawer(
                loading: false,
                onClose: _toggleDrawer,
                onItemSelected: _onDrawerItemSelected,
              ),
            ),
          ),
      ],
    );
  }

  static const List<double> _grayscaleMatrix = [
    0.2126, 0.7152, 0.0722, 0, 0, 
    0.2126, 0.7152, 0.0722, 0, 0, 
    0.2126, 0.7152, 0.0722, 0, 0, 
    0,      0,      0,      1, 0, 
  ];

  static const List<double> _normalMatrix = [
    1, 0, 0, 0, 0, 
    0, 1, 0, 0, 0, 
    0, 0, 1, 0, 0, 
    0, 0, 0, 1, 0, 
  ];
}