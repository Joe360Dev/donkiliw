// Renders real app screens at phone and tablet sizes to PNGs, for design
// review. Not a golden test: run with
//   flutter test test/screenshots --dart-define=SCREENSHOT_DIR=/abs/out
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:donkiliw/l10n/app_localizations.dart';
import 'package:donkiliw/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class Device {
  const Device(this.name, this.size);
  final String name;
  final Size size;
}

const phone = Device('phone', Size(390, 844));
const tablet = Device('tablet', Size(1180, 820));
const tabletPortrait = Device('tablet_portrait', Size(820, 1180));

Future<void> setUpScreenshots() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  SharedPreferences.setMockInitialValues({});
  PackageInfo.setMockInitialValues(
    appName: 'Donkiliw',
    packageName: 'donkiliw',
    version: 'test',
    buildNumber: '${DateTime.now().microsecondsSinceEpoch}',
    buildSignature: '',
  );
  GoogleFonts.config.allowRuntimeFetching = false;

  // Load the bundled Noto Sans under every family name the app asks for.
  final bytes = await File('assets/fonts/NotoSans-VF.ttf').readAsBytes();
  const families = [
    'NotoSans', 'Roboto', 'NotoSans_regular', 'NotoSans_500',
    'NotoSans_600', 'NotoSans_700', 'NotoSans_bold', 'NotoSans_300',
  ];
  for (final family in families) {
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  }
  final icons = await File(
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ).readAsBytes();
  await (FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(icons.buffer))))
      .load();
}

Widget wrapApp(Widget home) {
  return Builder(builder: (context) {
    final appTheme = AppTheme(context: context, seedColor: AppTheme.primaryColor);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme.buildLightTheme(),
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [Locale('fr', 'FR'), Locale('en', 'US')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    );
  });
}

Future<void> shoot(WidgetTester tester, Widget home, Device device, String name) async {
  tester.view.physicalSize = device.size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  await tester.runAsync(() => _guardFonts(() async {
    await tester.pumpWidget(wrapApp(home));
    for (var i = 0; i < 30; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();
    }
    // Decode images (book covers) for real before painting.
    for (final element in find.byType(Image).evaluate().toList() +
        find.byType(DecoratedBox).evaluate().toList()) {
      final widget = element.widget;
      ImageProvider? provider;
      if (widget is Image) provider = widget.image;
      if (widget is DecoratedBox) {
        final d = widget.decoration;
        if (d is BoxDecoration) provider = d.image?.image;
      }
      if (provider != null) await precacheImage(provider, element);
    }
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await tester.pump();

    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first,
    );
    final ui.Image image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    const dir = String.fromEnvironment('SCREENSHOT_DIR', defaultValue: 'build/screenshots');
    await Directory(dir).create(recursive: true);
    await File('$dir/${name}_${device.name}.png').writeAsBytes(data!.buffer.asUint8List());
  }));
}

/// google_fonts can't fetch fonts in tests and reports that as an uncaught
/// error; the fonts were loaded above, so ignore just those errors.
Future<void> _guardFonts(Future<void> Function() body) {
  final done = Completer<void>();
  runZonedGuarded(() async {
    await body();
    if (!done.isCompleted) done.complete();
  }, (error, stack) {
    if (error.toString().contains('google_fonts') ||
        error.toString().contains('allowRuntimeFetching')) {
      return;
    }
    if (!done.isCompleted) done.completeError(error, stack);
  });
  return done.future;
}
