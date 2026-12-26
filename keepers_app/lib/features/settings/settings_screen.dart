import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/services/in_app_update_service.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/keeper_colors.dart';
import '../support/keep_lamp_lit_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final notifier = ref.read(appStateProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        top: false,
        child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.movie_filter_rounded,
                color: KeeperColors.lampGold,
              ),
              title: const Text(
                'Replay Entrance Cinematic',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: const Text(
                'Rotates Lie/Truth verses and highlights your forged armor.',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () async {
                await notifier.incrementReplayRotation();
                if (context.mounted) context.push('/intro-replay');
              },
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Sound & Voiceover'),
            subtitle: const Text('Score, 11 SFX cues, and Scripture voiceover'),
            value: state.soundEnabled,
            onChanged: notifier.setSoundEnabled,
          ),
          SwitchListTile(
            title: const Text('Kids Volume Limit (70% max)'),
            subtitle: const Text('Caps peak audio volume for young players'),
            value: state.kidsVolumeLimit,
            onChanged: notifier.setKidsVolumeLimit,
          ),
          SwitchListTile(
            title: const Text('Reduce Flashing and Shake'),
            subtitle: const Text(
              'Replaces flashes with soft fades and disables screen shake',
            ),
            value: state.reduceFlashing,
            onChanged: notifier.setReduceFlashing,
          ),
          SwitchListTile(
            title: const Text('Night Watch Dark Theme'),
            subtitle: const Text('Toggle between Night Watch and Dawn light'),
            value: state.darkTheme,
            onChanged: notifier.setDarkTheme,
          ),
          const Divider(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.local_fire_department_rounded,
                    color: KeeperColors.lampGold,
                  ),
                  title: const Text('Keep the Lamp Lit'),
                  subtitle: const Text('Support Keepers of the Kingdom'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showKeepLampLitSheet(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => launchUrl(
                    Uri.parse('https://app.alivenigeria.org/privacy'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Terms of Use'),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => launchUrl(
                    Uri.parse('https://app.alivenigeria.org/terms'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.system_update_rounded,
                    color: KeeperColors.lampGold,
                  ),
                  title: const Text('Check for App Updates'),
                  subtitle: const Text('Update via Google Play'),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () async {
                    await InAppUpdateService.checkForUpdate(force: true);
                    await InAppUpdateService.openPlayStore();
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('About Keepers of the Kingdom'),
                  subtitle: const Text(
                    "Standing Strong in Today's Battle for Truth",
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text(
                        "Keepers of the Kingdom\nStanding Strong in Today's Battle for Truth",
                      ),
                      content: const SingleChildScrollView(
                        child: Text(
                          "We are engaged in an epic battle for the hearts and minds of our youth. Every day, they're bombarded with lies about who they are, who their Creator is, and where their salvation comes from. Thankfully, God has given his children armor to wear in this battle between truth and lies, light and darkness, good and evil.\n\n"
                          "With this game, your kids will learn how they can be part of God's kingdom through salvation in his Son and will be equipped with the armor of God to become Keepers of the Kingdom and stand strong in today's battle for truth.",
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}
