import 'package:animations/animations.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:client_app/presentation/pages/main_screen/home/flashcard.dart';
import 'package:client_app/presentation/pages/main_screen/home/home_page.dart';
import 'package:client_app/presentation/pages/main_screen/home/dictionary.dart';
import 'package:flutter/material.dart';
import 'package:client_app/widget/drawer/home_drawer.dart';

import '../menu_drawer/exam_history/all_exam_history.dart';

typedef ToggleDrawerCallback = void Function();

class HomeContainer extends StatefulWidget {
  final bool startTour;
  final void Function(bool isOpen)? onDrawerStatusChanged;
  const HomeContainer({super.key, this.startTour = false, this.onDrawerStatusChanged});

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

  late List<Widget> _pages;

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
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _drawerWidth = MediaQuery.of(context).size.width;
  }

  void _backToHomePage() {
    if (_selectedPage != 0) {
      setState(() => _selectedPage = 0);
    }
  }

  @override
  void dispose() {
    _drawerIconController.dispose();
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

  @override
  Widget build(BuildContext context) {
    _pages = [
      HomePage(onOpenDrawer: _toggleDrawer, startTour: widget.startTour),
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
}
