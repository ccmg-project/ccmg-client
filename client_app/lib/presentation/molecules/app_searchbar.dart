import 'package:flutter/material.dart';
import 'package:client_app/core/tokens/app_color.dart';

class AppSearchBar extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChange;
  final String? placeholder;
  final Color? fillColor;
  final BoxBorder? border;
  final double? borderRadius;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final EdgeInsetsGeometry? padding;

  const AppSearchBar({
    super.key,
    required this.value,
    required this.onChange,
    this.placeholder,
    this.fillColor,
    this.border,
    this.borderRadius,
    this.prefixIcon,
    this.suffixIcon,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        height: 44,
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: fillColor ?? AppColor.backgroundPrimary,
          borderRadius: BorderRadius.circular(borderRadius ?? 12),
          border: border ?? Border.all(color: const Color(0xFFC8D9E6)),
          boxShadow: border == null
              ? const [
                  BoxShadow(
                    blurRadius: 6,
                    offset: Offset(0, 2),
                    color: Color.fromRGBO(0, 0, 0, 0.04),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: TextField(
            onChanged: onChange,
            controller: value.isNotEmpty ? (TextEditingController(text: value)..selection = TextSelection.collapsed(offset: value.length)) : null,
            textAlignVertical: TextAlignVertical.center, // Căn giữa nội dung theo chiều dọc
            decoration: InputDecoration(
              hintText: placeholder ?? "Tìm kiếm",
              border: InputBorder.none,
              isDense: true, // Giúp căn giữa tốt hơn trong Container có chiều cao cố định
              prefixIcon: prefixIcon ?? const Icon(Icons.search, size: 20, color: Color(0xFF7A9AB5)),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 40, // Đảm bảo khoảng cách icon hợp lý
              ),
              suffixIcon: suffixIcon ?? (value.isNotEmpty
                  ? GestureDetector(
                      onTap: () => onChange(""),
                      child: const Icon(
                        Icons.close,
                        size: 20,
                        color: Color(0xFF7A9AB5),
                      ),
                    )
                  : null),
              suffixIconConstraints: const BoxConstraints(
                minWidth: 40,
              ),
            ),
            style: const TextStyle(fontSize: 14, color: Color(0xFF202244)),
          ),
        ),
      ),
    );
  }
}
