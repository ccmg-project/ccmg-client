import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:client_app/widget/chatbot_sheet.dart'; 
// >>> ĐÃ THÊM: Import main.dart để dùng navigatorKey <<<
import 'package:client_app/main.dart';

class GlobalBotWrapper extends StatefulWidget {
  final Widget? child; 
  const GlobalBotWrapper({super.key, this.child});

  @override
  State<GlobalBotWrapper> createState() => _GlobalBotWrapperState();
}

class _GlobalBotWrapperState extends State<GlobalBotWrapper> with TickerProviderStateMixin {
  Offset _botPosition = const Offset(0, 0);
  bool _isBotInitialized = false;
  bool _isBotActive = false;
  bool _showBotIcon = true;
  bool _showHideArea = false;
  bool _isOverHideArea = false;
  bool _isBotMinimized = false;
  bool _isIdle = true;
  Timer? _idleTimer;

  final double _botIconSize = 70.0;
  final double _hideAreaSize = 70.0;
  final GlobalKey _hideAreaKey = GlobalKey();

  late AnimationController _snapController;
  late Animation<Offset> _snapAnimation;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _snapController.addListener(() {
      setState(() {
        _botPosition = _snapAnimation.value;
      });
    });
    _startIdleTimer();
  }

  void _startIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _isIdle = true;
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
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
    _idleTimer?.cancel();
    _snapController.dispose();
    super.dispose();
  }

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

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr, 
      child: Stack(
        children: [
          if (widget.child != null) widget.child! else const SizedBox.shrink(),

          Positioned(
            key: const ValueKey('hide_area_pos'),
            bottom: 70.0,
            left: 0,
            right: 0,
            child: Visibility(
              visible: _showHideArea,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      key: _hideAreaKey,
                      width: _hideAreaSize,
                      height: _hideAreaSize,
                      decoration: BoxDecoration(
                        color: _isOverHideArea ? Colors.redAccent.withOpacity(0.9) : const Color(0xFF4B4C5D).withOpacity(0.9),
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
                      child: const Text("Thả để ẩn", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500, decoration: TextDecoration.none)),
                    )
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            key: const ValueKey('bot_icon_pos'),
            left: _botPosition.dx,
            top: _botPosition.dy,
            child: Visibility(
              visible: _showBotIcon && !_isBotMinimized && !_isBotActive,
              child: GestureDetector(
                onPanDown: (_) {
                  _idleTimer?.cancel();
                  if (_isIdle) {
                    setState(() => _isIdle = false);
                  }
                },
                onPanStart: (details) {
                  _snapController.stop();
                  setState(() {
                    _showHideArea = true;
                    _isBotActive = false;
                    _isOverHideArea = false;
                    _isIdle = false;
                  });
                },
                onPanUpdate: (details) {
                  setState(() {
                    double newX = _botPosition.dx + details.delta.dx;
                    double newY = _botPosition.dy + details.delta.dy;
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
                  _startIdleTimer();
                },
                onPanCancel: () {
                  setState(() => _showHideArea = false);
                  _snapToEdge();
                  _startIdleTimer();
                },
                onTap: () {
                  if (_isBotActive) {
                    final navContext = navigatorKey.currentContext;
                    if (navContext != null && Navigator.canPop(navContext)) {
                      Navigator.pop(navContext);
                    }
                    return;
                  }

                  setState(() => _isBotActive = true);
                  
                  final navContext = navigatorKey.currentContext;
                  if (navContext != null) {
                    ChatBotSheet.show(navContext, onDismiss: () {
                      if(mounted) {
                        setState(() => _isBotActive = false);
                        _startIdleTimer();
                      }
                    });
                  } else {
                    setState(() => _isBotActive = false);
                    _startIdleTimer();
                  }
                },
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: _isIdle ? 0.4 : 1.0,
                  child: Image.asset('assets/logo/BOT_Final.png', width: _botIconSize, height: _botIconSize, fit: BoxFit.cover),
                ),
              ),
            ),
          ),

          Positioned(
            key: const ValueKey('bot_icon_minimized_pos'),
            right: 0,
            top: _botPosition.dy,
            child: Visibility(
              visible: _showBotIcon && _isBotMinimized,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _isBotMinimized = false;
                    _botPosition = Offset(MediaQuery.of(context).size.width - _botIconSize, _botPosition.dy);
                    _isBotActive = true;
                    _isIdle = false;
                  });

                  final navContext = navigatorKey.currentContext;
                  if (navContext != null) {
                    ChatBotSheet.show(navContext, onDismiss: () {
                      if(mounted) {
                        setState(() => _isBotActive = false);
                        _startIdleTimer();
                      }
                    });
                  } else {
                    setState(() => _isBotActive = false);
                    _startIdleTimer();
                  }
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
          ),
        ],
      ),
    );
  }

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
