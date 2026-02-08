import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../providers/focus_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> with TickerProviderStateMixin {
  // Timer presets in minutes
  final List<int> presets = [15, 25, 30, 45, 60, 90];
  int selectedPreset = 25;
  
  // Timer state
  int totalSeconds = 25 * 60;
  int remainingSeconds = 25 * 60;
  bool isRunning = false;
  bool isPaused = false;
  bool isCustomTime = false;
  int customMinutes = 0;
  int customSeconds = 0;
  Timer? _timer;
  
  // Animation controllers
  late AnimationController _pulseController;
  late AnimationController _breatheController;
  
  final NotificationService _notifications = NotificationService();
  
  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }
  
  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    _breatheController.dispose();
    super.dispose();
  }
  
  void _selectPreset(int minutes) {
    if (isRunning) return;
    setState(() {
      selectedPreset = minutes;
      totalSeconds = minutes * 60;
      remainingSeconds = minutes * 60;
      isCustomTime = false;
    });
    HapticFeedback.selectionClick();
  }
  
  void _setCustomTime(int minutes, int seconds) {
    if (isRunning) return;
    final total = (minutes * 60) + seconds;
    if (total <= 0) return;
    
    setState(() {
      customMinutes = minutes;
      customSeconds = seconds;
      isCustomTime = true;
      selectedPreset = -1; // Deselect presets
      totalSeconds = total;
      remainingSeconds = total;
    });
    HapticFeedback.selectionClick();
  }
  
  void _showCustomTimeDialog() {
    int tempMinutes = customMinutes > 0 ? customMinutes : 25;
    int tempSeconds = customSeconds;
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final theme = Theme.of(context);
            final isDark = theme.brightness == Brightness.dark;
            
            return AlertDialog(
              backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
              ),
              title: Row(
                children: [
                  Icon(Icons.timer_outlined, color: AppColors.primary),
                  const SizedBox(width: AppTheme.spacingS),
                  Text(
                    'Custom Timer',
                    style: TextStyle(
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Set your focus duration',
                    style: TextStyle(
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingL),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Minutes
                      Column(
                        children: [
                          Text(
                            'Minutes',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacingS),
                          Container(
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  iconSize: 20,
                                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                  padding: EdgeInsets.zero,
                                  onPressed: () {
                                    if (tempMinutes > 0) {
                                      setDialogState(() => tempMinutes--);
                                    }
                                  },
                                  icon: Icon(
                                    Icons.remove_circle_outline,
                                    color: AppColors.primary,
                                  ),
                                ),
                                SizedBox(
                                  width: 32,
                                  child: Text(
                                    tempMinutes.toString().padLeft(2, '0'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  iconSize: 20,
                                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                  padding: EdgeInsets.zero,
                                  onPressed: () {
                                    if (tempMinutes < 180) {
                                      setDialogState(() => tempMinutes++);
                                    }
                                  },
                                  icon: Icon(
                                    Icons.add_circle_outline,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingS),
                        child: Text(
                          ':',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      // Seconds
                      Column(
                        children: [
                          Text(
                            'Seconds',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacingS),
                          Container(
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  iconSize: 20,
                                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                  padding: EdgeInsets.zero,
                                  onPressed: () {
                                    if (tempSeconds > 0) {
                                      setDialogState(() => tempSeconds--);
                                    } else if (tempMinutes > 0) {
                                      setDialogState(() {
                                        tempMinutes--;
                                        tempSeconds = 59;
                                      });
                                    }
                                  },
                                  icon: Icon(
                                    Icons.remove_circle_outline,
                                    color: AppColors.primary,
                                  ),
                                ),
                                SizedBox(
                                  width: 32,
                                  child: Text(
                                    tempSeconds.toString().padLeft(2, '0'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  iconSize: 20,
                                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                  padding: EdgeInsets.zero,
                                  onPressed: () {
                                    if (tempSeconds < 59) {
                                      setDialogState(() => tempSeconds++);
                                    } else {
                                      setDialogState(() {
                                        tempMinutes++;
                                        tempSeconds = 0;
                                      });
                                    }
                                  },
                                  icon: Icon(
                                    Icons.add_circle_outline,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  // Quick presets for common custom times
                  Wrap(
                    spacing: AppTheme.spacingS,
                    children: [
                      _QuickTimeChip(
                        label: '5:00',
                        onTap: () => setDialogState(() {
                          tempMinutes = 5;
                          tempSeconds = 0;
                        }),
                      ),
                      _QuickTimeChip(
                        label: '10:30',
                        onTap: () => setDialogState(() {
                          tempMinutes = 10;
                          tempSeconds = 30;
                        }),
                      ),
                      _QuickTimeChip(
                        label: '20:00',
                        onTap: () => setDialogState(() {
                          tempMinutes = 20;
                          tempSeconds = 0;
                        }),
                      ),
                      _QuickTimeChip(
                        label: '1:30:00',
                        onTap: () => setDialogState(() {
                          tempMinutes = 90;
                          tempSeconds = 0;
                        }),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: isDark ? Colors.white60 : Colors.black54),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (tempMinutes > 0 || tempSeconds > 0) {
                      _setCustomTime(tempMinutes, tempSeconds);
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    ),
                  ),
                  child: const Text('Set Timer'),
                ),
              ],
            );
          },
        );
      },
    );
  }
  
  void _startTimer() {
    if (isRunning && !isPaused) return;
    
    setState(() {
      isRunning = true;
      isPaused = false;
    });
    
    _pulseController.repeat(reverse: true);
    HapticFeedback.mediumImpact();
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        setState(() {
          remainingSeconds--;
        });
      } else {
        _completeSession();
      }
    });
  }
  
  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      isPaused = true;
    });
    _pulseController.stop();
    HapticFeedback.lightImpact();
  }
  
  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      isRunning = false;
      isPaused = false;
      remainingSeconds = totalSeconds;
    });
    _pulseController.stop();
    _pulseController.reset();
    HapticFeedback.mediumImpact();
  }
  
  Future<void> _completeSession() async {
    _timer?.cancel();
    _pulseController.stop();

    final focusProvider = context.read<FocusProvider>();
    await focusProvider.addSessionByMinutes(totalSeconds ~/ 60);

    await _notifications.showTimerComplete();
    
    HapticFeedback.heavyImpact();
    
    if (mounted) {
      setState(() {
        isRunning = false;
        isPaused = false;
        remainingSeconds = totalSeconds;
      });
      
      _showCompletionDialog();
    }
  }
  
  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.success.withValues(alpha: 0.9),
                AppColors.success.withValues(alpha: 0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusXLarge),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.celebration,
                  size: 48,
                  color: Colors.white,
                ),
              ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
              const SizedBox(height: AppTheme.spacingM),
              const Text(
                '🎉 Session Complete!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: AppTheme.spacingS),
              Text(
                isCustomTime 
                  ? 'You focused for ${customMinutes}m ${customSeconds}s!'
                  : 'You focused for $selectedPreset minutes!',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ).animate().fadeIn(delay: 400.ms),
              const SizedBox(height: AppTheme.spacingL),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.success,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingXL,
                    vertical: AppTheme.spacingM,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                  ),
                ),
                child: const Text(
                  'Awesome!',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3),
            ],
          ),
        ),
      ),
    );
  }
  
  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
  
  double get progress => 1 - (remainingSeconds / totalSeconds);
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final focusProvider = context.watch<FocusProvider>();
    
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
                      Icons.timer_outlined,
                      color: AppColors.primary,
                      size: 28,
                    ),
                    const SizedBox(width: AppTheme.spacingS),
                    Text(
                      'Focus Timer',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn().slideX(begin: -0.2),
              
              // Stats Cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.local_fire_department,
                        iconColor: AppColors.warning,
                        label: 'Today',
                        value: '${focusProvider.todayMinutes}m',
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacingM),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.emoji_events,
                        iconColor: AppColors.accent,
                        label: 'Sessions',
                        value: '${focusProvider.sessions.length}',
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
              
              const Spacer(),
              
              // Timer Circle
              AnimatedBuilder(
                animation: _breatheController,
                builder: (context, child) {
                  final breatheValue = _breatheController.value;
                  final scale = 1.0 + (isRunning && !isPaused ? breatheValue * 0.02 : 0);
                  
                  return Transform.scale(
                    scale: scale,
                    child: child,
                  );
                },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer glow
                    if (isRunning && !isPaused)
                      Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 40,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                      ).animate(
                        onPlay: (controller) => controller.repeat(reverse: true),
                      ).fade(
                        begin: 0.5, 
                        end: 1.0, 
                        duration: 2.seconds,
                      ),
                    
                    // Progress circle
                    CircularPercentIndicator(
                      radius: 130,
                      lineWidth: 12,
                      percent: progress.clamp(0.0, 1.0),
                      circularStrokeCap: CircularStrokeCap.round,
                      backgroundColor: isDark 
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black.withValues(alpha: 0.05),
                      linearGradient: AppColors.primaryGradient,
                      center: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Time display
                          Text(
                            _formatTime(remainingSeconds),
                            style: TextStyle(
                              fontSize: 52,
                              fontWeight: FontWeight.w200,
                              letterSpacing: 4,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Status
                          Text(
                            isRunning 
                              ? (isPaused ? 'Paused' : 'Focusing...')
                              : 'Ready',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isRunning && !isPaused 
                                ? AppColors.primary 
                                : (isDark ? Colors.white60 : Colors.black54),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.8, 0.8)),
              
              const SizedBox(height: AppTheme.spacingXL),
              
              // Preset Selection
              if (!isRunning) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
                  child: Text(
                    'Select Duration',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingM),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
                  child: Row(
                    children: [
                      // Preset buttons
                      ...presets.map((preset) {
                        final isSelected = preset == selectedPreset && !isCustomTime;
                        return Padding(
                          padding: const EdgeInsets.only(right: AppTheme.spacingS),
                          child: GestureDetector(
                            onTap: () => _selectPreset(preset),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.spacingM,
                                vertical: AppTheme.spacingS,
                              ),
                              decoration: BoxDecoration(
                                gradient: isSelected ? AppColors.primaryGradient : null,
                                color: isSelected 
                                  ? null 
                                  : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
                                borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                                border: isSelected 
                                  ? null 
                                  : Border.all(
                                      color: isDark ? Colors.white12 : Colors.black12,
                                    ),
                                boxShadow: isSelected ? AppColors.elevatedShadow : null,
                              ),
                              child: Text(
                                '$preset min',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isSelected 
                                    ? Colors.white 
                                    : (isDark ? Colors.white70 : AppColors.textPrimary),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      // Custom button
                      GestureDetector(
                        onTap: _showCustomTimeDialog,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spacingM,
                            vertical: AppTheme.spacingS,
                          ),
                          decoration: BoxDecoration(
                            gradient: isCustomTime ? AppColors.accentGradient : null,
                            color: isCustomTime 
                              ? null 
                              : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
                            borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                            border: isCustomTime 
                              ? null 
                              : Border.all(
                                  color: AppColors.accent.withValues(alpha: 0.5),
                                  width: 1.5,
                                ),
                            boxShadow: isCustomTime ? AppColors.elevatedShadow : null,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                size: 16,
                                color: isCustomTime 
                                  ? Colors.white 
                                  : AppColors.accent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isCustomTime 
                                  ? '${customMinutes.toString().padLeft(2, '0')}:${customSeconds.toString().padLeft(2, '0')}'
                                  : 'Custom',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isCustomTime 
                                    ? Colors.white 
                                    : AppColors.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 300.ms),
              ],
              
              const Spacer(),
              
              // Control Buttons
              Padding(
                padding: const EdgeInsets.all(AppTheme.spacingL),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Reset Button
                    if (isRunning) ...[
                      _ControlButton(
                        icon: Icons.stop_rounded,
                        label: 'Reset',
                        onTap: _resetTimer,
                        backgroundColor: AppColors.error.withValues(alpha: 0.1),
                        iconColor: AppColors.error,
                      ),
                      const SizedBox(width: AppTheme.spacingL),
                    ],
                    
                    // Main Button (Start/Pause/Resume)
                    GestureDetector(
                      onTap: () {
                        if (!isRunning || isPaused) {
                          _startTimer();
                        } else {
                          _pauseTimer();
                        }
                      },
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                          boxShadow: AppColors.elevatedShadow,
                        ),
                        child: Icon(
                          isRunning && !isPaused 
                            ? Icons.pause_rounded 
                            : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ).animate().scale(delay: 400.ms, duration: 300.ms),
                    
                    // Skip Button (when running)
                    if (isRunning) ...[
                      const SizedBox(width: AppTheme.spacingL),
                      _ControlButton(
                        icon: Icons.skip_next_rounded,
                        label: 'Skip',
                        onTap: () => _completeSession(),
                        backgroundColor: AppColors.success.withValues(alpha: 0.1),
                        iconColor: AppColors.success,
                      ),
                    ],
                  ],
                ),
              ),
              
              const SizedBox(height: AppTheme.spacingM),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingS),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: AppTheme.spacingS),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color iconColor;
  
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.backgroundColor,
    required this.iconColor,
  });
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: iconColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTimeChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  
  const _QuickTimeChip({
    required this.label,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingM,
          vertical: AppTheme.spacingXS,
        ),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
