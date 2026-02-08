import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// A circular timer display with animation
class AnimatedTimerCircle extends StatelessWidget {
  final int totalSeconds;
  final int remainingSeconds;
  final bool isRunning;
  final double size;
  final double lineWidth;

  const AnimatedTimerCircle({
    super.key,
    required this.totalSeconds,
    required this.remainingSeconds,
    this.isRunning = false,
    this.size = 250,
    this.lineWidth = 12,
  });

  String get _timeString {
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  double get _percent {
    if (totalSeconds == 0) return 0;
    return remainingSeconds / totalSeconds;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return CircularPercentIndicator(
      radius: size / 2,
      lineWidth: lineWidth,
      percent: _percent,
      animation: true,
      animationDuration: 500,
      animateFromLastPercent: true,
      circularStrokeCap: CircularStrokeCap.round,
      backgroundColor: isDark
          ? AppColors.cardDark
          : AppColors.backgroundLight,
      linearGradient: AppColors.primaryGradient,
      center: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _timeString,
            style: TextStyle(
              fontSize: size / 4,
              fontWeight: FontWeight.w300,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppTheme.spacingS),
          AnimatedContainer(
            duration: AppTheme.animationNormal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingM,
              vertical: AppTheme.spacingXS,
            ),
            decoration: BoxDecoration(
              color: isRunning
                  ? AppColors.success.withAlpha(26)
                  : AppColors.warning.withAlpha(26),
              borderRadius: BorderRadius.circular(AppTheme.radiusRound),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isRunning ? Icons.play_arrow : Icons.pause,
                  size: 16,
                  color: isRunning ? AppColors.success : AppColors.warning,
                ),
                const SizedBox(width: 4),
                Text(
                  isRunning ? 'FOCUS' : 'PAUSED',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isRunning ? AppColors.success : AppColors.warning,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A linear progress bar with gradient
class GradientProgressBar extends StatelessWidget {
  final double percent;
  final double height;
  final LinearGradient? gradient;
  final Color? backgroundColor;

  const GradientProgressBar({
    super.key,
    required this.percent,
    this.height = 8,
    this.gradient,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ??
            (isDark ? AppColors.cardDark : AppColors.backgroundLight),
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: percent.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient ?? AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(height / 2),
          ),
        ),
      ),
    );
  }
}

/// A stat progress card
class StatProgressCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final double percent;
  final Color? progressColor;
  final IconData? icon;

  const StatProgressCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.percent,
    this.progressColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = progressColor ?? AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        boxShadow: isDark ? AppColors.cardShadowDark : AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacingS),
                  decoration: BoxDecoration(
                    color: color.withAlpha(26),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: AppTheme.spacingM),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      value,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${(percent * 100).toInt()}%',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          GradientProgressBar(
            percent: percent,
            gradient: LinearGradient(
              colors: [color, color.withAlpha(179)],
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppTheme.spacingS),
            Text(
              subtitle!,
              style: theme.textTheme.labelSmall,
            ),
          ],
        ],
      ),
    );
  }
}
