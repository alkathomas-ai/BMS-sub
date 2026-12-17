/// Icon path data inlined by the rider artifacts (spec §5.3). 24×24 viewBox,
/// stroke icons rendered with `BmsIcon`; `bolt` and `stop` are usually drawn
/// filled via `RiderFilledIcon`. Circles from the artifacts are expressed as
/// two arcs so every icon is a single path string.
abstract final class RiderIcons {
  static const home = 'M3 11l9-7 9 7v9a1 1 0 0 1-1 1h-5v-6h-6v6H4a1 1 0 0 1-1-1z';
  static const pin =
      'M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21zM12 12a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z';
  static const pinSimple = 'M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21z';
  static const activity = 'M3 12h4l3-8 4 16 3-8h4';
  static const wallet = 'M3 7a2 2 0 0 1 2-2h13v4M3 7v10a2 2 0 0 0 2 2h15V9H5a2 2 0 0 1-2-2zM16 14h1';
  static const headset =
      'M4 14v-2a8 8 0 0 1 16 0v2M4 14a2 2 0 0 0 2 2h1v-5H6a2 2 0 0 0-2 2zM20 14a2 2 0 0 1-2 2h-1v-5h1a2 2 0 0 1 2 2zM18 16c0 2.5-2.5 4-6 4';
  static const headsetSmall =
      'M4 14v-2a8 8 0 0 1 16 0v2M4 14a2 2 0 0 0 2 2h1v-5H6a2 2 0 0 0-2 2zM20 14a2 2 0 0 1-2 2h-1v-5h1a2 2 0 0 1 2 2z';
  static const chevronLeft = 'M15 6l-6 6 6 6';
  static const chevronRight = 'M9 6l6 6-6 6';
  static const chevronDown = 'M6 9l6 6 6-6';
  static const arrowRight = 'M5 12h14M13 6l6 6-6 6';
  static const arrowDown = 'M12 4v14M6 12l6 6 6-6';
  static const arrowUp = 'M12 20V6M6 12l6-6 6 6';
  static const arrowUpThin = 'M12 19V5M6 11l6-6 6 6';
  static const bolt = 'M13 2L4 14h7l-1 8 9-12h-7z';
  static const plug = 'M7 3v5M17 3v5M5 8h14v3a7 7 0 0 1-14 0zM12 18v3';
  static const swap = 'M4 9h13l-3-3M20 15H7l3 3';
  static const bookmark = 'M6 3h12v18l-6-4-6 4z';
  static const scan =
      'M4 8V5a1 1 0 0 1 1-1h3M16 4h3a1 1 0 0 1 1 1v3M20 16v3a1 1 0 0 1-1 1h-3M8 20H5a1 1 0 0 1-1-1v-3M4 12h16';
  static const map = 'M9 4L3 6v14l6-2 6 2 6-2V4l-6 2zM9 4v14M15 6v14';
  static const navigate = 'M3 11l18-8-8 18-2-8z';
  static const qr = 'M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h2v2h-2zM18 14h2v2h-2zM14 18h2v2h-2zM18 18h2v2h-2z';
  static const keypad = 'M5 7h14v10H5zM8 12h.01M12 12h.01M16 12h.01';
  static const card = 'M3 6h18v12H3zM3 10h18M7 15h3';
  static const nfc = 'M6 8a8 8 0 0 1 0 8M10 6a12 12 0 0 1 0 12M14 4a16 16 0 0 1 0 16';
  static const bell = 'M6 8a6 6 0 1 1 12 0c0 7 3 8 3 8H3s3-1 3-8M10 20a2 2 0 0 0 4 0';
  static const phone = 'M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2';
  static const pencil = 'M4 20h4L19 9l-4-4L4 16zM14 6l4 4';
  static const logout = 'M15 4h4a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1h-4M10 16l-4-4 4-4M6 12h10';
  static const close = 'M6 6l12 12M18 6L6 18';
  static const check = 'M5 12l5 5L20 7';
  static const plus = 'M12 5v14M5 12h14';
  static const minus = 'M5 12h14';
  static const list = 'M8 6h12M8 12h12M8 18h12M4 6h.01M4 12h.01M4 18h.01';
  static const filter = 'M4 6h16M7 12h10M10 18h4';
  static const expand = 'M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5';
  static const collapse = 'M9 4v5H4M15 4v5h5M9 20v-5H4M15 20v-5h5';
  static const search = 'M4 11a7 7 0 1 0 14 0a7 7 0 1 0-14 0M20 20l-4-4';
  static const crosshair = 'M12 2v3M12 19v3M2 12h3M19 12h3M8 12a4 4 0 1 0 8 0a4 4 0 1 0-8 0';
  static const spinnerArc = 'M12 3a9 9 0 0 1 9 9';
  static const dots = 'M5 12h.01M12 12h.01M19 12h.01';
  static const road = 'M4 19h4l4-14h4l4 14M12 9v2M12 15v2';
  static const heart = 'M20.8 8.6a5 5 0 0 0-8.8-3.2 5 5 0 0 0-8.8 3.2c0 5.4 8.8 11.4 8.8 11.4s8.8-6 8.8-11.4z';
  static const thermometer = 'M12 3v11M9 18a3 3 0 1 0 6 0c0-1.3-.8-2.4-2-2.8V3';
  static const history = 'M4 12a8 8 0 1 0 3-6.2M4 4v4h4';
  static const clock = 'M12 7v5l3 2M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z';
  static const info = 'M12 11v5M12 8v.5M3 12a9 9 0 1 0 18 0a9 9 0 1 0-18 0';
  static const calendar = 'M4 7a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2v11a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2zM4 10h16M9 3v4M15 3v4';
  static const calendarAlt = 'M4 5h16v15H4zM4 10h16M9 3v4M15 3v4';
  static const batteryH = 'M3 8h16v8H3zM21 11v2M7 11v2';
  static const leaf = 'M5 21c0-9 5-15 15-16-1 10-7 15-15 16zM5 21l8-8';
  static const moon = 'M12 3a9 9 0 1 0 9 9 7 7 0 0 1-9-9z';
  static const shieldCheck = 'M12 3l7 3v5c0 5-3 8-7 10-4-2-7-5-7-10V6zM9 12l2 2 4-4';
  static const lock = 'M8 11V8a4 4 0 0 1 8 0v3M6 11h12v9H6z';
  static const unlock = 'M8 11V8a4 4 0 0 1 7.5-2M6 11h12v9H6z';
  static const alertMark = 'M12 5v9M12 19v.5';
  static const user = 'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21a8 8 0 0 1 16 0';
  static const idCard = 'M4 5h16v14H4zM8 10a2 2 0 1 0 4 0 2 2 0 0 0-4 0M7 16c1-2 5-2 6 0M15 9h3M15 13h3';
  static const scooterSmall =
      'M5 18a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM19 18a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM7 16h8l3-7h-4M14 9l-2-4h-3';
  static const scooter =
      'M2 17a3 3 0 1 0 6 0a3 3 0 1 0-6 0M16 17a3 3 0 1 0 6 0a3 3 0 1 0-6 0M5 17l4-7h6l4 7M9 10 7 6H4';
  static const door = 'M5 21V4a1 1 0 0 1 1-1h12a1 1 0 0 1 1 1v17M3 21h18M15 12h.01';
  static const wifiOff = 'M2 8a15 15 0 0 1 20 0M5 12a10 10 0 0 1 14 0M3 3l18 18';

  // Charge flow (13a → 13i).
  static const turnRight = 'M9 18V8h8M13 4l4 4-4 4';
  static const bag = 'M6 7h12l-1 13H7zM9 7a3 3 0 0 1 6 0';
  static const film = 'M4 6h16v12H4zM4 10h16M9 6v4M15 6v4';
  static const coffee = 'M5 8h11v6a5 5 0 0 1-10 0zM16 10h2a2 2 0 0 1 0 4h-2M8 3v2M11 3v2';
  static const cash = 'M3 7h18v10H3zM12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM6 10v4M18 10v4';
  static const walletAlt = 'M3 7a2 2 0 0 1 2-2h13v4M3 7v10a2 2 0 0 0 2 2h15V9H5a2 2 0 0 1-2-2zM16 14h1';
}
