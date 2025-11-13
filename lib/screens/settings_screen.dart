import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/swap_provider.dart';
import '../utils/theme.dart';
import 'sign_in_screen.dart';
import 'swap_offers_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userModel = authProvider.userModel;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile section
              Container(
                padding: const EdgeInsets.all(24),
                color: AppTheme.secondaryDark,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: AppTheme.accentYellow,
                      child: Text(
                        userModel?.displayName.isNotEmpty == true
                            ? userModel!.displayName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userModel?.displayName ?? 'Unknown',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            userModel?.email ?? '',
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppTheme.textGray,
                                    ),
                          ),
                          const SizedBox(height: 8),
                          if (userModel?.emailVerified == true)
                            Row(
                              children: [
                                const Icon(
                                  Icons.verified,
                                  size: 16,
                                  color: Colors.green,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Verified',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Colors.green,
                                      ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Swap Offers section
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Swaps',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textGray,
                      ),
                ),
              ),
              Consumer<SwapProvider>(
                builder: (context, swapProvider, _) {
                  final pendingCount = swapProvider.getPendingOffersCount();
                  return _SettingsTile(
                    title: 'Swap Offers',
                    subtitle: pendingCount > 0
                        ? '$pendingCount pending offer${pendingCount > 1 ? 's' : ''}'
                        : 'View sent and received swap offers',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (pendingCount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.accentYellow,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$pendingCount',
                              style: const TextStyle(
                                color: AppTheme.primaryDark,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_ios, size: 16),
                      ],
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SwapOffersScreen(),
                        ),
                      );
                    },
                  );
                },
              ),
              const Divider(),
              // Notification settings
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Preferences',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textGray,
                      ),
                ),
              ),
              _SettingsTile(
                title: 'Notification reminders',
                subtitle: 'Get notified about swap offers and messages',
                trailing: Switch(
                  value: userModel?.notificationEnabled ?? true,
                  onChanged: (value) {
                    authProvider.updateUserSettings(
                      notificationEnabled: value,
                    );
                  },
                  activeColor: AppTheme.accentYellow,
                ),
              ),
              _SettingsTile(
                title: 'Email Updates',
                subtitle: 'Receive email notifications for important updates',
                trailing: Switch(
                  value: userModel?.emailUpdatesEnabled ?? true,
                  onChanged: (value) {
                    authProvider.updateUserSettings(
                      emailUpdatesEnabled: value,
                    );
                  },
                  activeColor: AppTheme.accentYellow,
                ),
              ),
              const Divider(),
              // About section
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'About',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textGray,
                      ),
                ),
              ),
              _SettingsTile(
                title: 'App Version',
                subtitle: '1.0.0',
                trailing: const SizedBox(),
              ),
              _SettingsTile(
                title: 'Terms of Service',
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  // Navigate to terms of service
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Terms of Service coming soon'),
                    ),
                  );
                },
              ),
              _SettingsTile(
                title: 'Privacy Policy',
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  // Navigate to privacy policy
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Privacy Policy coming soon'),
                    ),
                  );
                },
              ),
              const Divider(),
              // Sign out button
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Sign Out'),
                          content: const Text(
                              'Are you sure you want to sign out?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text(
                                'Sign Out',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true && context.mounted) {
                        await authProvider.signOut();
                        if (context.mounted) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => const SignInScreen(),
                            ),
                            (route) => false,
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Sign Out'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.title,
    this.subtitle,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: trailing,
      onTap: onTap,
    );
  }
}
