import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/router.dart';
import 'core/state/app_state.dart';
import 'core/theme/keeper_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: KeepersApp()));
}

class KeepersApp extends ConsumerStatefulWidget {
  const KeepersApp({super.key});

  @override
  ConsumerState<KeepersApp> createState() => _KeepersAppState();
}

class _KeepersAppState extends ConsumerState<KeepersApp> {
  late final _router = createRouter();

  @override
  Widget build(BuildContext context) {
    final dark = ref.watch(appStateProvider.select((s) => s.darkTheme));
    return MaterialApp.router(
      title: 'Keepers of the Kingdom',
      debugShowCheckedModeBanner: false,
      theme: KeeperTheme.light(),
      darkTheme: KeeperTheme.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      routerConfig: _router,
    );
  }
}
