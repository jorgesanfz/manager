import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../providers/salon_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late TextEditingController _salonNameCtrl;
  bool _initialized = false;

  @override
  void dispose() {
    if (_initialized) {
      _salonNameCtrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.languageCode);
    final scheme = Theme.of(context).colorScheme;

    if (!_initialized) {
      _salonNameCtrl = TextEditingController(text: settings.salonName);
      _initialized = true;
    }

    Future<void> saveSalonName() async {
      final trimmed = _salonNameCtrl.text.trim();
      if (trimmed.isEmpty) return;
      await ref
          .read(settingsProvider.notifier)
          .update(settings.copyWith(salonName: trimmed));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${strings.salonName}: $trimmed')),
        );
      }
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
              children: [
                Text(
                  strings.navSettings,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                ),
                const SizedBox(height: 18),

                // Salon Profile Card
                _SectionTitle(strings.salonProfile),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _salonNameCtrl,
                                decoration: InputDecoration(
                                  labelText: strings.salonName,
                                  prefixIcon:
                                      const Icon(Icons.storefront_outlined),
                                ),
                                onSubmitted: (_) => saveSalonName(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            FilledButton(
                              onPressed: saveSalonName,
                              child: Text(strings.save),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          strings.workingHours,
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                initialValue: settings.openHour,
                                decoration:
                                    InputDecoration(labelText: strings.opensAt),
                                items: List.generate(
                                  10,
                                  (i) => i + 6,
                                ).map((h) {
                                  return DropdownMenuItem(
                                    value: h,
                                    child: Text(
                                        '${h.toString().padLeft(2, '0')}:00'),
                                  );
                                }).toList(),
                                onChanged: (h) {
                                  if (h == null) return;
                                  final close = settings.closeHour <= h
                                      ? (h + 2).clamp(12, 23)
                                      : settings.closeHour;
                                  ref.read(settingsProvider.notifier).update(
                                        settings.copyWith(
                                          openHour: h,
                                          closeHour: close,
                                        ),
                                      );
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                initialValue: settings.closeHour,
                                decoration: InputDecoration(
                                    labelText: strings.closesAt),
                                items: List.generate(
                                  10,
                                  (i) => i + 14,
                                ).where((h) => h > settings.openHour).map((h) {
                                  return DropdownMenuItem(
                                    value: h,
                                    child: Text(
                                        '${h.toString().padLeft(2, '0')}:00'),
                                  );
                                }).toList(),
                                onChanged: (h) {
                                  if (h == null) return;
                                  ref.read(settingsProvider.notifier).update(
                                        settings.copyWith(closeHour: h),
                                      );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Appearance & Language Card
                _SectionTitle(strings.appearance),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.language,
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: 'es',
                              label: Text('Español'),
                              icon: Icon(Icons.translate, size: 17),
                            ),
                            ButtonSegment(
                              value: 'en',
                              label: Text('English'),
                              icon: Icon(Icons.language, size: 17),
                            ),
                          ],
                          selected: {settings.languageCode},
                          onSelectionChanged: (set) {
                            ref.read(settingsProvider.notifier).update(
                                  settings.copyWith(languageCode: set.first),
                                );
                          },
                        ),
                        const SizedBox(height: 18),
                        Text(
                          strings.theme,
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        SegmentedButton<ThemeMode>(
                          segments: [
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text(strings.themeLight),
                              icon: const Icon(Icons.light_mode_outlined,
                                  size: 17),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text(strings.themeDark),
                              icon: const Icon(Icons.dark_mode_outlined,
                                  size: 17),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text(strings.themeSystem),
                              icon: const Icon(Icons.brightness_auto_outlined,
                                  size: 17),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (set) {
                            ref.read(settingsProvider.notifier).update(
                                  settings.copyWith(themeMode: set.first),
                                );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Data Management Card
                _SectionTitle(strings.dataManagement),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.auto_awesome_outlined,
                              color: scheme.primary),
                        ),
                        title: Text(
                          strings.loadDemoData,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(strings.loadDemoSubtitle),
                        onTap: () async {
                          await ref.read(salonProvider.notifier).loadDemoData();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(strings.demoLoadedMsg)),
                            );
                          }
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: scheme.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.delete_sweep_outlined,
                              color: scheme.error),
                        ),
                        title: Text(
                          strings.clearAllData,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: scheme.error,
                          ),
                        ),
                        subtitle: Text(strings.clearAllSubtitle),
                        onTap: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(strings.clearAllData),
                              content: Text(strings.clearAllSubtitle),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                  child: Text(strings.cancel),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: scheme.error,
                                    foregroundColor: scheme.onError,
                                  ),
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                  child: Text(strings.delete),
                                ),
                              ],
                            ),
                          );
                          if (ok == true) {
                            await ref
                                .read(salonProvider.notifier)
                                .clearAllData();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(strings.clearedMsg)),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: Theme.of(context).colorScheme.primary,
          ),
    );
  }
}
