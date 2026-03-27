import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// A full-screen semi-transparent overlay with a centred loading indicator.
///
/// Use it as a [Stack] child on top of your page content:
/// ```dart
/// Stack(
///   children: [
///     _pageContent(),
///     if (isLoading) const LoadingOverlay(),
///   ],
/// )
/// ```
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    super.key,
    this.message,
    this.backgroundColor,
    this.indicatorColor,
    this.dismissible = false,
    this.onDismiss,
  });

  /// Optional message displayed below the spinner.
  final String? message;

  /// Background colour of the overlay. Defaults to semi-transparent black.
  final Color? backgroundColor;

  /// Colour of the [CircularProgressIndicator].
  final Color? indicatorColor;

  /// Whether tapping outside the indicator dismisses the overlay.
  final bool dismissible;

  /// Called when the overlay is dismissed (only when [dismissible] is true).
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: dismissible ? onDismiss : null,
      child: AbsorbPointer(
        absorbing: true,
        child: Container(
          color: backgroundColor ?? Colors.black.withValues(alpha: 0.45),
          alignment: Alignment.center,
          child: _buildContent(theme),
        ),
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 3.5,
              valueColor: AlwaysStoppedAnimation<Color>(
                indicatorColor ?? theme.colorScheme.primary,
              ),
            ),
          )
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(
                duration: const Duration(milliseconds: 1500),
                color: (indicatorColor ?? theme.colorScheme.primary)
                    .withValues(alpha: 0.3),
              ),
          if (message != null) ...[
            const SizedBox(height: 20),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
                .animate()
                .fadeIn(duration: const Duration(milliseconds: 400))
                .slideY(begin: 0.15, end: 0),
          ],
        ],
      ),
    )
        .animate()
        .scale(
          begin: const Offset(0.85, 0.85),
          end: const Offset(1.0, 1.0),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
        )
        .fadeIn(duration: const Duration(milliseconds: 250));
  }
}

/// A simple inline loading widget (not an overlay) for embedding inside lists,
/// buttons, etc.
class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({
    super.key,
    this.size = 24,
    this.strokeWidth = 2.5,
    this.color,
    this.message,
  });

  final double size;
  final double strokeWidth;
  final Color? color;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final indicatorColor = color ?? theme.colorScheme.primary;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: strokeWidth,
              valueColor: AlwaysStoppedAnimation<Color>(indicatorColor),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 12),
            Text(
              message!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
