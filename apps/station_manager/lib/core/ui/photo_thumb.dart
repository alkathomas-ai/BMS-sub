import 'package:flutter/material.dart';

/// Stand-in thumbnail for an attached photo (the artifacts draw a stylised
/// cabinet / fan). Real photos will render from their URL once uploads exist.
class SmPhotoThumb extends StatelessWidget {
  const SmPhotoThumb({super.key, this.width = 160, this.height = 106, this.radius = 12, this.label = 'Photo'});
  final double width;
  final double height;
  final double radius;
  final String label;

  static const _bg = Color(0xFF2A2F37);
  static const _panel = Color(0xFF3A414C);
  static const _light = Color(0xFFC9CED3);
  static const _red = Color(0xFFFF7A6B);
  static const _lime = Color(0xFFC8F560);

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        color: _bg,
        child: Stack(
          children: [
            Positioned(
              left: width * 0.18,
              top: height * 0.12,
              right: width * 0.18,
              bottom: height * 0.12,
              child: Container(
                decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(6)),
              ),
            ),
            Positioned(
              left: width * 0.32,
              top: height * 0.24,
              child: Container(
                width: height * 0.42,
                height: height * 0.42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _light, width: 3),
                ),
                child: const Center(child: Icon(Icons.close_rounded, size: 18, color: _light)),
              ),
            ),
            Positioned(
              right: width * 0.26,
              top: height * 0.3,
              child: Container(width: 8, height: height * 0.3, color: _red),
            ),
            Positioned(
              left: width * 0.18,
              right: width * 0.18,
              bottom: height * 0.12,
              child: Container(height: 4, color: _lime),
            ),
          ],
        ),
      ),
    ),
  );
}
