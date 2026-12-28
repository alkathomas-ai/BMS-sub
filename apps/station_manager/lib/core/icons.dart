/// Inline icon paths used by the Station Manager artifacts that are not part
/// of the shared `BmsIcons` dictionary (spec §0.2).
abstract final class SmIcons {
  static const wifiOff = 'M2 8.8a15 15 0 0 1 20 0M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M12 20h.01M3 3l18 18';
  static const arrowRight = 'M5 12h14M13 6l6 6-6 6';
  static const sliders = 'M4 6h16M4 12h16M4 18h16M8 4v4M16 10v4M10 16v4';
  static const rupee = 'M6 3h12M6 8h12M6 3c6 0 6 10 0 10l8 8';
  static const doubleTick = 'M2 12l5 5L18 6M9 15l2 2L22 6';
  static const spinnerArc = 'M12 3a9 9 0 0 1 9 9';

  // Redesign (v2) glyphs not in BmsIcons.
  static const search = 'M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14zM21 21l-5-5';
  static const unlock = 'M7 11V7a5 5 0 0 1 9.9-1M5 11h14v10H5zM12 15v2';
  static const lockClosed = 'M7 11V7a5 5 0 0 1 10 0v4M5 11h14v10H5zM12 15v2';
  static const info = 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 11v6M12 7.5v.5';
  static const map = 'M9 4L3 6v14l6-2 6 2 6-2V4l-6 2zM9 4v14M15 6v14';
  static const clipboard =
      'M9 3h6v3H9zM9 4.5H6a1 1 0 0 0-1 1V20a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V5.5a1 1 0 0 0-1-1h-3M9 12h6M9 16h4';
  static const pause = 'M8 5v14M16 5v14';
  static const arrowDown = 'M12 5v14M5 12l7 7 7-7';
  static const arrowUp = 'M12 19V5M5 12l7-7 7 7';
  static const chevronDown = 'M6 9l6 6 6-6';
  static const chevronLeft = 'M15 6l-6 6 6 6';
  static const refresh = 'M21 12a9 9 0 1 1-3-6.7M21 4v5h-5';
  static const calendar = 'M4 6h16v15H4zM4 10h16M8 3v4M16 3v4';
  static const history = 'M12 7v5l3 2M3 12a9 9 0 1 0 3-6.7L3 8M3 3v5h5';
  static const shieldCheck = 'M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6zM9 12l2 2 4-4';
  static const package = 'M21 8l-9-5-9 5v8l9 5 9-5zM3 8l9 5 9-5M12 13v8';
  static const alertTriangle = 'M12 3l10 18H2zM12 10v4M12 17.5v.5';
  static const thermometer = 'M14 14.8V5a2 2 0 0 0-4 0v9.8a4 4 0 1 0 4 0zM12 9v7';
  static const tick = 'M5 12l5 5L20 7';
  static const callPhone = 'M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2';
  static const plugCharger = 'M9 2v6M15 2v6M6 8h12v4a6 6 0 0 1-12 0zM12 18v4';
  static const camera = 'M4 7h3l2-3h6l2 3h3v13H4zM12 17a4 4 0 1 0 0-8 4 4 0 0 0 0 8z';
  static const wrenchTool = 'M14.7 6.3a4 4 0 0 0-5.4 5.4L3 18l3 3 6.3-6.3a4 4 0 0 0 5.4-5.4l-2.5 2.5-2.4-.6-.6-2.4z';
  static const eye = 'M2.5 12S6 5 12 5s9.5 7 9.5 7-3.5 7-9.5 7-9.5-7-9.5-7zM12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6z';
  static const chat = 'M21 12a8 8 0 0 1-11.8 7L4 20l1.1-4.6A8 8 0 1 1 21 12z';
  static const clock = 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 7v5l3 2';
}
