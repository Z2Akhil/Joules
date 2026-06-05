import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class NeumorphicContainer extends StatelessWidget {
  final Widget? child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final bool isPressed;
  final bool isCircle;
  final Color? color;
  final VoidCallback? onTap;

  const NeumorphicContainer({
    super.key,
    this.child,
    this.borderRadius = 16,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.isPressed = false,
    this.isCircle = false,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = color ??
        (isDark ? AppColors.darkBackground : AppColors.lightBackground);
    final shadowDark =
        isDark ? AppColors.darkShadowDark : AppColors.lightShadowDark;
    final shadowLight =
        isDark ? AppColors.darkShadowLight : AppColors.lightShadowLight;

    final radius = isCircle ? 999.0 : borderRadius;

    final decoration = BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: isPressed
          ? [
              BoxShadow(
                color: shadowDark.withValues(alpha: 0.7),
                offset: const Offset(2, 2),
                blurRadius: 5,
              ),
              BoxShadow(
                color: shadowLight.withValues(alpha: 0.9),
                offset: const Offset(-2, -2),
                blurRadius: 5,
              ),
            ]
          : [
              BoxShadow(
                color: shadowDark,
                offset: const Offset(6, 6),
                blurRadius: 14,
                spreadRadius: 1,
              ),
              BoxShadow(
                color: shadowLight,
                offset: const Offset(-6, -6),
                blurRadius: 14,
                spreadRadius: 1,
              ),
            ],
    );

    Widget container = Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding ?? const EdgeInsets.all(12),
      decoration: decoration,
      child: child,
    );

    if (onTap != null) {
      container = GestureDetector(onTap: onTap, child: container);
    }

    return container;
  }
}
