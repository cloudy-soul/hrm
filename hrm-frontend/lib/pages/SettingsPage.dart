import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../settings_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      body: ListView(
        children: [
          Consumer<SettingsProvider>(
            builder: (context, settings, child) {
              return ListTile(
                title: const Text("Dark Mode"),
                trailing: Switch(
                  value: settings.themeMode == ThemeMode.dark,
                  onChanged: (value) {
                    settings.toggleTheme(value);
                  },
                ),
              );
            },
          ),
          ListTile(
            title: const Text("App Info"),
            leading: const Icon(Icons.info_outline),
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AppInfoPage()));
            },
          ),

        ],
      ),
    );
  }
}

class AppInfoPage extends StatelessWidget {
  const AppInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("App Info"),
      ),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("HRM App v1.0.0", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text("Developed by: Rime Tazout"),
            SizedBox(height: 8),
            Text("Languages Used: Dart & Java"),
            SizedBox(height: 8),
            Text("Framework: Flutter, Spring Boot"),
            SizedBox(height: 8),
            Text("Database: MySQL"),
          ],
        ),
      ),
    );
  }
}
