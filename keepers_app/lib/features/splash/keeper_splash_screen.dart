import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/brand/keepers_logo_crest.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/keeper_colors.dart';

class KeeperSplashScreen extends ConsumerStatefulWidget {
  const KeeperSplashScreen({super.key});

  @override
  ConsumerState<KeeperSplashScreen> createState() => _KeeperSplashScreenState();
}

class _KeeperSplashScreenState extends ConsumerState<KeeperSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  bool _stamped = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    final notifier = ref.read(appStateProvider.notifier);
    await notifier.initialize();
    if (!mounted) return;

    final state = ref.read(appStateProvider);
    if (state.isFirstLaunch) {
      context.go('/intro');
      return;
    }

    if (MediaQuery.disableAnimationsOf(context) || state.reduceFlashing) {
      _c.value = 1;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    } else {
      _c.addListener(() {
        if (!_stamped && _c.value >= 0.80) {
          _stamped = true;
          HapticFeedback.lightImpact();
        }
      });
      await _c.forward();
      await Future<void>.delayed(const Duration(milliseconds: 280));
    }

    if (mounted) context.go('/today');
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = ref.watch(appStateProvider).reduceFlashing;
    return Scaffold(
      backgroundColor: KeeperColors.midnight,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _c,
            builder: (_, _) => CustomPaint(
              painter: EmberPainter(_c.value, count: reduce ? 10 : 28),
            ),
          ),
          Center(
            child: LayoutBuilder(
              builder: (_, box) {
                final size = math.min(box.maxWidth * 0.66, 290.0);
                return AnimatedBuilder(
                  animation: _c,
                  builder: (_, _) => RepaintBoundary(
                    child: KeepersLogoCrest(
                      progress: _c.value,
                      size: size,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
