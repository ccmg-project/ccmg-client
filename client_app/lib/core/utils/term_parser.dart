import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../logic/models/dictionary.model.dart';

class TermHighlighter {
  static List<InlineSpan> parse({
    // 1. Đổi tên thành parse và trả về List
    required String fullText,
    required List<DictionaryTerm> terms,
    required Function(DictionaryTerm) onTermTap,
    TextStyle? normalStyle, // Thêm để nhận style từ ngoài truyền vào
    TextStyle? termStyle, // Thêm để nhận style cho thuật ngữ
  }) {
    if (terms.isEmpty) return [TextSpan(text: fullText, style: normalStyle)];

    // Sắp xếp thuật ngữ dài trước để tránh lỗi bắt thiếu cụm từ
    final sortedTerms = List<DictionaryTerm>.from(terms)
      ..sort((a, b) => b.term.length.compareTo(a.term.length));

    final pattern = RegExp(
      '(${sortedTerms.map((e) => RegExp.escape(e.term)).join('|')})',
      caseSensitive: false,
    );

    final List<InlineSpan> spans = [];

    fullText.splitMapJoin(
      pattern,
      onMatch: (Match match) {
        final foundTermText = match[0]!;
        final termObj = sortedTerms.firstWhere(
          (element) =>
              element.term.toLowerCase() == foundTermText.toLowerCase(),
        );

        spans.add(
          TextSpan(
            text: foundTermText,
            style: termStyle, // Dùng style truyền vào
            recognizer: TapGestureRecognizer()
              ..onTap = () => onTermTap(termObj),
          ),
        );
        return '';
      },
      onNonMatch: (String text) {
        spans.add(TextSpan(text: text, style: normalStyle));
        return '';
      },
    );

    return spans; // Trả về List các mảnh text
  }
}
