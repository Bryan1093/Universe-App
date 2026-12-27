/// Sanitizes HTML tags, entities, and NASA APOD markup artifacts from text.
class HtmlCleaner {
  HtmlCleaner._();

  static const Map<String, String> _namedEntities = {
    '&amp;': '&',
    '&lt;': '<',
    '&gt;': '>',
    '&quot;': '"',
    '&#39;': "'",
    '&apos;': "'",
    '&nbsp;': ' ',
    '&mdash;': '—',
    '&ndash;': '–',
    '&rsquo;': '’',
    '&lsquo;': '‘',
    '&rdquo;': '”',
    '&ldquo;': '“',
    '&hellip;': '…',
    '&deg;': '°',
  };

  /// Strips HTML tags, decodes entities, removes APOD label prefixes, and
  /// normalizes whitespace into readable prose.
  static String clean(String raw) {
    if (raw.trim().isEmpty) return '';

    var text = raw;

    // Decode entities first in case tags were entity-encoded (e.g. &lt;b&gt;).
    text = _decodeEntities(text);

    // Preserve paragraph breaks for block/line-break tags before stripping tags.
    text = text.replaceAll(
      RegExp(r'<\s*(br|\/p|\/div|\/li)\b[^>]*>', caseSensitive: false),
      '\n',
    );

    // Strip all remaining HTML tags.
    text = text.replaceAll(RegExp(r'<[^>]*>'), ' ');

    // Decode any entities that became exposed after tag removal.
    text = _decodeEntities(text);

    // Remove stray APOD WordPress scraping labels / malformed tag prefixes.
    text = text.replaceAll(
      RegExp(
        r'\b(Image\s+Credit\s*(&|and)?\s*Copyright|Image\s+Credit|Credit|Explanation)\s*:\s*',
        caseSensitive: false,
      ),
      '',
    );

    // Remove orphan single-letter tag remnants like leading "b " or "/b ".
    text = text.replaceFirst(RegExp(r'^\s*\/?\s*b\b[\s:]+', caseSensitive: false), '');

    // Collapse horizontal spaces while keeping clean paragraph breaks.
    final lines = text
        .split('\n')
        .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
        .where((line) => line.isNotEmpty)
        .toList();

    return lines.join('\n\n').trim();
  }

  static String _decodeEntities(String input) {
    var result = input;
    for (final entry in _namedEntities.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }

    // Numeric decimal entities: &#8217;
    result = result.replaceAllMapped(RegExp(r'&#(\d+);'), (match) {
      final code = int.tryParse(match.group(1) ?? '');
      if (code == null || code <= 0) return match.group(0) ?? '';
      return String.fromCharCode(code);
    });

    // Numeric hex entities: &#x2019;
    result = result.replaceAllMapped(
      RegExp(r'&#x([0-9a-fA-F]+);'),
      (match) {
        final code = int.tryParse(match.group(1) ?? '', radix: 16);
        if (code == null || code <= 0) return match.group(0) ?? '';
        return String.fromCharCode(code);
      },
    );

    return result;
  }
}
