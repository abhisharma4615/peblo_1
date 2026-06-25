import 'package:flutter/material.dart';

class WordHighlightText extends StatelessWidget {
  final String text;
  final int? highlightStart;
  final int? highlightEnd;
  final TextStyle style;
  final TextStyle highlightTextStyle;
  final Color highlightColor;

  const WordHighlightText({
    super.key,
    required this.text,
    required this.highlightStart,
    required this.highlightEnd,
    this.style = const TextStyle(
      fontSize: 18,
      height: 1.5,
      color: Colors.black87,
    ),
    this.highlightTextStyle = const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
      color: Colors.white,
    ),
    this.highlightColor = const Color(0xff6A1BB9),
  });

  @override
  Widget build(BuildContext context) {
    
    if (highlightStart == null ||
        highlightEnd == null ||
        highlightStart! < 0 ||
        highlightEnd! > text.length ||
        highlightStart! >= highlightEnd!) {
      return Text(
        text,
        style: style,
      );
    }

    final String before = text.substring(0, highlightStart);
    final String word = text.substring(highlightStart!, highlightEnd);
    final String after = text.substring(highlightEnd!);

    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: before),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: highlightColor,
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                    color: highlightColor.withAlpha(76),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                word,
                style: highlightTextStyle,
              ),
            ),
          ),
          TextSpan(text: after),
        ],
      ),
      style: style,
    );
  }
}
