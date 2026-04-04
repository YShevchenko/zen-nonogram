import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);
    final iapService = ref.watch(iapServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Audio',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            title: const Text('Music'),
            subtitle: const Text('Background music'),
            value: settings.musicEnabled,
            onChanged: (value) => settingsNotifier.toggleMusic(value),
          ),
          SwitchListTile(
            title: const Text('Sound Effects'),
            subtitle: const Text('Game sound effects'),
            value: settings.sfxEnabled,
            onChanged: (value) => settingsNotifier.toggleSfx(value),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Game',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            title: const Text('Vibrations'),
            subtitle: const Text('Haptic feedback'),
            value: settings.vibrationsEnabled,
            onChanged: (value) => settingsNotifier.toggleVibrations(value),
          ),
          SwitchListTile(
            title: const Text('Show Hints'),
            subtitle: const Text('Display hint button'),
            value: settings.showHints,
            onChanged: (value) => settingsNotifier.toggleShowHints(value),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Display',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            title: const Text('Dark Mode'),
            subtitle: const Text('Use dark theme'),
            value: settings.darkModeEnabled,
            onChanged: (value) => settingsNotifier.toggleDarkMode(value),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Purchases',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          if (!iapService.adsRemoved)
            ListTile(
              title: const Text('Remove Ads'),
              subtitle: const Text('Remove all advertisements'),
              trailing: ElevatedButton(
                onPressed: () async {
                  final success = await iapService.purchaseRemoveAds();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? 'Ads removed! Thank you!'
                              : 'Purchase failed',
                        ),
                      ),
                    );
                  }
                },
                child: const Text('Buy'),
              ),
            ),
          if (iapService.adsRemoved)
            const ListTile(
              title: Text('Ads Removed'),
              subtitle: Text('Thank you for your support!'),
              trailing: Icon(Icons.check_circle, color: Colors.green),
            ),
          ListTile(
            title: const Text('Restore Purchases'),
            subtitle: const Text('Restore previous purchases'),
            trailing: IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                // Restore purchases
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Purchases restored')),
                );
              },
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'About',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const ListTile(
            title: Text('Version'),
            subtitle: Text('1.0.0'),
          ),
          const ListTile(
            title: Text('Developer'),
            subtitle: Text('Heldig Lab'),
          ),
        ],
      ),
    );
  }
}
