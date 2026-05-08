import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../logic/dictionary/domain/entities/dictionary_entity.dart';

class TermHighlighter {
  static List<InlineSpan> parse({
    required String fullText,
    required List<DictionaryEntity> terms,
    required Function(DictionaryEntity) onTermTap,
    TextStyle? normalStyle,
    TextStyle? termStyle,
  }) {
    final RegExp exp = RegExp(r"\{\{(.*?)\s*-\s*(.*?)\}\}");
    final List<InlineSpan> spans = [];
    int lastIndex = 0;

    for (final Match match in exp.allMatches(fullText)) {
      if (match.start > lastIndex) {
        spans.add(TextSpan(
          text: fullText.substring(lastIndex, match.start),
          style: normalStyle,
        ));
      }

      final String displayTitle = (match.group(1) ?? "").trim();
      final String dictId = (match.group(2) ?? "").trim();

      spans.add(
        TextSpan(
          text: displayTitle,
          style: termStyle,
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              final termObj = terms.where((e) => e.id == dictId).firstOrNull ?? 
                DictionaryEntity(
                  id: dictId,
                  term: displayTitle,
                  definition: 'Đang tải hoặc không tìm thấy thuật ngữ...',
                );
              onTermTap(termObj);
            },
        ),
      );

      lastIndex = match.end;
    }

    if (lastIndex < fullText.length) {
      spans.add(TextSpan(
        text: fullText.substring(lastIndex),
        style: normalStyle,
      ));
    }

    return spans;
  }
}
