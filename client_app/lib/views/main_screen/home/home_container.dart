import 'package:animations/animations.dart';
import 'package:client_app/views/main_screen/home/flashcard.dart';
import 'package:client_app/views/main_screen/home/home_page.dart';
import 'package:client_app/views/main_screen/home/dictionary.dart';
import 'package:flutter/material.dart';
import 'package:client_app/widget/drawer/home_drawer.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

typedef ToggleDrawerCallback = void Function();

class HomeContainer extends StatefulWidget {
  final void Function(bool isOpen)? onDrawerStatusChanged;
  const HomeContainer({super.key, this.onDrawerStatusChanged});

  @override
  State<HomeContainer> createState() => _HomeContainerState();
}

class _HomeContainerState extends State<HomeContainer>
    with SingleTickerProviderStateMixin {
  int _selectedPage = 0;
  bool _drawerOpen = false;
  late AnimationController _drawerIconController;
  late Animation<Offset> _drawerSlideAnimation;
  late Animation<double> _barrierFadeAnimation;
  double _drawerWidth = 0;

  // *** THAY ĐỔI: Bỏ const và khai báo List<Widget> trong initState/build thay vì khai báo hằng
  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _drawerIconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      reverseDuration: const Duration(milliseconds: 300),
    );

    _drawerSlideAnimation =
        Tween<Offset>(
          begin: const Offset(0, -1), // Bắt đầu từ bên trên màn hình
          end: Offset.zero, // Kết thúc tại vị trí gốc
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
  }

  void _backToHomePage() {
    if (_selectedPage != 0) {
      // Đổi trang nội bộ, PageTransitionSwitcher sẽ tự chạy animation
      setState(() => _selectedPage = 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _drawerWidth = MediaQuery.of(context).size.width; // Full screen width
  }

  @override
  void dispose() {
    _drawerIconController.dispose();
    super.dispose();
  }

  void closeDrawerIfOpen() {
    if (_drawerOpen) {
      // Đặt state và chạy animation đóng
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
    // Đóng Drawer trước
    setState(() => _drawerOpen = false);
    widget.onDrawerStatusChanged?.call(false);
    await _drawerIconController.reverse();

    // Sau khi Drawer đóng xong mới đổi trang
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
      case DrawerItem.logout:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // *** THAY ĐỔI: Khởi tạo _pages ở đây để truyền hàm _toggleDrawer
    _pages = [
      HomePage(onOpenDrawer: _toggleDrawer), // Index 0 (Trang chủ)
      FlashcardPage(onBackToHome: _backToHomePage),
      DictionaryPage(onBackToHome: _backToHomePage),
      // TuDienBDSPage(),
    ];

    return Stack(
      children: [
        // 1. Page chính (Bottom Layer) - Không transform, giữ nguyên vị trí
        Scaffold(
          body: PageTransitionSwitcher(
            duration: const Duration(milliseconds: 1000),
            reverse: false,
            transitionBuilder: (child, animation, secondaryAnimation) {
              return FadeThroughTransition(
                animation: animation,
                secondaryAnimation: secondaryAnimation,
                child: child,
              );
            },
            child: KeyedSubtree(
              key: ValueKey(_selectedPage),
              child: _pages[_selectedPage],
            ),
          ),
        ),

        // 2. Barrier (Lớp phủ tối) - Hiện khi Drawer mở
        if (_drawerOpen || _drawerIconController.isAnimating)
          Positioned.fill(
            child: FadeTransition(
              opacity: _barrierFadeAnimation,
              child: GestureDetector(
                onTap: _toggleDrawer,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  color: Colors.black54,
                ), // Màu tối bán trong suốt
              ),
            ),
          ),

        // 3. Drawer (Top Layer) - Slide từ trên xuống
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
        // 4. Floating Menu Button (Top-Left)
        Positioned(
          top: 0,
          left: 0,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 20.w,
                top: 20.h,
              ), // Căn chỉnh vị trí
              child: AnimatedBuilder(
                animation: _drawerIconController,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _drawerIconController.value * 1.5708, // 90 độ (pi/2)
                    child: IconButton(
                      onPressed: _toggleDrawer,
                      icon: Icon(
                        Icons.menu,
                        size: 28,
                        color:
                            Colors.black87, // Luôn màu tối vì cả 2 nền đêu sáng
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
