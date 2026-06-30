import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // IMPORTANT: Add this import
import '../../../core/constants/app_colors.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData? icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;
  final VoidCallback? onSuffixIconPressed;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final FocusNode? focusNode;
  final String? labelText;
  final String? helperText;
  final bool isRequired;
  final bool showCounter;
  final List<TextInputFormatter>? inputFormatters;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.suffixIcon,
    this.onSuffixIconPressed,
    this.onFieldSubmitted,
    this.onChanged,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.focusNode,
    this.labelText,
    this.helperText,
    this.isRequired = false,
    this.showCounter = false,
    this.inputFormatters,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _isObscured = false;
  String? _errorText;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
  }

  void _validate(String value) {
    if (widget.validator != null) {
      setState(() {
        _errorText = widget.validator!(value);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.labelText != null) ...[
          Row(
            children: [
              Text(
                widget.labelText!,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.dark,
                  letterSpacing: 0.3,
                ),
              ),
              if (widget.isRequired)
                Text(
                  ' *',
                  style: TextStyle(
                    color: Colors.red.shade600,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],

        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            boxShadow: _isFocused
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.2),
                      blurRadius: 12,
                      spreadRadius: 2,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: TextFormField(
            controller: widget.controller,
            obscureText: _isObscured,
            keyboardType: widget.keyboardType,
            enabled: widget.enabled,
            maxLines: widget.maxLines,
            minLines: widget.minLines,
            maxLength: widget.maxLength,
            textCapitalization: widget.textCapitalization,
            textInputAction: widget.textInputAction,
            focusNode: widget.focusNode,
            inputFormatters: widget.inputFormatters,
            onChanged: (value) {
              _validate(value);
              if (widget.onChanged != null) {
                widget.onChanged!(value);
              }
            },
            onFieldSubmitted: widget.onFieldSubmitted,
            onTapOutside: (event) {
              FocusScope.of(context).unfocus();
            },
            style: TextStyle(
              fontSize: 16,
              color: widget.enabled ? AppColors.dark : Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
              prefixIcon: widget.icon != null
                  ? Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        widget.icon,
                        color: _isFocused
                            ? AppColors.primary
                            : (_errorText != null
                                  ? Colors.red.shade400
                                  : Colors.grey.shade500),
                        size: 22,
                      ),
                    )
                  : null,
              suffixIcon: widget.suffixIcon != null
                  ? GestureDetector(
                      onTap: widget.onSuffixIconPressed,
                      child: widget.suffixIcon,
                    )
                  : (widget.obscureText
                        ? IconButton(
                            icon: Icon(
                              _isObscured
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: _isFocused
                                  ? AppColors.primary
                                  : Colors.grey.shade500,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _isObscured = !_isObscured;
                              });
                            },
                          )
                        : null),
              filled: true,
              fillColor: widget.enabled ? Colors.white : Colors.grey.shade50,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: _errorText != null
                      ? Colors.red.shade200
                      : Colors.grey.shade200,
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: _errorText != null
                      ? Colors.red.shade400
                      : AppColors.primary,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.red.shade300, width: 1.5),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.red.shade500, width: 2),
              ),
              errorText: _errorText,
              errorStyle: TextStyle(
                color: Colors.red.shade600,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              helperText: widget.helperText,
              helperStyle: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              counterText: widget.showCounter && widget.maxLength != null
                  ? null
                  : '',
              counterStyle: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 12,
              ),
            ),
            onTap: () {
              setState(() {
                _isFocused = true;
              });
            },
            onEditingComplete: () {
              setState(() {
                _isFocused = false;
              });
              FocusScope.of(context).nextFocus();
            },
          ),
        ),

        if (widget.helperText != null && _errorText == null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 12),
            child: Text(
              widget.helperText!,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ),
      ],
    );
  }
}

// Extension for easy creation of common text field types
extension CustomTextFieldExtensions on CustomTextField {
  static CustomTextField email({
    required TextEditingController controller,
    required String hintText,
    IconData? icon,
    ValueChanged<String>? onFieldSubmitted,
  }) {
    return CustomTextField(
      controller: controller,
      hintText: hintText,
      icon: icon ?? Icons.email_outlined,
      keyboardType: TextInputType.emailAddress,
      textCapitalization: TextCapitalization.none,
      onFieldSubmitted: onFieldSubmitted,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'البريد الإلكتروني مطلوب';
        }
        final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
        if (!emailRegex.hasMatch(value)) {
          return 'البريد الإلكتروني غير صالح';
        }
        return null;
      },
    );
  }

  static CustomTextField phone({
    required TextEditingController controller,
    required String hintText,
    IconData? icon,
    ValueChanged<String>? onFieldSubmitted,
  }) {
    return CustomTextField(
      controller: controller,
      hintText: hintText,
      icon: icon ?? Icons.phone_android_outlined,
      keyboardType: TextInputType.phone,
      onFieldSubmitted: onFieldSubmitted,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'رقم الهاتف مطلوب';
        }
        if (value.length < 10) {
          return 'رقم الهاتف غير صالح';
        }
        return null;
      },
    );
  }

  static CustomTextField password({
    required TextEditingController controller,
    required String hintText,
    IconData? icon,
    ValueChanged<String>? onFieldSubmitted,
  }) {
    return CustomTextField(
      controller: controller,
      hintText: hintText,
      icon: icon ?? Icons.lock_outline,
      obscureText: true,
      onFieldSubmitted: onFieldSubmitted,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'كلمة المرور مطلوبة';
        }
        if (value.length < 6) {
          return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
        }
        return null;
      },
    );
  }

  static CustomTextField search({
    required TextEditingController controller,
    required String hintText,
    ValueChanged<String>? onSubmitted,
  }) {
    return CustomTextField(
      controller: controller,
      hintText: hintText,
      icon: Icons.search,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.search,
      onFieldSubmitted: onSubmitted,
    );
  }
}
