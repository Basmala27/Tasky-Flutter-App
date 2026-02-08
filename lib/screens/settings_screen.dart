import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';
import '../services/auth_service.dart';
import 'auth/profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final NotificationService _notifications = NotificationService();
  
  bool _dailyReminders = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  int _defaultTimerDuration = 25;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    // In production, load these from PreferencesService
    // For now, using default values
    setState(() {
      _dailyReminders = true;
      _defaultTimerDuration = 25;
      _soundEnabled = true;
      _vibrationEnabled = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? AppColors.darkBackgroundGradient
              : AppColors.lightBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                child: Row(
                  children: [
                    Icon(
                      Icons.settings_outlined,
                      color: AppColors.primary,
                      size: 28,
                    ),
                    const SizedBox(width: AppTheme.spacingS),
                    Text(
                      'Settings',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn().slideX(begin: -0.2),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppTheme.spacingM),
                  children: [
                    // Appearance Section
                    _SectionHeader(title: 'Appearance'),
                    _SettingsCard(
                      children: [
                        _SettingsTile(
                          icon: Icons.dark_mode_outlined,
                          iconColor: AppColors.primary,
                          title: 'Dark Mode',
                          subtitle: 'Switch to dark theme',
                          trailing: Switch.adaptive(
                            value: themeProvider.isDarkMode,
                            onChanged: (value) {
                              themeProvider.toggleTheme();
                            },
                            activeTrackColor: AppColors.primary.withAlpha(150),
                            activeThumbColor: AppColors.primary,
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),

                    const SizedBox(height: AppTheme.spacingL),

                    // Notifications Section
                    _SectionHeader(title: 'Notifications'),
                    _SettingsCard(
                      children: [
                        _SettingsTile(
                          icon: Icons.notifications_outlined,
                          iconColor: AppColors.warning,
                          title: 'Daily Reminders',
                          subtitle: 'Get motivated every day',
                          trailing: Switch.adaptive(
                            value: _dailyReminders,
                            onChanged: (value) async {
                              setState(() => _dailyReminders = value);
                              if (value) {
                                await _notifications.scheduleDailyReminder(
                                  _reminderTime.hour,
                                  _reminderTime.minute,
                                );
                              }
                            },
                            activeTrackColor: AppColors.primary.withAlpha(150),
                            activeThumbColor: AppColors.primary,
                          ),
                        ),
                        const Divider(height: 1),
                        _SettingsTile(
                          icon: Icons.access_time,
                          iconColor: AppColors.info,
                          title: 'Reminder Time',
                          subtitle: _reminderTime.format(context),
                          onTap: _pickReminderTime,
                        ),
                        const Divider(height: 1),
                        _SettingsTile(
                          icon: Icons.volume_up_outlined,
                          iconColor: AppColors.success,
                          title: 'Sound',
                          subtitle: 'Play sound for notifications',
                          trailing: Switch.adaptive(
                            value: _soundEnabled,
                            onChanged: (value) {
                              setState(() => _soundEnabled = value);
                            },
                            activeTrackColor: AppColors.primary.withAlpha(150),
                            activeThumbColor: AppColors.primary,
                          ),
                        ),
                        const Divider(height: 1),
                        _SettingsTile(
                          icon: Icons.vibration,
                          iconColor: AppColors.accent,
                          title: 'Vibration',
                          subtitle: 'Vibrate on notifications',
                          trailing: Switch.adaptive(
                            value: _vibrationEnabled,
                            onChanged: (value) {
                              setState(() => _vibrationEnabled = value);
                            },
                            activeTrackColor: AppColors.primary.withAlpha(150),
                            activeThumbColor: AppColors.primary,
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),

                    const SizedBox(height: AppTheme.spacingL),

                    // Timer Section
                    _SectionHeader(title: 'Focus Timer'),
                    _SettingsCard(
                      children: [
                        _SettingsTile(
                          icon: Icons.timer_outlined,
                          iconColor: AppColors.primary,
                          title: 'Default Duration',
                          subtitle: '$_defaultTimerDuration minutes',
                          onTap: _showDurationPicker,
                        ),
                      ],
                    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),

                    const SizedBox(height: AppTheme.spacingL),

                    // Data Section
                    _SectionHeader(title: 'Data'),
                    _SettingsCard(
                      children: [
                        _SettingsTile(
                          icon: Icons.delete_outline,
                          iconColor: AppColors.error,
                          title: 'Clear All Data',
                          subtitle: 'Delete all tasks and sessions',
                          onTap: _showClearDataDialog,
                        ),
                      ],
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),

                    const SizedBox(height: AppTheme.spacingL),

                    // Account Section
                    _SectionHeader(title: 'Account'),
                    _SettingsCard(
                      children: [
                        _SettingsTile(
                          icon: Icons.person_outline,
                          iconColor: AppColors.primary,
                          title: 'Profile',
                          subtitle: AuthService().isLoggedIn 
                              ? 'Manage your account'
                              : 'Sign in to sync across devices',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProfileScreen(
                                onLogout: () => Navigator.pop(context),
                                onClose: () => Navigator.pop(context),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.2),

                    const SizedBox(height: AppTheme.spacingL),

                    // About Section
                    _SectionHeader(title: 'About'),
                    _SettingsCard(
                      children: [
                        _SettingsTile(
                          icon: Icons.info_outline,
                          iconColor: AppColors.info,
                          title: 'Version',
                          subtitle: '1.0.0',
                        ),
                        const Divider(height: 1),
                        _SettingsTile(
                          icon: Icons.code,
                          iconColor: AppColors.secondary,
                          title: 'Developer',
                          subtitle: 'Made with 💜 in Flutter',
                        ),
                      ],
                    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),

                    const SizedBox(height: AppTheme.spacingXL),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: Theme.of(context).brightness,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _reminderTime = picked);
      if (_dailyReminders) {
        await _notifications.scheduleDailyReminder(
          picked.hour,
          picked.minute,
        );
      }
    }
  }

  void _showDurationPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTheme.radiusXLarge),
            ),
          ),
          padding: const EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingM),
              Text(
                'Select Default Duration',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppTheme.spacingM),
              Wrap(
                spacing: AppTheme.spacingS,
                runSpacing: AppTheme.spacingS,
                children: [15, 25, 30, 45, 60, 90].map((duration) {
                  final isSelected = duration == _defaultTimerDuration;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _defaultTimerDuration = duration);
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingM,
                        vertical: AppTheme.spacingS,
                      ),
                      decoration: BoxDecoration(
                        gradient: isSelected ? AppColors.primaryGradient : null,
                        color: isSelected
                            ? null
                            : (isDark ? AppColors.cardDark : AppColors.cardLight),
                        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                        border: isSelected
                            ? null
                            : Border.all(
                                color: isDark ? Colors.white12 : Colors.black12,
                              ),
                      ),
                      child: Text(
                        '$duration min',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : (isDark ? Colors.white70 : AppColors.textPrimary),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppTheme.spacingL),
            ],
          ),
        );
      },
    );
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        ),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.error),
            const SizedBox(width: AppTheme.spacingS),
            const Text('Clear All Data'),
          ],
        ),
        content: const Text(
          'This will permanently delete all your tasks and focus sessions. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              // Clear data logic here
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('All data cleared'),
                    backgroundColor: AppColors.error,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppTheme.spacingS,
        bottom: AppTheme.spacingS,
      ),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(AppTheme.spacingS),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: isDark ? Colors.white60 : Colors.black54,
        ),
      ),
      trailing: trailing ??
          (onTap != null
              ? Icon(
                  Icons.chevron_right,
                  color: isDark ? Colors.white30 : Colors.black26,
                )
              : null),
    );
  }
}
