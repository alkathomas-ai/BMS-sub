import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the real Urbanist faces so layout tests measure text the way devices do
/// (the default test font renders every glyph as a full em square, which makes
/// overflow checks meaningless).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  const faces = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold', 'Black'];
  for (final family in const ['packages/bms_theme/Urbanist', 'Urbanist']) {
    final loader = FontLoader(family);
    for (final face in faces) {
      loader.addFont(rootBundle.load('packages/bms_theme/assets/fonts/Urbanist-$face.ttf'));
    }
    await loader.load();
  }
  await testMain();
}
