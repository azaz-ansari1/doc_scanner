import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/config/router/route_names.dart';
import '../../../core/config/theme/app_colors.dart';
import '../../settings/providers/settings_provider.dart';

/// Settings screen for app configuration.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // Appearance section
          _SectionHeader(title: 'Appearance'),
          _ThemeTile(
            currentMode: settings.themeMode,
            onModeChanged: (mode) {
              ref.read(settingsProvider.notifier).setThemeMode(mode);
            },
          ),

          const Divider(height: 1, indent: 56),

          // Scanner section
          _SectionHeader(title: 'Scanner'),
          SwitchListTile(
            title: const Text('Auto Crop'),
            subtitle: const Text('Automatically detect and crop edges'),
            value: settings.autoCrop,
            onChanged: (value) {
              ref.read(settingsProvider.notifier).setAutoCrop(value);
            },
          ),
          SwitchListTile(
            title: const Text('Show Grid'),
            subtitle: const Text('Display rule-of-thirds grid on camera'),
            value: settings.showGrid,
            onChanged: (value) {
              ref.read(settingsProvider.notifier).setShowGrid(value);
            },
          ),
          ListTile(
            title: const Text('Camera Flash'),
            subtitle: Text(settings.cameraFlash.toUpperCase()),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              _showFlashDialog(context, ref, settings.cameraFlash);
            },
          ),

          const Divider(height: 1, indent: 56),

          // Export section
          _SectionHeader(title: 'Export'),
          ListTile(
            title: const Text('Image Quality'),
            subtitle: Text(settings.imageQuality.toUpperCase()),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              _showQualityDialog(context, ref, settings.imageQuality);
            },
          ),
          ListTile(
            title: const Text('Compression'),
            subtitle: Text(settings.compressionLevel.toUpperCase()),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              _showCompressionDialog(
                  context, ref, settings.compressionLevel);
            },
          ),
          ListTile(
            title: const Text('Default Page Size'),
            subtitle: Text(settings.defaultPageSize),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              _showPageSizeDialog(
                  context, ref, settings.defaultPageSize);
            },
          ),

          const Divider(height: 1, indent: 56),

          // File Management section
          _SectionHeader(title: 'File Management'),
          ListTile(
            leading: const Icon(Icons.favorite_border_rounded),
            title: const Text('Favorites'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(RouteNames.favorites),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded),
            title: const Text('Trash'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(RouteNames.trash),
          ),
          ListTile(
            leading: const Icon(Icons.qr_code_scanner_rounded),
            title: const Text('QR / Barcode Scanner'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(RouteNames.qrScanner),
          ),

          const Divider(height: 1, indent: 56),

          // Performance section
          _SectionHeader(title: 'Performance'),
          ListTile(
            leading: const Icon(Icons.speed_rounded),
            title: const Text('Performance Dashboard'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(RouteNames.performance),
          ),

          const Divider(height: 1, indent: 56),

          // About section
          _SectionHeader(title: 'About'),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text('Version'),
            subtitle: const Text('1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_rounded),
            title: const Text('Privacy Policy'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Privacy Policy: All data stays on your device. No data is collected or shared.'),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.description_rounded),
            title: const Text('Terms of Service'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Terms of Service: This app is provided as-is for personal and commercial use.'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showFlashDialog(
      BuildContext context, WidgetRef ref, String current) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Camera Flash'),
        children: ['auto', 'on', 'off'].map((mode) {
          return SimpleDialogOption(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(settingsProvider.notifier).setCameraFlash(mode);
            },
            child: Row(
              children: [
                if (mode == current)
                  const Icon(Icons.check_rounded, size: 20)
                else
                  const SizedBox(width: 20),
                const SizedBox(width: AppSpacing.sm),
                Text(mode.toUpperCase()),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showQualityDialog(
      BuildContext context, WidgetRef ref, String current) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Image Quality'),
        children: ['low', 'medium', 'high', 'original'].map((quality) {
          return SimpleDialogOption(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(settingsProvider.notifier).setImageQuality(quality);
            },
            child: Row(
              children: [
                if (quality == current)
                  const Icon(Icons.check_rounded, size: 20)
                else
                  const SizedBox(width: 20),
                const SizedBox(width: AppSpacing.sm),
                Text(quality.toUpperCase()),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showCompressionDialog(
      BuildContext context, WidgetRef ref, String current) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Compression'),
        children: ['low', 'medium', 'high', 'max'].map((level) {
          return SimpleDialogOption(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(settingsProvider.notifier).setCompressionLevel(level);
            },
            child: Row(
              children: [
                if (level == current)
                  const Icon(Icons.check_rounded, size: 20)
                else
                  const SizedBox(width: 20),
                const SizedBox(width: AppSpacing.sm),
                Text(level.toUpperCase()),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showPageSizeDialog(
      BuildContext context, WidgetRef ref, String current) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Default Page Size'),
        children: ['A4', 'Letter', 'Legal'].map((size) {
          return SimpleDialogOption(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(settingsProvider.notifier).setDefaultPageSize(size);
            },
            child: Row(
              children: [
                if (size == current)
                  const Icon(Icons.check_rounded, size: 20)
                else
                  const SizedBox(width: 20),
                const SizedBox(width: AppSpacing.sm),
                Text(size),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Section header for settings groups.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

/// Theme mode selection tile.
class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.currentMode,
    required this.onModeChanged,
  });

  final ThemeMode currentMode;
  final Function(ThemeMode) onModeChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.dark_mode_rounded),
      title: const Text('Theme'),
      subtitle: Text(_modeToString(currentMode)),
      onTap: () {
        showDialog(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: const Text('Theme Mode'),
            children: ThemeMode.values.map((mode) {
              return SimpleDialogOption(
                onPressed: () {
                  Navigator.pop(ctx);
                  onModeChanged(mode);
                },
                child: Row(
                  children: [
                    if (mode == currentMode)
                      const Icon(Icons.check_rounded, size: 20)
                    else
                      const SizedBox(width: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Text(_modeToString(mode)),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  String _modeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System Default';
    }
  }
}
