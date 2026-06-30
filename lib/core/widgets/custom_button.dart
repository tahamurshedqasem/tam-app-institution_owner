import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed; // ✅ تغيير إلى nullable
  final IconData? icon;
  final bool isLoading;
  final bool isEnabled;
  final Color? backgroundColor;
  final Color? textColor;
  final double borderRadius;
  final double height;
  final double fontSize;
  final EdgeInsets padding;
  final MainAxisAlignment mainAxisAlignment;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed, // ✅ أصبح optional
    this.icon,
    this.isLoading = false,
    this.isEnabled = true,
    this.backgroundColor,
    this.textColor,
    this.borderRadius = 16,
    this.height = 52,
    this.fontSize = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
    this.mainAxisAlignment = MainAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // ✅ تحديد ما إذا كان الزر مفعلاً
    final bool isButtonEnabled = isEnabled && !isLoading && onPressed != null;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isButtonEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.primary,
          foregroundColor: textColor ?? Colors.white,
          disabledBackgroundColor: (backgroundColor ?? AppColors.primary)
              .withOpacity(0.6),
          elevation: 0,
          shadowColor: AppColors.primary.withOpacity(0.3),
          padding: padding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: isLoading
              ? SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      textColor ?? Colors.white,
                    ),
                  ),
                )
              : Row(
                  mainAxisAlignment: mainAxisAlignment,
                  children: [
                    if (icon != null) ...[
                      Icon(
                        icon,
                        size: fontSize + 2,
                        color: textColor ?? Colors.white,
                      ),
                      const SizedBox(width: 12),
                    ],
                    Text(
                      text,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                        color: textColor ?? Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// Extension for different button variants
extension CustomButtonVariants on CustomButton {
  static CustomButton primary({
    required String text,
    VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isEnabled = true,
  }) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      isEnabled: isEnabled,
      backgroundColor: AppColors.primary,
      textColor: Colors.white,
    );
  }

  static CustomButton secondary({
    required String text,
    VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isEnabled = true,
  }) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      isEnabled: isEnabled,
      backgroundColor: Colors.white,
      textColor: AppColors.primary,
    );
  }

  static CustomButton outline({
    required String text,
    VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isEnabled = true,
  }) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      isEnabled: isEnabled,
      backgroundColor: Colors.transparent,
      textColor: AppColors.primary,
    );
  }

  static CustomButton danger({
    required String text,
    VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isEnabled = true,
  }) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      isEnabled: isEnabled,
      backgroundColor: Colors.red,
      textColor: Colors.white,
    );
  }
}
