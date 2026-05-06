import 'package:flutter/foundation.dart';

class PromotionItem {
  final String text;
  final VoidCallback? onTap;

  PromotionItem({
    required this.text,
    this.onTap,
  });
}
