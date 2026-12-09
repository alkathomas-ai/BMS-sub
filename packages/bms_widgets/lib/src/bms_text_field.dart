import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bms_icon.dart';

/// 56px input with optional leading icon, matching the artifacts' inputs
/// (16px radius, `t.surf`, 1px `t.line`).
class BmsTextField extends StatelessWidget {
  const BmsTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.icon,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.maxLines = 1,
    this.minLines,
    this.inputFormatters,
    this.showLabel = false,
    this.textInputAction,
    this.onSubmitted,
    this.enabled = true,
    this.maxLength,
    this.autofocus = false,
    this.initialValue,
  });

  /// Accessible label; shown above the field when [showLabel] is true.
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? icon;
  final TextInputType? keyboardType;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final int? maxLines;
  final int? minLines;
  final List<TextInputFormatter>? inputFormatters;
  final bool showLabel;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final int? maxLength;
  final bool autofocus;
  final String? initialValue;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final field = TextFormField(
      controller: controller,
      initialValue: initialValue,
      enabled: enabled,
      autofocus: autofocus,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction,
      onFieldSubmitted: onSubmitted,
      style: BmsType.body.copyWith(color: t.text, fontSize: 16),
      cursorColor: t.accText,
      decoration: InputDecoration(
        hintText: hint,
        counterText: '',
        semanticCounterText: '',
        labelText: showLabel ? null : label,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        labelStyle: BmsType.body.copyWith(color: t.mute),
        prefixIcon: icon == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: 16, right: 12),
                child: BmsIcon(icon!, size: 20, color: t.mute, strokeWidth: 1.9),
              ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
    if (!showLabel) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: BmsType.meta.copyWith(color: t.mute)),
        const SizedBox(height: 8),
        field,
      ],
    );
  }
}
