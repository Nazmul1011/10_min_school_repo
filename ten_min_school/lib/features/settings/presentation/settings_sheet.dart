import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/debug/fault_switch.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/theme_mode_setting.dart';

/// Language, theme and the debug switches. [onReload] comes from the screen
/// that opened the sheet, so settings doesn't depend on the notices feature.
Future<void> showSettingsSheet(
  BuildContext context, {
  required VoidCallback onReload,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _SettingsSheet(onReload: onReload),
);

class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet({required this.onReload});

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final faults = ref.watch(faultSwitchProvider);

    Widget faultTile(Fault fault, String label) => SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('settings.$label'.tr()),
      subtitle: Text('settings.${label}_hint'.tr()),
      value: faults.contains(fault),
      onChanged: (armed) =>
          ref.read(faultSwitchProvider.notifier).set(fault, armed: armed),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        tokens.xl,
        0,
        tokens.xl,
        tokens.xl + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle('settings.language'.tr()),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 'en', label: Text('settings.english'.tr())),
              ButtonSegment(value: 'bn', label: Text('settings.bangla'.tr())),
            ],
            selected: {context.locale.languageCode},
            onSelectionChanged: (code) => context.setLocale(Locale(code.first)),
          ),
          SizedBox(height: tokens.lg),
          _SectionTitle('settings.theme'.tr()),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              for (final mode in ThemeMode.values)
                ButtonSegment(
                  value: mode,
                  label: Text('settings.${mode.name}'.tr()),
                ),
            ],
            selected: {ref.watch(themeModeSettingProvider)},
            onSelectionChanged: (mode) =>
                ref.read(themeModeSettingProvider.notifier).set(mode.first),
          ),
          SizedBox(height: tokens.lg),
          _SectionTitle('settings.debug'.tr()),
          faultTile(Fault.load, 'fail_load'),
          faultTile(Fault.save, 'fail_save'),
          SizedBox(height: tokens.sm),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              onReload();
            },
            icon: const Icon(Icons.refresh_rounded),
            label: Text('settings.reload'.tr()),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: context.tokens.sm),
    child: Text(
      label,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    ),
  );
}
