import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// A placeholder widget shown when a list or screen has no data.
///
/// Displays an [icon], a [title] and an optional [subtitle] with an optional
/// action button.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.iconSize = 80,
    this.iconColor,
    this.compact = false,
  });

  /// The large icon shown above the text.
  final IconData icon;

  /// Primary message (e.g. "No hay transacciones").
  final String title;

  /// Secondary, more detailed message.
  final String? subtitle;

  /// Label for the optional CTA button.
  final String? actionLabel;

  /// Callback when the CTA button is tapped.
  final VoidCallback? onAction;

  /// Size of the icon. Defaults to 80.
  final double iconSize;

  /// Custom icon colour. Defaults to [ColorScheme.onSurfaceVariant] at 40%
  /// opacity.
  final Color? iconColor;

  /// When `true`, reduces vertical padding — useful inside bottom sheets or
  /// smaller containers.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveIconColor = iconColor ??
        theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 32,
          vertical: compact ? 24 : 48,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: iconSize + 32,
              height: iconSize + 32,
              decoration: BoxDecoration(
                color: effectiveIconColor.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: effectiveIconColor,
              ),
            )
                .animate()
                .scale(
                  begin: const Offset(0.7, 0.7),
                  end: const Offset(1.0, 1.0),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.elasticOut,
                )
                .fadeIn(duration: const Duration(milliseconds: 400)),

            SizedBox(height: compact ? 16 : 24),

            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            )
                .animate()
                .fadeIn(
                  duration: const Duration(milliseconds: 400),
                  delay: const Duration(milliseconds: 150),
                )
                .slideY(begin: 0.2, end: 0),

            // Subtitle
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              )
                  .animate()
                  .fadeIn(
                    duration: const Duration(milliseconds: 400),
                    delay: const Duration(milliseconds: 250),
                  )
                  .slideY(begin: 0.2, end: 0),
            ],

            // Action button
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: compact ? 16 : 24),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add, size: 20),
                label: Text(actionLabel!),
              )
                  .animate()
                  .fadeIn(
                    duration: const Duration(milliseconds: 400),
                    delay: const Duration(milliseconds: 350),
                  )
                  .slideY(begin: 0.3, end: 0),
            ],
          ],
        ),
      ),
    );
  }
}
