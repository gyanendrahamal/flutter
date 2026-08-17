import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum CustomButtonVariant {
  primary,
  secondary,
  outline,
  ghost,
  danger,
}

class CustomButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final CustomButtonVariant variant;
  final bool isDense;
  final bool isLoading;

  const CustomButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.variant = CustomButtonVariant.primary,
    this.isDense = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bgColor;
    Color fgColor;
    BorderSide borderSide = BorderSide.none;

    switch (variant) {
      case CustomButtonVariant.primary:
        bgColor = AppColors.primary;
        fgColor = Colors.white;
        break;
      case CustomButtonVariant.secondary:
        bgColor = isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt;
        fgColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
        break;
      case CustomButtonVariant.outline:
        bgColor = Colors.transparent;
        fgColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
        borderSide = BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        );
        break;
      case CustomButtonVariant.ghost:
        bgColor = Colors.transparent;
        fgColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
        break;
      case CustomButtonVariant.danger:
        bgColor = AppColors.danger;
        fgColor = Colors.white;
        break;
    }

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: borderSide,
      ),
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        borderRadius: BorderRadius.circular(8),
        hoverColor: fgColor.withAlpha(20),
        splashColor: fgColor.withAlpha(35),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isDense ? 10 : 16,
            vertical: isDense ? 6 : 10,
          ),
          child: isLoading
              ? SizedBox(
                  width: isDense ? 14 : 18,
                  height: isDense ? 14 : 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(fgColor),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: isDense ? 14 : 18, color: fgColor),
                      SizedBox(width: isDense ? 4 : 8),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: isDense ? 12 : 13,
                        fontWeight: FontWeight.w600,
                        color: fgColor,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
