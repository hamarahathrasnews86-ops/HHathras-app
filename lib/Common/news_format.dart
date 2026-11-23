import 'package:intl/intl.dart';

/// Formats a WordPress publication timestamp using the reader's local time.
/// Prefer date_gmt because WordPress often returns `date` without an offset.
String formatWordPressDate(dynamic date, {dynamic dateGmt}) {
  final utcValue = dateGmt is String ? dateGmt.trim() : '';
  final localValue = date is String ? date.trim() : '';
  DateTime? parsed;

  if (utcValue.isNotEmpty) {
    final hasTimezone = RegExp(
      r'(Z|[+-]\d{2}:?\d{2})$',
      caseSensitive: false,
    ).hasMatch(utcValue);
    parsed = DateTime.tryParse(hasTimezone ? utcValue : '${utcValue}Z');
  }
  parsed ??= DateTime.tryParse(localValue);
  if (parsed == null) return 'Date unavailable';

  return DateFormat('dd MMM yyyy, hh:mm a').format(parsed.toLocal());
}

String stripWordPressHtml(dynamic value) {
  if (value is! String) return '';
  final withoutMarkup = value
      .replaceAll(
        RegExp(r'<script[\s\S]*?</script>', caseSensitive: false),
        ' ',
      )
      .replaceAll(RegExp(r'<style[\s\S]*?</style>', caseSensitive: false), ' ')
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ');
  return decodeWordPressEntities(withoutMarkup).trim();
}

/// Decodes numeric and commonly used named entities returned by WordPress.
String decodeWordPressEntities(String value) {
  var decoded = value.replaceAllMapped(
    RegExp(r'&#(x[0-9a-f]+|\d+);?', caseSensitive: false),
    (match) {
      final raw = match.group(1)!;
      final codePoint = raw.toLowerCase().startsWith('x')
          ? int.tryParse(raw.substring(1), radix: 16)
          : int.tryParse(raw);
      if (codePoint == null || codePoint < 0 || codePoint > 0x10ffff) {
        return match.group(0)!;
      }
      return String.fromCharCode(codePoint);
    },
  );

  const namedEntities = <String, String>{
    '&amp;': '&',
    '&nbsp;': ' ',
    '&quot;': '"',
    '&apos;': "'",
    '&#39;': "'",
    '&lt;': '<',
    '&gt;': '>',
    '&hellip;': '…',
  };
  namedEntities.forEach((entity, replacement) {
    decoded = decoded.replaceAll(
      RegExp(RegExp.escape(entity), caseSensitive: false),
      replacement,
    );
  });
  return decoded;
}

/// Extracts article images from the rendered WordPress body, including lazy
/// image attributes used by some themes and image plugins.
List<String> extractWordPressImageUrls(dynamic value) {
  if (value is! String || value.isEmpty) return const [];
  final urls = <String>[];
  final imageTag = RegExp(r'<img\b[^>]*>', caseSensitive: false);
  for (final tag in imageTag.allMatches(value)) {
    final tagText = tag.group(0)!;
    String? source;
    for (final attribute in ['data-lazy-src', 'data-src', 'src']) {
      final doubleQuoted = RegExp(
        '$attribute\\s*=\\s*"([^"]*)"',
        caseSensitive: false,
      ).firstMatch(tagText);
      final singleQuoted = RegExp(
        "$attribute\\s*=\\s*'([^']*)'",
        caseSensitive: false,
      ).firstMatch(tagText);
      source = (doubleQuoted?.group(1) ?? singleQuoted?.group(1))?.trim();
      if (source != null && source.isNotEmpty) break;
    }
    if (source == null || source.isEmpty || source.startsWith('data:'))
      continue;
    final decoded = decodeWordPressEntities(source);
    if ((decoded.startsWith('https://') || decoded.startsWith('http://')) &&
        !urls.contains(decoded)) {
      urls.add(decoded);
    }
  }
  return urls;
}
