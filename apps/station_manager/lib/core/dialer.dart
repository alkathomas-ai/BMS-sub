import 'package:flutter/services.dart';

/// Starts a phone call. The default implementation copies the number to the
/// clipboard, because no URL-launcher plugin is part of the workspace yet; a
/// `url_launcher`-backed implementation can replace it without touching screens.
abstract interface class PhoneDialer {
  /// Returns a short message for the UI (e.g. a toast).
  Future<String> call(String phone, {required String name});
}

class ClipboardPhoneDialer implements PhoneDialer {
  const ClipboardPhoneDialer();

  @override
  Future<String> call(String phone, {required String name}) async {
    await Clipboard.setData(ClipboardData(text: phone));
    return '$name’s number copied · $phone';
  }
}
