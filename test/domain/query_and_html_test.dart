import 'package:astralis_cosmos/domain/engine/html_cleaner.dart';
import 'package:astralis_cosmos/domain/engine/space_query_translator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SpaceQueryTranslator', () {
    test('translates Spanish Sol to Sun solar so it avoids Mars Rover sols', () {
      expect(SpaceQueryTranslator.toEnglishNasaQuery('Sol'), 'Sun solar');
      expect(SpaceQueryTranslator.toEnglishNasaQuery('sol'), 'Sun solar');
    });

    test('translates multi-word Spanish phrases and removes stop words', () {
      expect(
        SpaceQueryTranslator.toEnglishNasaQuery('Agujero negro en Marte'),
        'black hole Mars',
      );
      expect(
        SpaceQueryTranslator.toEnglishNasaQuery('Vía Láctea y nebulosas'),
        'Milky Way nebula',
      );
    });

    test('preserves English terms and catalog identifiers', () {
      expect(
        SpaceQueryTranslator.toEnglishNasaQuery('NGC 1300'),
        'ngc 1300',
      );
      expect(
        SpaceQueryTranslator.toEnglishNasaQuery('TRAPPIST-1'),
        'trappist-1',
      );
    });
  });

  group('HtmlCleaner', () {
    test('strips HTML tags, decodes entities, and removes APOD prefixes', () {
      const raw =
          '<b>Credit:</b> NASA &amp; ESA &lt;a href="https://nasa.gov"&gt;Hubble&lt;/a&gt;<br>'
          'Explanation: This is the Sahara Desert in Egypt&#8217;s western region.';
      final cleaned = HtmlCleaner.clean(raw);

      expect(cleaned, isNot(contains('<b>')));
      expect(cleaned, isNot(contains('Credit:')));
      expect(cleaned, isNot(contains('Explanation:')));
      expect(cleaned, contains('NASA & ESA'));
      expect(cleaned, contains('Egypt’s western region.'));
    });

    test('removes orphan leading b remnant from malformed APOD markup', () {
      const raw = 'b Image Credit & Copyright: Jane Doe - Milky Way';
      final cleaned = HtmlCleaner.clean(raw);

      expect(cleaned, 'Jane Doe - Milky Way');
    });
  });
}
