import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 4-box OTP entry (68h, radius 18, 2px accent border once filled) backed
/// by one hidden text field so paste and SMS autofill keep working.
class OtpBoxes extends StatefulWidget {
  const OtpBoxes({super.key, required this.length, required this.onCompleted, this.error = false, this.enabled = true});
  final int length;
  final ValueChanged<String> onCompleted;
  final bool error;
  final bool enabled;

  @override
  State<OtpBoxes> createState() => OtpBoxesState();
}

class OtpBoxesState extends State<OtpBoxes> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  /// Clears the code (after a wrong attempt).
  void clear() => setState(_controller.clear);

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
      label: 'One-time code',
      textField: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _focus.requestFocus,
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: TextField(
                  key: const Key('otp-input'),
                  controller: _controller,
                  focusNode: _focus,
                  autofocus: true,
                  enabled: widget.enabled,
                  showCursor: false,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  onChanged: (v) {
                    setState(() {});
                    if (v.length == widget.length) widget.onCompleted(v);
                  },
                ),
              ),
            ),
            IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  spacing: 12,
                  children: [
                    for (var i = 0; i < widget.length; i++)
                      Expanded(
                        child: AnimatedContainer(
                          duration: BmsMotion.fast,
                          height: 68,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: t.surf,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: widget.error ? t.bad : (i < code.length || i == code.length ? t.accText : t.line),
                              width: widget.error || i <= code.length ? 2 : 1,
                            ),
                          ),
                          child: Text(
                            i < code.length ? code[i] : '',
                            style: BmsType.title.copyWith(fontSize: 30, color: t.text, letterSpacing: 0),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
