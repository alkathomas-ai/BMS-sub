// Geometry ported 1:1 from design/artifacts/rider_app/StationsLight.dc.html
// (390×476 design space, stylised Ernakulam map).
const kWaterPath = 'M0 0 L48 0 C40 60 56 110 44 170 C34 230 58 290 46 350 C38 410 52 450 46 476 L0 476 Z';
const kParkPath = 'M340 400 l40 -6 l4 50 l-40 4z';
const kBlocks = <List<double>>[
  [132, 206, 14, 20, 2],
  [132, 232, 14, 16, 2],
  [156, 210, 16, 40, 2],
  [186, 204, 10, 22, 2],
  [186, 230, 10, 20, 2],
  [132, 266, 14, 18, 2],
  [156, 266, 16, 16, 2],
  [186, 262, 14, 20, 2],
  [208, 262, 14, 20, 2],
  [132, 296, 14, 16, 2],
  [156, 292, 16, 18, 2],
  [186, 290, 14, 20, 2],
  [208, 292, 16, 18, 2],
  [132, 326, 14, 12, 2],
  [156, 322, 16, 12, 2],
  [186, 322, 14, 12, 2],
  [208, 320, 18, 14, 2],
  [132, 348, 14, 20, 2],
  [156, 344, 16, 16, 2],
  [208, 344, 18, 16, 2],
  [268, 306, 30, 24, 2],
  [268, 340, 30, 18, 2],
  [132, 376, 14, 16, 2],
  [156, 370, 40, 18, 2],
  [208, 370, 18, 18, 2],
  [268, 368, 40, 20, 2],
  [132, 400, 60, 14, 2],
  [208, 398, 20, 16, 2],
  [268, 398, 40, 18, 2],
  [66, 236, 50, 20, 2],
  [66, 268, 50, 20, 2],
  [130, 166, 26, 22, 2],
  [176, 162, 40, 20, 2],
  [232, 160, 30, 18, 2],
  [270, 160, 28, 20, 2],
  [176, 100, 40, 30, 2],
  [230, 96, 24, 30, 2],
  [130, 96, 30, 24, 2],
  [338, 208, 40, 16, 2],
  [338, 272, 40, 40, 2],
  [338, 346, 40, 40, 2],
];
const kParks = <List<double>>[
  [62, 296, 24, 40, 5],
  [250, 70, 40, 30, 5],
];
const kRoadCase = <(String, double)>[
  ('M150 476 L148 262 L150 200', 5),
  ('M180 476 L176 240 L182 198', 5),
  ('M60 262 L300 254', 5),
  ('M54 322 L304 312', 5),
  ('M60 372 L308 362', 5),
  ('M120 124 L150 200', 5),
  ('M240 196 L262 300 L304 300', 5),
  ('M54 150 L56 380', 5),
  ('M126 210 L128 470', 5),
  ('M200 200 L204 470', 5),
  ('M260 300 L264 470', 5),
  ('M60 292 L300 284', 5),
  ('M60 344 L306 336', 5),
  ('M60 400 L312 392', 5),
  ('M60 450 L316 444', 5),
  ('M60 230 L200 222', 5),
  ('M120 160 L300 156', 5),
  ('M160 0 L170 120', 5),
  ('M220 0 L226 130', 5),
  ('M260 60 L380 60', 5),
  ('M330 200 L390 230', 5),
  ('M330 260 L390 250', 5),
  ('M332 330 L390 340', 5),
  ('M70 100 L150 90', 5),
  ('M66 60 L140 40', 5),
  ('M240 230 L300 226', 5),
  ('M390 300 C360 330 336 370 318 420', 9),
  ('M120 432 L318 420 L390 414', 9),
  ('M210 190 C214 260 222 320 230 380 L236 476', 9),
  ('M318 140 L200 146 L118 136', 9),
  ('M50 205 L140 196 L210 190 L270 184 L304 196 L390 186', 9),
  ('M92 476 L98 300 L104 160 L112 60 L118 0', 9),
  ('M328 0 L318 140 C306 190 302 240 304 300 C306 360 312 400 318 420 L324 476', 12),
];
const kRoadFill = <(String, double)>[
  ('M150 476 L148 262 L150 200', 3.6),
  ('M180 476 L176 240 L182 198', 3.6),
  ('M60 262 L300 254', 3.6),
  ('M54 322 L304 312', 3.6),
  ('M60 372 L308 362', 3.6),
  ('M120 124 L150 200', 3.6),
  ('M240 196 L262 300 L304 300', 3.6),
  ('M54 150 L56 380', 3.6),
  ('M126 210 L128 470', 3.6),
  ('M200 200 L204 470', 3.6),
  ('M260 300 L264 470', 3.6),
  ('M60 292 L300 284', 3.6),
  ('M60 344 L306 336', 3.6),
  ('M60 400 L312 392', 3.6),
  ('M60 450 L316 444', 3.6),
  ('M60 230 L200 222', 3.6),
  ('M120 160 L300 156', 3.6),
  ('M160 0 L170 120', 3.6),
  ('M220 0 L226 130', 3.6),
  ('M260 60 L380 60', 3.6),
  ('M330 200 L390 230', 3.6),
  ('M330 260 L390 250', 3.6),
  ('M332 330 L390 340', 3.6),
  ('M70 100 L150 90', 3.6),
  ('M66 60 L140 40', 3.6),
  ('M240 230 L300 226', 3.6),
  ('M390 300 C360 330 336 370 318 420', 7.5),
  ('M120 432 L318 420 L390 414', 7.5),
  ('M210 190 C214 260 222 320 230 380 L236 476', 7.5),
  ('M318 140 L200 146 L118 136', 7.5),
  ('M50 205 L140 196 L210 190 L270 184 L304 196 L390 186', 7.5),
  ('M92 476 L98 300 L104 160 L112 60 L118 0', 7.5),
  ('M328 0 L318 140 C306 190 302 240 304 300 C306 360 312 400 318 420 L324 476', 10),
];

