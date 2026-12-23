import 'package:flutter/material.dart';

/// Renders backend HTML fragments as readable text when a full HTML renderer
/// is not needed for a short assignment description.
class CleanRichText extends StatelessWidget {
  const CleanRichText(
    this.value, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLines,
    this.overflow = TextOverflow.clip,
  });

  final String? value;
  final TextStyle? style;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow overflow;

  @override
  Widget build(BuildContext context) => Text(
    cleanBackendHtml(value),
    style: style,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow,
  );
}

String cleanBackendHtml(String? value) {
  if (value == null || value.trim().isEmpty) return '';
  var text = value
      .replaceAll(RegExp(r'<\s*br\s*/?\s*>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</\s*(p|div|li|h[1-6])\s*>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<\s*li\b[^>]*>', caseSensitive: false), '• ')
      .replaceAll(RegExp(r'<[^>]*>', multiLine: true), '');
  const entities = <String, String>{
    '&nbsp;': ' ',
    '&amp;': '&',
    '&lt;': '<',
    '&gt;': '>',
    '&quot;': '"',
    '&#39;': "'",
    '&apos;': "'",
  };
  entities.forEach((from, to) => text = text.replaceAll(from, to));
  text = text.replaceAllMapped(RegExp(r'&#(\d+);'), (match) {
    final code = int.tryParse(match.group(1)!);
    return code == null ? match.group(0)! : String.fromCharCode(code);
  });
  return text.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}
