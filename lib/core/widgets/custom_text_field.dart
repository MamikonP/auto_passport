import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

class CustomTextField extends StatefulWidget {
  final String? label;
  final TextStyle? labelStyle;
  final String? hintText;
  final TextStyle? hintStyle;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final AutovalidateMode? autovalidateMode;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final TextStyle? style;
  final TextAlign textAlign;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final EdgeInsetsGeometry? contentPadding;
  final Color? fillColor;
  final bool filled;
  final double borderRadius;
  final Color? borderColor;
  final InputDecoration? decoration;
  final bool readOnly;
  final bool enabled;
  final bool obscureText;
  final bool autofocus;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final bool isFormField;
  final bool? isRequired;
  final bool scrollToTopOnFocus;

  const CustomTextField({
    super.key,
    this.label,
    this.labelStyle,
    this.hintText,
    this.hintStyle,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.onChanged,
    this.onTap,
    this.onEditingComplete,
    this.onSubmitted,
    this.validator,
    this.onSaved,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.style,
    this.textAlign = TextAlign.start,
    this.inputFormatters,
    this.prefixIcon,
    this.suffixIcon,
    this.contentPadding,
    this.fillColor,
    this.filled = true,
    this.borderRadius = 10,
    this.borderColor,
    this.decoration,
    this.readOnly = false,
    this.enabled = true,
    this.obscureText = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.isFormField = true,
    this.isRequired,
    this.scrollToTopOnFocus = true,
  });

  const CustomTextField.textField({
    super.key,
    this.label,
    this.labelStyle,
    this.hintText,
    this.hintStyle,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onTap,
    this.onEditingComplete,
    this.onSubmitted,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.style,
    this.textAlign = TextAlign.start,
    this.inputFormatters,
    this.prefixIcon,
    this.suffixIcon,
    this.contentPadding,
    this.fillColor,
    this.filled = true,
    this.borderRadius = 10,
    this.borderColor,
    this.decoration,
    this.readOnly = false,
    this.enabled = true,
    this.obscureText = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.isRequired,
    this.scrollToTopOnFocus = true,
  }) : isFormField = false,
       initialValue = null,
       validator = null,
       onSaved = null,
       autovalidateMode = null;

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  static final Expando<double> _savedScrollOffsets = Expando<double>();
  FocusNode? _internalFocusNode;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant CustomTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(
        _onFocusChange,
      );
      if (widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      }
      _effectiveFocusNode.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    (widget.focusNode ?? _internalFocusNode)?.removeListener(_onFocusChange);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!widget.scrollToTopOnFocus || widget.readOnly) {
      return;
    }

    if (_effectiveFocusNode.hasFocus) {
      final scrollable = Scrollable.maybeOf(context);
      if (scrollable != null && _savedScrollOffsets[scrollable.position] == null) {
        _savedScrollOffsets[scrollable.position] = scrollable.position.pixels;
      }

      _ensureFieldAboveKeyboard();
      // Re-run once the soft keyboard finishes animating open so the field sits
      // cleanly right above the keyboard top edge.
      Future<void>.delayed(const Duration(milliseconds: 300), () {
        if (mounted && _effectiveFocusNode.hasFocus) {
          _ensureFieldAboveKeyboard();
        }
      });
    } else {
      // Wait briefly to see if focus moved to another text field; if not,
      // smoothly scroll back to the pre-keyboard scroll position.
      Future<void>.delayed(const Duration(milliseconds: 180), () {
        if (!mounted) return;
        final primaryFocus = FocusManager.instance.primaryFocus;
        final stillInInput = primaryFocus != null &&
            primaryFocus != FocusScope.of(context) &&
            primaryFocus.hasPrimaryFocus;
        if (stillInInput) return;

        final scrollable = Scrollable.maybeOf(context);
        if (scrollable == null) return;
        final saved = _savedScrollOffsets[scrollable.position];
        if (saved == null) return;
        _savedScrollOffsets[scrollable.position] = null;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !scrollable.position.hasPixels) return;
          final target = saved.clamp(
            scrollable.position.minScrollExtent,
            scrollable.position.maxScrollExtent,
          );
          scrollable.position.animateTo(
            target,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
          );
        });
      });
    }
  }

  void _ensureFieldAboveKeyboard() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final scrollable = Scrollable.maybeOf(context);
      if (scrollable == null) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.85,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    });
  }

  InputDecoration _buildDecoration() {
    if (widget.decoration != null) return widget.decoration!;

    final outlineBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      borderSide: BorderSide(color: widget.borderColor ?? AppColors.darkBorder),
    );

    return InputDecoration(
      fillColor: widget.fillColor ?? AppColors.darkSurface,
      filled: widget.filled,
      hintText: widget.hintText,
      hintStyle: widget.hintStyle ?? const TextStyle(color: AppColors.textMuted),
      prefixIcon: widget.prefixIcon,
      suffixIcon: widget.suffixIcon,
      contentPadding: widget.contentPadding,
      border: outlineBorder,
      enabledBorder: outlineBorder,
    );
  }

  Widget _buildField() {
    final effectiveStyle =
        widget.style ?? const TextStyle(color: Colors.white, fontSize: 14);
    final effectiveDecoration = _buildDecoration();
    const scrollPadding = EdgeInsets.only(top: 16, bottom: 28);

    if (widget.isFormField) {
      return TextFormField(
        controller: widget.controller,
        focusNode: _effectiveFocusNode,
        initialValue: widget.initialValue,
        onChanged: widget.onChanged,
        onTap: widget.onTap,
        onEditingComplete: widget.onEditingComplete,
        onFieldSubmitted: widget.onSubmitted,
        validator: widget.validator,
        onSaved: widget.onSaved,
        autovalidateMode: widget.autovalidateMode,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        style: effectiveStyle,
        textAlign: widget.textAlign,
        inputFormatters: widget.inputFormatters,
        readOnly: widget.readOnly,
        enabled: widget.enabled,
        obscureText: widget.obscureText,
        autofocus: widget.autofocus,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        maxLength: widget.maxLength,
        scrollPadding: scrollPadding,
        decoration: effectiveDecoration,
      );
    }

    return TextField(
      controller: widget.controller,
      focusNode: _effectiveFocusNode,
      onChanged: widget.onChanged,
      onTap: widget.onTap,
      onEditingComplete: widget.onEditingComplete,
      onSubmitted: widget.onSubmitted,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      style: effectiveStyle,
      textAlign: widget.textAlign,
      inputFormatters: widget.inputFormatters,
      readOnly: widget.readOnly,
      enabled: widget.enabled,
      obscureText: widget.obscureText,
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      scrollPadding: scrollPadding,
      decoration: effectiveDecoration,
    );
  }

  @override
  Widget build(BuildContext context) {
    final field = _buildField();

    if (widget.label == null) {
      return field;
    }

    final showRequiredMark = widget.isRequired ?? (widget.validator != null);
    final baseLabelStyle =
        widget.labelStyle ??
        const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: widget.label!,
            style: baseLabelStyle,
            children: [
              if (showRequiredMark)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        field,
      ],
    );
  }
}
