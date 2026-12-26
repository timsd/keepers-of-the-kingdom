import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepers_app/data/models/game_definition.dart';
import 'package:keepers_app/data/models/lie_truth_pair.dart';
import 'package:keepers_app/features/games/game_registry.dart';
import 'package:keepers_app/features/intro/intro_cinematic_screen.dart';
import 'package:keepers_app/features/intro/intro_timeline.dart';
import 'package:keepers_app/features/support/keep_lamp_lit_sheet.dart';

void main() {
  test('IntroTimeline scene start times match spec', () {
    expect(IntroTimeline.scenes.length, 8);
    expect(IntroTimeline.scenes[0].startSec, 0.0);
    expect(IntroTimeline.scenes[1].startSec, 3.0);
    expect(IntroTimeline.scenes[2].startSec, 9.5);
    expect(IntroTimeline.scenes[3].startSec, 19.2);
    expect(IntroTimeline.scenes[4].startSec, 26.6);
    expect(IntroTimeline.scenes[5].startSec, 34.1);
    expect(IntroTimeline.scenes[6].startSec, 42.8);
    expect(IntroTimeline.scenes[7].startSec, 44.8);
    expect(IntroTimeline.idleLoopStartSec, 45.0);
    expect(IntroTimeline.idleLoopEndSec, 46.0);
  });

  test('All 15 games are registered in kAllGames', () {
    expect(kAllGames.length, 15);
  });

  test('Default lie/truth trio answers works-righteousness with grace', () {
    expect(kDefaultLieTruthTrio.length, 3);
    expect(kDefaultLieTruthTrio.last.reference, 'Eph 2:8');
    expect(kDefaultLieTruthTrio.last.truth.toLowerCase(), contains('grace'));
  });

  testWidgets('IntroCinematicScreen Skip lands on PRESS START TO EQUIP', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: IntroCinematicScreen(),
        ),
      ),
    );
    await tester.pump();

    final skipFinder = find.text('Skip');
    expect(skipFinder, findsOneWidget);
    await tester.tap(skipFinder);
    await tester.pump();

    expect(find.text('PRESS START TO EQUIP'), findsOneWidget);
  });

  testWidgets('IntroCinematicScreen animation progresses automatically to PRESS START TO EQUIP', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: IntroCinematicScreen(),
        ),
      ),
    );
    await tester.pump();
    // Advance timeline past the 46s cinematic without tapping Skip.
    await tester.pump(const Duration(seconds: 25));
    await tester.pump(const Duration(seconds: 25));
    expect(find.text('PRESS START TO EQUIP'), findsOneWidget);
  });

  testWidgets('All 15 games build cleanly and Keep the Lamp Lit renders', (
    tester,
  ) async {
    for (final g in kAllGames) {
      final w = buildGameScreen(g.id);
      expect(w, isA<Widget>());
    }
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: KeepLampLitBanner()),
        ),
      ),
    );
    expect(find.text('Keep the Lamp Lit'), findsOneWidget);
  });
}
