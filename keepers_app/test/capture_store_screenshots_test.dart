import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepers_app/core/theme/keeper_theme.dart';
import 'package:keepers_app/features/armory/armory_screen.dart';
import 'package:keepers_app/features/fellowship/fellowship_screen.dart';
import 'package:keepers_app/features/journey/journey_screen.dart';
import 'package:keepers_app/features/today/today_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadRealFonts() async {
  final nunitoBytes =
      await File('assets/fonts/Nunito-Regular.ttf').readAsBytes();
  final nunitoLoader = FontLoader('Nunito')
    ..addFont(Future.value(ByteData.sublistView(nunitoBytes)));
  await nunitoLoader.load();

  // Also load MaterialIcons font from Flutter SDK so icons render crisply (not boxes).
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? r'C:\flutter';
  final iconFont = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (iconFont.existsSync()) {
    final iconBytes = await iconFont.readAsBytes();
    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(iconBytes)));
    await iconLoader.load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Capture real 1080x1920 Play Store phone screenshots', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(_loadRealFonts);
    await tester.binding.setSurfaceSize(const Size(360, 640));
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.binding.setSurfaceSize(null);
    });

    final outDir = Directory('store_assets');
    if (!outDir.existsSync()) outDir.createSync(recursive: true);

    final screens = <({String file, String title, int tabIndex, Widget child})>[
      (file: '01_today_streak.png', title: 'Today', tabIndex: 0, child: const TodayScreen()),
      (file: '02_armory_gear.png', title: 'Armory', tabIndex: 1, child: const ArmoryScreen()),
      (file: '03_journey_trials.png', title: '15 Trials', tabIndex: 2, child: const JourneyScreen()),
      (file: '04_fellowship.png', title: 'Fellowship', tabIndex: 3, child: const FellowshipScreen()),
    ];

    for (final item in screens) {
      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          child: RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: KeeperTheme.dark(),
              home: Scaffold(
                appBar: AppBar(title: Text(item.title)),
                body: item.child,
                bottomNavigationBar: NavigationBar(
                  selectedIndex: item.tabIndex,
                  destinations: const [
                    NavigationDestination(icon: Icon(Icons.local_fire_department_rounded), label: 'Today'),
                    NavigationDestination(icon: Icon(Icons.shield_rounded), label: 'Armory'),
                    NavigationDestination(icon: Icon(Icons.map_rounded), label: 'Trials'),
                    NavigationDestination(icon: Icon(Icons.groups_rounded), label: 'Fellowship'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 3.0);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('store_assets/${item.file}');
        await file.writeAsBytes(byteData!.buffer.asUint8List());
        image.dispose();
      });
    }
  });
}
