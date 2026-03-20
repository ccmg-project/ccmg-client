import 'package:flutter/material.dart';
import 'package:client_app/core/tokens/app_color.dart';

class AppSearchBar extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChange;
  final String? placeholder;

  const AppSearchBar({
    super.key,
    required this.value,
    required this.onChange,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      width: double.infinity,
      padding: const EdgeInsets.only(left: 40, right: 36),
      decoration: BoxDecoration(
        color: AppColor.backgroundPrimary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC8D9E6)),
        boxShadow: const [
          BoxShadow(
            blurRadius: 6,
            offset: Offset(0, 2),
            color: Color.fromRGBO(0, 0, 0, 0.04),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          /// input
          TextField(
            controller: TextEditingController(text: value)
              ..selection = TextSelection.collapsed(offset: value.length),
            onChanged: onChange,
            decoration: InputDecoration(
              hintText: placeholder ?? "Tìm kiếm",
              border: InputBorder.none,
              isCollapsed: true,
            ),
            style: const TextStyle(fontSize: 14, color: Color(0xFF202244)),
          ),

          /// search icon
          const Positioned(
            left: 12,
            child: Icon(Icons.search, size: 20, color: Color(0xFF7A9AB5)),
          ),

          /// clear button
          if (value.isNotEmpty)
            Positioned(
              right: 12,
              child: GestureDetector(
                onTap: () => onChange(""),
                child: const Icon(
                  Icons.close,
                  size: 20,
                  color: Color(0xFF7A9AB5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
