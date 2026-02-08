import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/cloud_sync_service.dart';
import '../../services/preferences_service.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onLogout;
  final VoidCallback? onClose;

  const ProfileScreen({
    super.key,
    this.onLogout,
    this.onClose,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  final _cloudSyncService = CloudSyncService();
  final _prefsService = PreferencesService();
  
  bool _isSyncing = false;
  bool _notificationsEnabled = true;
  bool _biometricsEnabled = false;
  int _tasksCompleted = 0;
  int _currentStreak = 0;
  int _totalFocusMinutes = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
    _loadPreferences();
  }

  Future<void> _loadStats() async {
    _tasksCompleted = _prefsService.getTasksCompleted();
    _currentStreak = _prefsService.getCurrentStreak();
    _totalFocusMinutes = await _prefsService.getTotalFocusMinutes();
    if (mounted) setState(() {});
  }

  Future<void> _loadPreferences() async {
    _notificationsEnabled = await _prefsService.getNotificationsEnabled();
    _biometricsEnabled = await _prefsService.getBiometricsEnabled();
    if (mounted) setState(() {});
  }

  Future<void> _handleSync() async {
    if (!_authService.isLoggedIn) {
      _showError('Please sign in to sync your data');
      return;
    }

    setState(() => _isSyncing = true);
    HapticFeedback.lightImpact();

    try {
      await _cloudSyncService.syncAll();
      if (mounted) {
        _showSuccess('Data synced successfully!');
      }
    } catch (e) {
      if (mounted) {
        _showError('Sync failed: ${e.toString()}');
      }
    }

    if (mounted) {
      setState(() => _isSyncing = false);
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text(
          'Are you sure you want to sign out? Your local data will be preserved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.signOut();
      if (mounted) {
        widget.onLogout?.call();
      }
    }
  }

  Future<void> _handleDeleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone and all your cloud data will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete Forever'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await _authService.deleteAccount();
      if (success && mounted) {
        _showSuccess('Account deleted successfully');
        widget.onLogout?.call();
      } else if (_authService.error != null && mounted) {
        _showError(_authService.error!);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
      ),
    );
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    IconButton(
                      onPressed: widget.onClose ?? () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Profile',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 48), // Balance the back button
                  ],
                ).animate().fadeIn(),

                const SizedBox(height: AppTheme.spacingXL),

                // Profile Avatar
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                        backgroundImage: _authService.photoUrl != null
                            ? NetworkImage(_authService.photoUrl!)
                            : null,
                        child: _authService.photoUrl == null
                            ? Text(
                                _authService.displayName.substring(0, 1).toUpperCase(),
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              )
                            : null,
                      ),
                      if (_authService.isLoggedIn)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark ? AppColors.surfaceDark : Colors.white,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ).animate().fadeIn(delay: 100.ms).scale(),

                const SizedBox(height: AppTheme.spacingM),

                // User Name
                Text(
                  _authService.displayName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 200.ms),

                // User Email
                if (_authService.email != null) ...[
                  const SizedBox(height: AppTheme.spacingXS),
                  Text(
                    _authService.email!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 250.ms),
                ],

                const SizedBox(height: AppTheme.spacingXL),

                // Stats Cards
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.task_alt_rounded,
                        value: _tasksCompleted.toString(),
                        label: 'Tasks Done',
                        color: AppColors.success,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacingM),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.local_fire_department_rounded,
                        value: '$_currentStreak',
                        label: 'Day Streak',
                        color: AppColors.warning,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacingM),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.timer_rounded,
                        value: '${_totalFocusMinutes}m',
                        label: 'Focus Time',
                        color: AppColors.info,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),

                const SizedBox(height: AppTheme.spacingXL),

                // Settings Section
                _SectionHeader(title: 'Settings', isDark: isDark),

                const SizedBox(height: AppTheme.spacingM),

                // Theme Toggle
                _SettingsTile(
                  icon: Icons.dark_mode_rounded,
                  title: 'Dark Mode',
                  subtitle: 'Switch between light and dark themes',
                  isDark: isDark,
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    onChanged: (value) => themeProvider.toggleTheme(),
                    activeTrackColor: AppColors.primary.withAlpha(150),
                    activeThumbColor: AppColors.primary,
                  ),
                ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1),

                const SizedBox(height: AppTheme.spacingS),

                // Notifications Toggle
                _SettingsTile(
                  icon: Icons.notifications_rounded,
                  title: 'Notifications',
                  subtitle: 'Enable task reminders and alerts',
                  isDark: isDark,
                  trailing: Switch(
                    value: _notificationsEnabled,
                    onChanged: (value) async {
                      await _prefsService.setNotificationsEnabled(value);
                      setState(() => _notificationsEnabled = value);
                      HapticFeedback.lightImpact();
                    },
                    activeTrackColor: AppColors.primary.withAlpha(150),
                    activeThumbColor: AppColors.primary,
                  ),
                ).animate().fadeIn(delay: 450.ms).slideX(begin: -0.1),

                const SizedBox(height: AppTheme.spacingS),

                // Biometrics Toggle
                _SettingsTile(
                  icon: Icons.fingerprint_rounded,
                  title: 'Biometric Lock',
                  subtitle: 'Use fingerprint or face to unlock',
                  isDark: isDark,
                  trailing: Switch(
                    value: _biometricsEnabled,
                    onChanged: (value) async {
                      await _prefsService.setBiometricsEnabled(value);
                      setState(() => _biometricsEnabled = value);
                      HapticFeedback.lightImpact();
                    },
                    activeTrackColor: AppColors.primary.withAlpha(150),
                    activeThumbColor: AppColors.primary,
                  ),
                ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.1),

                const SizedBox(height: AppTheme.spacingXL),

                // Sync Section (only if logged in)
                if (_authService.isLoggedIn) ...[
                  _SectionHeader(title: 'Cloud Sync', isDark: isDark),

                  const SizedBox(height: AppTheme.spacingM),

                  _SettingsTile(
                    icon: Icons.cloud_sync_rounded,
                    title: 'Sync Now',
                    subtitle: 'Sync your tasks and focus sessions',
                    isDark: isDark,
                    trailing: _isSyncing
                        ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          )
                        : Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: isDark ? Colors.white38 : Colors.black38,
                          ),
                    onTap: _isSyncing ? null : _handleSync,
                  ).animate().fadeIn(delay: 550.ms).slideX(begin: -0.1),

                  const SizedBox(height: AppTheme.spacingXL),
                ],

                // Account Section
                _SectionHeader(title: 'Account', isDark: isDark),

                const SizedBox(height: AppTheme.spacingM),

                if (_authService.isLoggedIn) ...[
                  _SettingsTile(
                    icon: Icons.logout_rounded,
                    title: 'Sign Out',
                    subtitle: 'Sign out of your account',
                    isDark: isDark,
                    iconColor: AppColors.warning,
                    onTap: _handleLogout,
                  ).animate().fadeIn(delay: 600.ms).slideX(begin: -0.1),

                  const SizedBox(height: AppTheme.spacingS),

                  _SettingsTile(
                    icon: Icons.delete_forever_rounded,
                    title: 'Delete Account',
                    subtitle: 'Permanently delete your account and data',
                    isDark: isDark,
                    iconColor: AppColors.error,
                    onTap: _handleDeleteAccount,
                  ).animate().fadeIn(delay: 650.ms).slideX(begin: -0.1),
                ] else ...[
                  _SettingsTile(
                    icon: Icons.login_rounded,
                    title: 'Sign In',
                    subtitle: 'Sign in to sync across devices',
                    isDark: isDark,
                    iconColor: AppColors.primary,
                    onTap: widget.onClose,
                  ).animate().fadeIn(delay: 600.ms).slideX(begin: -0.1),
                ],

                const SizedBox(height: AppTheme.spacingXL),

                // App Info
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Tasky',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingXS),
                      Text(
                        'Version 1.0.0',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark ? Colors.white38 : Colors.black38,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 700.ms),

                const SizedBox(height: AppTheme.spacingL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final bool isDark;

  const _SectionHeader({
    required this.title,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
        color: isDark ? Colors.white54 : Colors.black54,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final bool isDark;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black12,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 28,
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXS),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.white54 : Colors.black54,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDark;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDark,
    this.trailing,
    this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(
              color: isDark ? Colors.white12 : Colors.black12,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (iconColor ?? AppColors.primary).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                ),
                child: Icon(
                  icon,
                  color: iconColor ?? AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white54 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
