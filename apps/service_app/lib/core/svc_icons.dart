import 'package:bms_models/bms_models.dart';
import 'package:bms_widgets/bms_widgets.dart';

/// Icons drawn inline in the Service artifacts that are not part of
/// [BmsIcons] (spec §8.2 "Extra inline icons").
abstract final class SvcIcons {
  static const String swap = 'M16 3l4 4-4 4M20 7H9M8 21l-4-4 4-4M4 17h11';
  static const String list = 'M8 6h12M8 12h12M8 18h12M4 6h.01M4 12h.01M4 18h.01';
  static const String search = 'M11 19a8 8 0 1 0 0-16 8 8 0 0 0 0 16zM21 21l-4.3-4.3';
  static const String grid = 'M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4zM13 13h7v7h-7z';
  static const String pinPlus = 'M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21zM12 7v5M9.5 9.5h5';
  static const String cameraPlus = 'M4 7h3l2-3h6l2 3h3v13H4zM12 10v6M9 13h6';
  static const String cameraAlt = 'M4 8h3l2-3h6l2 3h3v11H4zM12 17a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7z';
  static const String image = 'M4 5h16v14H4zM4 15l4-4 4 4 3-3 5 5';
  static const String pause = 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM10 9v6M14 9v6';
  static const String shieldPlain = 'M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z';
  static const String truckAlt =
      'M3 7h13v10H3zM16 10h4l1 3v4h-5M7 20a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM18 20a2 2 0 1 0 0-4 2 2 0 0 0 0 4z';
  static const String arrowRight = 'M5 12h14M13 6l6 6-6 6';
  static const String spinner = 'M12 3a9 9 0 0 1 9 9';

  /// Fault / root-cause title → icon (the artifacts' `F` map + `fi()` helper).
  static String fault(String title) => BmsIcons.byKey[FaultCatalog.iconFor(title)] ?? BmsIcons.wrench;
}
