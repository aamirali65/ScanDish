import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Remove this
// import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_theme.dart';
import '../../core/ui/pill_chip.dart';
import '../../core/services/providers.dart';
import '../../core/storage/hive_keys.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late bool _pushNotifications;
  late bool _emailAlerts;
  late String _dietPreference;
  final List<String> _allergies = ['Peanuts', 'Gluten', 'Dairy'];
  late List<String> _selectedAllergies;

  @override
  void initState() {
    super.initState();
    final store = ref.read(hiveStoreProvider);
    _pushNotifications = store.getBool(
      HiveKeys.pushNotifications,
      fallback: true,
    );
    _emailAlerts = store.getBool(HiveKeys.emailAlerts);
    _dietPreference = store.getString(HiveKeys.dietPreference) ?? 'None';
    _selectedAllergies = store.getStringList(HiveKeys.allergies);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          tooltip: 'Go back',
          icon: Icon(Icons.arrow_back, color: context.appColors.primaryTeal),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Account info card
            Text(
              'Profile details',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.appColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  // v1 has no accounts, so there is no profile photo. Use a local
                  // avatar instead of a remote placeholder image.
                  CircleAvatar(
                    backgroundColor: context.appColors.primaryTeal.withValues(
                      alpha: 0.12,
                    ),
                    radius: 24,
                    child: Icon(
                      Icons.person_outline,
                      color: context.appColors.primaryTeal,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? 'Chef',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          user?.anonymousLabel ?? 'Anonymous device',
                          style: TextStyle(
                            color: context.appColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Diet preferences
            Text(
              'Dietary Preferences',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: context.appColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _dietPreference,
                  items:
                      [
                        'None',
                        'Vegan',
                        'Vegetarian',
                        'Keto',
                        'Halal',
                        'Paleo',
                      ].map((diet) {
                        return DropdownMenuItem(value: diet, child: Text(diet));
                      }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _dietPreference = val;
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Allergies
            Text(
              'Allergies / Exclusions',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: _allergies.map((allergy) {
                final isSelected = _selectedAllergies.contains(allergy);
                return PillChip(
                  label: allergy,
                  isSelected: isSelected,
                  unselectedColor: context.appColors.surfaceContainerLowest,
                  selectedFill: context.appColors.primaryTeal.withValues(
                    alpha: 0.15,
                  ),
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedAllergies.remove(allergy);
                      } else {
                        _selectedAllergies.add(allergy);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            // Notifications
            Text(
              'Notifications',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: context.appColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text(
                      'Push Notifications',
                      style: TextStyle(fontSize: 14),
                    ),
                    subtitle: const Text(
                      'Updates about trending recipes',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _pushNotifications,
                    activeThumbColor: context.appColors.primaryTeal,
                    onChanged: (val) {
                      setState(() {
                        _pushNotifications = val;
                      });
                    },
                  ),
                  const Divider(height: 1, indent: 16),
                  SwitchListTile(
                    title: const Text(
                      'Email Alerts',
                      style: TextStyle(fontSize: 14),
                    ),
                    subtitle: const Text(
                      'Weekly meal planning insights',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _emailAlerts,
                    activeThumbColor: context.appColors.primaryTeal,
                    onChanged: (val) {
                      setState(() {
                        _emailAlerts = val;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Appearance
            Text(
              'Appearance',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.appColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                style: const ButtonStyle(
                  minimumSize: WidgetStatePropertyAll(Size(0, 48)),
                ),
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text('System'),
                    icon: Icon(Icons.brightness_auto_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text('Light'),
                    icon: Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text('Dark'),
                    icon: Icon(Icons.dark_mode_outlined),
                  ),
                ],
                selected: {ref.watch(themeModeProvider)},
                onSelectionChanged: (selection) {
                  ref.read(themeModeProvider.notifier).setMode(selection.first);
                },
              ),
            ),
            const SizedBox(height: 40),

            // Privacy & Save
            ElevatedButton(
              onPressed: () async {
                final store = ref.read(hiveStoreProvider);
                await store.setString(HiveKeys.dietPreference, _dietPreference);
                await store.setStringList(
                  HiveKeys.allergies,
                  _selectedAllergies,
                );
                await store.setBool(
                  HiveKeys.pushNotifications,
                  _pushNotifications,
                );
                await store.setBool(HiveKeys.emailAlerts, _emailAlerts);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Preferences saved')),
                );
                context.pop();
              },
              child: const Text('Save Settings'),
            ),
          ],
        ),
      ),
    );
  }
}
