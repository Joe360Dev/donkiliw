import 'package:donkiliw/pages/main_page.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screenshot_harness.dart';

void main() {
  setUpAll(setUpScreenshots);

  for (final device in [phone, tablet, tabletPortrait]) {
    testWidgets('home on ${device.name}', (tester) async {
      await shoot(tester, const MainPage(), device, 'home');
    });
  }
}
