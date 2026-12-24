import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/extensions/date_time_extensions.dart';
import '../../../personal_profile/presentation/providers/user_profile_providers.dart';
import '../providers/settings_providers.dart';
import '../widgets/settings_section_card.dart';

/// Essential application settings, storage status, privacy, and about info.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final storageUsageAsync = ref.watch(storageUsageBytesProvider);
    final storageDirsAsync = ref.watch(storageDirectoriesProvider);
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.sm,
            AppSpacing.screenPadding,
            AppSpacing.xxl,
          ),
          children: [
            SettingsSectionCard(
              title: 'Appearance',
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.palette_outlined,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Theme preference',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  'Choose how VeloLeaf looks on your phone',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text('Light'),
                              icon: Icon(Icons.light_mode_outlined, size: 18),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text('System'),
                              icon: Icon(Icons.brightness_auto_outlined, size: 18),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                              icon: Icon(Icons.dark_mode_outlined, size: 18),
                            ),
                          ],
                          selected: {themeMode},
                          onSelectionChanged: (selection) {
                            ref
                                .read(themeModeProvider.notifier)
                                .setThemeMode(selection.first);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SettingsSectionCard(
              title: 'Personal Info & Autofill',
              children: [
                ListTile(
                  leading: Icon(
                    Icons.badge_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: const Text('My Info'),
                  subtitle: Text(
                    profileAsync.when(
                      data: (profile) => profile.isEmpty
                          ? 'Save name, email, phone, address, or custom fields'
                          : '${profile.savedFieldCount} saved ${profile.savedFieldCount == 1 ? 'field' : 'fields'} · Stored on this device',
                      loading: () => 'Loading saved info...',
                      error: (_, _) => 'Manage saved autofill details',
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.myInfo),
                ),
                SwitchListTile(
                  secondary: Icon(
                    Icons.person_outline_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: const Text('Autofill suggestions'),
                  subtitle: const Text(
                    'Suggest saved details on matching form fields',
                  ),
                  value: profileAsync.value?.autofillEnabled ?? true,
                  onChanged: (enabled) => ref
                      .read(userProfileRepositoryProvider)
                      .setAutofillEnabled(enabled),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SettingsSectionCard(
              title: 'Storage & Privacy',
              children: [
                ListTile(
                  leading: Icon(
                    Icons.sd_storage_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: const Text('Local storage'),
                  subtitle: Text(
                    storageUsageAsync.when(
                      data: (bytes) =>
                          '${bytes.toReadableFileSize()} used on this device',
                      loading: () => 'Calculating storage usage...',
                      error: (_, _) => 'Storage directories ready',
                    ),
                  ),
                  trailing: storageDirsAsync.hasValue
                      ? Icon(
                          Icons.check_circle_outline_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 20,
                        )
                      : null,
                ),
                ListTile(
                  leading: Icon(
                    Icons.lock_outline_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: const Text('Privacy'),
                  subtitle: const Text(
                    'Your documents and signatures stay stored on your device.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SettingsSectionCard(
              title: 'Application',
              children: [
                ListTile(
                  leading: Icon(
                    Icons.info_outline_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: const Text('About VeloLeaf'),
                  subtitle: const Text(
                    'Simple, accessible PDF signing and editing for everyday use.',
                  ),
                ),
                const ListTile(
                  leading: Icon(Icons.tag_rounded),
                  title: Text('Version'),
                  trailing: Text('1.0.0 (Foundation)'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

