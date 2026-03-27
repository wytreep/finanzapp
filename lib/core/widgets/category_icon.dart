import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// Displays a category icon inside a tinted circular container.
///
/// Resolves the icon from [AppConstants.categoryIcons] by [iconName] and
/// applies [color] to both the icon tint and the background.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({
    super.key,
    required this.iconName,
    this.color,
    this.size = CategoryIconSize.medium,
    this.showBackground = true,
  });

  /// The key used to look up the [IconData] in [AppConstants.categoryIcons].
  final String iconName;

  /// The accent colour used for the icon and its background tint.
  /// Falls back to [ColorScheme.primary] when `null`.
  final Color? color;

  /// Predefined size variant.
  final CategoryIconSize size;

  /// When `false`, only the icon is rendered without the circular background.
  final bool showBackground;

  /// Returns the [IconData] for a given [name], falling back to a generic
  /// icon when the name is not recognised.
  static IconData resolveIcon(String name) {
    return AppConstants.categoryIcons[name] ?? Icons.category;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? theme.colorScheme.primary;
    final iconData = resolveIcon(iconName);

    final double containerSize;
    final double iconSize;

    switch (size) {
      case CategoryIconSize.small:
        containerSize = 32;
        iconSize = 16;
      case CategoryIconSize.medium:
        containerSize = 44;
        iconSize = 22;
      case CategoryIconSize.large:
        containerSize = 56;
        iconSize = 28;
    }

    if (!showBackground) {
      return Icon(
        iconData,
        size: iconSize,
        color: effectiveColor,
      );
    }

    return Container(
      width: containerSize,
      height: containerSize,
      decoration: BoxDecoration(
        color: effectiveColor.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          iconData,
          size: iconSize,
          color: effectiveColor,
        ),
      ),
    );
  }
}

/// Available predefined sizes for [CategoryIcon].
enum CategoryIconSize {
  small,
  medium,
  large,
}
