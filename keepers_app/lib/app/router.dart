import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/armory/armory_screen.dart';
import '../features/fellowship/fellowship_screen.dart';
import '../features/games/game_registry.dart';
import '../features/intro/intro_cinematic_screen.dart';
import '../features/journey/journey_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/keepers_shell.dart';
import '../features/splash/keeper_splash_screen.dart';
import '../features/support/keep_lamp_lit_sheet.dart';
import '../features/today/today_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    errorBuilder: (context, state) {
      final refCode = state.uri.queryParameters['reference'] ??
          state.uri.queryParameters['trxref'];
      if (state.uri.path.contains('callback') || (refCode != null && refCode.isNotEmpty)) {
        return _PaymentReturnPage(reference: refCode);
      }
      return const KeeperSplashScreen();
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (_, _) => '/today',
      ),
      GoRoute(
        path: '/payment/callback',
        builder: (context, state) {
          final refCode = state.uri.queryParameters['reference'] ??
              state.uri.queryParameters['trxref'];
          return _PaymentReturnPage(reference: refCode);
        },
      ),
      GoRoute(
        path: '/splash',
        builder: (context, state) => const KeeperSplashScreen(),
      ),
      GoRoute(
        path: '/intro',
        builder: (context, state) => const IntroCinematicScreen(isReplay: false),
      ),
      GoRoute(
        path: '/intro-replay',
        builder: (context, state) => const IntroCinematicScreen(isReplay: true),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/game/:id',
        builder: (context, state) =>
            buildGameScreen(state.pathParameters['id'] ?? 'truth_test'),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            KeepersShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/today',
                builder: (context, state) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/armory',
                builder: (context, state) => const ArmoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/journey',
                builder: (context, state) => const JourneyScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/fellowship',
                builder: (context, state) => const FellowshipScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _PaymentReturnPage extends StatefulWidget {
  const _PaymentReturnPage({this.reference});
  final String? reference;

  @override
  State<_PaymentReturnPage> createState() => _PaymentReturnPageState();
}

class _PaymentReturnPageState extends State<_PaymentReturnPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      context.go('/today');
      if (widget.reference != null && widget.reference!.trim().isNotEmpty) {
        await showKeepLampLitSheet(
          context,
          initialReference: widget.reference!.trim(),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
