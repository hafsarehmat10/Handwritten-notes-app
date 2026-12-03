
import 'package:flutter/material.dart';
import '../services/app_state_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import 'auth_screens.dart';

class SettingsScreen extends StatelessWidget {
  final AppStateService appState;

  const SettingsScreen({
    super.key,
    required this.appState,
  });

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Colors.red,
                size: 30,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Log out?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'You can continue as a guest next time.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () async {
                      final navigator = Navigator.of(ctx);

                      navigator.pop();

                      await appState.logout();

                      if (!navigator.mounted) return;

                      navigator.pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => LoginScreen(
                            appState: appState,
                          ),
                        ),
                            (_) => false,
                      );
                    },
                    child: const Text('Log out'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = appState.themeOption == AppThemeOption.dark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Settings'),
            Text(
              'Make Handwritten Notes yours',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // Profile Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(0xFF6C5CE7),
                  child: Icon(
                    Icons.person,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appState.userName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        appState.userEmail,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Appearance
          const Text(
            'Appearance',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 8),

          SwitchListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            tileColor: Theme.of(context).colorScheme.surface,
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark Appearance'),
            value: isDark,
            onChanged: (v) => appState.setTheme(
              v ? AppThemeOption.dark : AppThemeOption.light,
            ),
          ),

          const SizedBox(height: 8),

          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            tileColor: Theme.of(context).colorScheme.surface,
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Choose Theme'),
            subtitle: Text(
              appState.themeOption.name.toUpperCase(),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ThemeChangeScreen(
                  appState: appState,
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Preferences
          const Text(
            'Preferences',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 8),

          SwitchListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            tileColor: Theme.of(context).colorScheme.surface,
            secondary: const Icon(Icons.grid_view_rounded),
            title: const Text('Grid Layout'),
            value: appState.isGridLayout,
            onChanged: (v) => appState.toggleGridLayout(v),
          ),

          const SizedBox(height: 8),

          SwitchListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            tileColor: Theme.of(context).colorScheme.surface,
            secondary: const Icon(Icons.sync_rounded),
            title: const Text('Auto Save'),
            value: appState.isAutoSave,
            onChanged: (v) => appState.toggleAutoSave(v),
          ),

          const SizedBox(height: 18),

          // About
          const Text(
            'About',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 8),

          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            tileColor: Theme.of(context).colorScheme.surface,
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text('About Handwritten Notes'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AboutScreen(),
              ),
            ),
          ),

          const SizedBox(height: 8),

          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            tileColor: Theme.of(context).colorScheme.surface,
            leading: const Icon(Icons.help_outline_rounded),
            title: const Text('How to use (Quick Guide)'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const QuickGuideScreen(),
              ),
            ),
          ),

          const SizedBox(height: 8),

          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            tileColor: Theme.of(context).colorScheme.surface,
            leading: const Icon(
              Icons.logout_rounded,
              color: Colors.red,
            ),
            title: const Text(
              'Log out',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
            onTap: () => _showLogoutDialog(context),
          ),
        ],
      ),
    );
  }
}

// ABOUT SCREEN

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            const AppBrandLogo(size: 92),
            const SizedBox(height: 18),
            const Text(
              'Handwritten Notes',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Version 1.0.0\nYour ideas, beautifully kept.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 28),

            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              tileColor: Theme.of(context).colorScheme.surface,
              leading: const Icon(Icons.menu_book_rounded),
              title: const Text('Quick Guide'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const QuickGuideScreen(),
                ),
              ),
            ),

            const SizedBox(height: 10),

            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              tileColor: Theme.of(context).colorScheme.surface,
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Privacy Policy'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Privacy Policy'),
                    content: const Text(
                      'All notes, sketches, and scanned pages are stored locally and privately on your device.',
                    ),
                    actions: [
                      FilledButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 10),

            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              tileColor: Theme.of(context).colorScheme.surface,
              leading: const Icon(Icons.mail_outline_rounded),
              title: const Text('Contact Us'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Support: support@handwrittennotes.app',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// QUICK GUIDE SCREEN

class QuickGuideScreen extends StatelessWidget {
  const QuickGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = [
      'Create a new note',
      'Write or draw',
      'Use tools (pen, eraser)',
      'Organize with folders',
      'Mark important notes',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quick Guide'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Icon(
              Icons.lightbulb_circle_rounded,
              size: 64,
              color: Color(0xFFFDCB6E),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: ListView.separated(
                itemCount: steps.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 12),
                itemBuilder: (context, i) => Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor:
                        Theme.of(context).colorScheme.primary,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        steps[i],
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Got it'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// THEME CHANGE SCREEN

class ThemeChangeScreen extends StatefulWidget {
  final AppStateService appState;

  const ThemeChangeScreen({
    super.key,
    required this.appState,
  });

  @override
  State<ThemeChangeScreen> createState() =>
      _ThemeChangeScreenState();
}

class _ThemeChangeScreenState extends State<ThemeChangeScreen> {
  late AppThemeOption _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.appState.themeOption;
  }

  @override
  Widget build(BuildContext context) {
    final options = [
      (
      AppThemeOption.light,
      'Light Theme',
      const Color(0xFFF8F8FC),
      ),
      (
      AppThemeOption.dark,
      'Dark Theme',
      const Color(0xFF1A1B2E),
      ),
      (
      AppThemeOption.purple,
      'Purple Theme',
      const Color(0xFF6C5CE7),
      ),
      (
      AppThemeOption.blue,
      'Blue Theme',
      const Color(0xFF2563EB),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Theme'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                itemCount: options.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final (opt, label, swatch) = options[i];
                  final active = _selected == opt;

                  return ListTile(
                    onTap: () {
                      setState(() {
                        _selected = opt;
                      });
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: active
                            ? Theme.of(context).colorScheme.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    tileColor:
                    Theme.of(context).colorScheme.surface,
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: swatch,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey.shade300,
                        ),
                      ),
                    ),
                    title: Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    trailing: active
                        ? Icon(
                      Icons.check_circle_rounded,
                      color: Theme.of(context)
                          .colorScheme
                          .primary,
                    )
                        : null,
                  );
                },
              ),
            ),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: () async {
                  final navigator = Navigator.of(context);

                  await widget.appState.setTheme(_selected);

                  if (!navigator.mounted) return;

                  navigator.pop();
                },
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Apply'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
