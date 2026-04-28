import 'package:flutter/material.dart'; // Dùng material thay vì cupertino để có DefaultTextStyle
import '../core/tokens/app_color.dart';
import '../logic/dictionary/domain/entities/dictionary_entity.dart';
import '../core/utils/term_parser.dart';

class SmartText extends StatelessWidget {
  final String text;
  final List<DictionaryEntity> dictionary;
  final Function(DictionaryEntity) onTermTap;
  final TextStyle? style;
  final TextAlign textAlign; // Nên thêm cái này để căn chỉnh đoạn văn

  const SmartText({
    super.key,
    required this.text,
    required this.dictionary,
    required this.onTermTap,
    this.style,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    // Always parse the text regardless of dictionary size
    return RichText(
      text: TextSpan(
        children: TermHighlighter.parse(
          fullText: text, // Có tên tham số
          terms: dictionary,
          onTermTap: onTermTap,
          normalStyle: style ?? DefaultTextStyle.of(context).style,
          termStyle: TextStyle(
            color: AppColor.buttonprimaryCol,
            fontWeight: FontWeight.bold,
            fontSize: style?.fontSize,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}
