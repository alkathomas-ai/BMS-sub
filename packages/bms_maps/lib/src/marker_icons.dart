import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Draws a marker on a canvas of [size] logical pixels.
typedef BmsMarkerPainter = void Function(Canvas canvas, Size size);

/// Turns app-drawn artwork into marker icons, so each app keeps its own pin
/// design while the package handles the bitmap plumbing.
abstract final class BmsMarkerIcons {
  /// Renders [paint] at [pixelRatio] (pass `MediaQuery.devicePixelRatioOf`)
  /// and returns an icon that shows at [size] logical pixels on every device.
  static Future<BitmapDescriptor> fromPainter(
    Size size,
    BmsMarkerPainter paint, {
    required double pixelRatio,
  }) async {
    final bytes = await renderPng(size, paint, pixelRatio: pixelRatio);
    return BytesMapBitmap(bytes, imagePixelRatio: pixelRatio);
  }

  /// PNG bytes of [paint] rendered at [pixelRatio]; exposed for tests and for
  /// apps that cache icons themselves.
  static Future<Uint8List> renderPng(Size size, BmsMarkerPainter paint, {required double pixelRatio}) async {
    assert(!size.isEmpty, 'Marker size must not be empty');
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(pixelRatio);
    paint(canvas, size);
    final picture = recorder.endRecording();
    final image = await picture.toImage((size.width * pixelRatio).ceil(), (size.height * pixelRatio).ceil());
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
      picture.dispose();
    }
  }

  /// One of the platform's default pins in [hue] (0–360, see
  /// `BitmapDescriptor.hueRed` etc.).
  static BitmapDescriptor defaultPin([double hue = BitmapDescriptor.hueRed]) =>
      BitmapDescriptor.defaultMarkerWithHue(hue);
}
