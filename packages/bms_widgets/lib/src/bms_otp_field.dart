import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// N-box OTP input backed by a single hidden TextField (keeps IME & paste working).
class BmsOtpField extends StatefulWidget {
  const BmsOtpField({
    super.key,
    this.length = 6,
    this.onCompleted,
    this.onChanged,
    this.error = false,
    this.autofocus = true,
  });

  final int length;
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;
  final bool error;
  final bool autofocus;

  @override
  State<BmsOtpField> createState() => _BmsOtpFieldState();
}

class _BmsOtpFieldState extends State<BmsOtpField> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final code = _controller.text;
    return Semantics(
      label: 'One-time code, ${widget.length} digits',
      textField: true,
      child: GestureDetector(
        onTap: _focus.requestFocus,
        child: Stack(
          children: [
            Opacity(
              opacity: 0,
              child: SizedBox(
                height: 1,
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  autofocus: widget.autofocus,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  onChanged: (v) {
                    setState(() {});
                    widget.onChanged?.call(v);
                    if (v.length == widget.length) widget.onCompleted?.call(v);
                  },
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < widget.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: AnimatedContainer(
                      duration: BmsMotion.fast,
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: t.surf,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: widget.error ? t.bad : (i == code.length && _focus.hasFocus ? t.accLine : t.line),
                          width: i == code.length || widget.error ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        i < code.length ? code[i] : '',
                        style: BmsType.headline.copyWith(fontSize: 22, color: t.text),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
