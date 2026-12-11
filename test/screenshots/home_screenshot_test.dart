import 'package:donkiliw/pages/language_books_page.dart';
import 'package:donkiliw/pages/main_page.dart';
import 'package:donkiliw/utils/database_helper.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screenshot_harness.dart';

void main() {
  setUpAll(setUpScreenshots);

  for (final device in [phone, tablet, tabletPortrait]) {
    testWidgets('home on ${device.name}', (tester) async {
      await shoot(tester, const MainPage(), device, 'home');
    });
    testWidgets('language books on ${device.name}', (tester) async {
      final books = await tester.runAsync(DatabaseHelper().getHymnBooks);
      await shoot(
        tester,
        LanguageBooksPage(
          language: 'Bambara',
          hymnBooks: books!.where((b) => b.language == 'Bambara').toList(),
        ),
        device,
        'language_books',
      );
    });
  }
}
