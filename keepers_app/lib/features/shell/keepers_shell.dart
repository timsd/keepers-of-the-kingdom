import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/in_app_update_service.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/keeper_colors.dart';

class KeepersShell extends ConsumerStatefulWidget {
  const KeepersShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<KeepersShell> createState() => _KeepersShellState();
}

class _KeepersShellState extends ConsumerState<KeepersShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      InAppUpdateService.checkForUpdate();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final navigationShell = widget.navigationShell;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Keepers of the Kingdom',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Chip(
              avatar: const Icon(
                Icons.local_fire_department_rounded,
                color: KeeperColors.ember,
                size: 18,
              ),
              label: Text(
                '${state.embers}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (idx) => navigationShell.goBranch(
          idx,
          initialLocation: idx == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.wb_twilight_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_rounded),
            label: 'Armory',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_rounded),
            label: 'Journey',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_rounded),
            label: 'Fellowship',
          ),
        ],
      ),
    );
  }
}
