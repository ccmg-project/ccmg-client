import 'package:flutter/material.dart';

class CustomButton extends StatefulWidget {
  final String label;
  final Widget? icon;
  final VoidCallback? onTap;
  final bool isLoading;

  const CustomButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.isLoading = false,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.isLoading ? null : widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0, // Hiệu ứng scale khi nhấn
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFFC8D9E6), // backgroundColor từ ref
            borderRadius: BorderRadius.circular(999),
          ),
          child: Center(
            child: widget.isLoading
                ? const Text("...", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.label,
                  style: const TextStyle(
                    color: Color(0xFF202244),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (widget.icon != null) ...[
                  const SizedBox(width: 8),
                  SizedBox(width: 20, height: 20, child: widget.icon),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