/// Map-coloured ellipse (lake inlet) and park ellipse: (cx, cy, rx, ry).
const kInlet = <double>[18, 150, 12, 30];
const kParkEllipse = <double>[238, 232, 20, 14];

/// Route from the rider to the recommended station.
const kRoute = <List<double>>[
  [150, 262],
  [170, 258],
  [174, 230],
  [182, 198],
  [210, 190],
];

const kUser = <double>[150, 262];
const kEta = <double>[186, 236];

enum MapLabelKind { metro, area, road, water, poi }

class MapLabel {
  const MapLabel(this.text, this.x, this.y, this.kind, {this.rotate = 0, this.anchor = 0});
  final String text;
  final double x;
  final double y;
  final MapLabelKind kind;

  /// Degrees, around (x, y).
  final double rotate;

  /// -1 = end, 0 = middle, 1 = start.
  final int anchor;
}

/// Metro marker centres.
const kMetro = <List<double>>[
  [316, 120],
  [304, 176],
  [214, 196],
  [120, 250],
  [100, 330],
];

const kLabels = <MapLabel>[
  MapLabel('Edapally', 306, 123.5, MapLabelKind.metro, anchor: -1),
  MapLabel('Palarivattom', 312, 179.5, MapLabelKind.metro, anchor: 1),
  MapLabel('Kaloor', 204, 199.5, MapLabelKind.metro, anchor: -1),
  MapLabel('Town Hall', 130, 253.5, MapLabelKind.metro, anchor: 1),
  MapLabel('M.G. Road', 110, 333.5, MapLabelKind.metro, anchor: 1),
  MapLabel('Edappally', 250, 124, MapLabelKind.area),
  MapLabel('Ernakulam North', 160, 180, MapLabelKind.area),
  MapLabel('Kadavanthra', 266, 352, MapLabelKind.area),
  MapLabel('Ernakulam South', 170, 412, MapLabelKind.area),
  MapLabel('Vyttila', 356, 456, MapLabelKind.area),
  MapLabel('Vembanad Lake', 24, 330, MapLabelKind.water, rotate: -90),
  MapLabel('M.G. Road', 88, 410, MapLabelKind.road, rotate: -86),
  MapLabel('Marine Drive', 62, 250, MapLabelKind.road, rotate: -90),
  MapLabel('Banerji Rd', 150, 191, MapLabelKind.road, rotate: -5),
  MapLabel('NH 66', 312, 290, MapLabelKind.road, rotate: 90),
  MapLabel('Kaloor–Kadavanthra Rd', 226, 300, MapLabelKind.road, rotate: 80),
  MapLabel('S.A. Road', 220, 414, MapLabelKind.road, rotate: -3),
  MapLabel('JLN Stadium', 238, 256, MapLabelKind.poi),
  MapLabel('Rajendra Maidan', 74, 350, MapLabelKind.poi),
  MapLabel('Changampuzha Park', 270, 64, MapLabelKind.poi),
];
