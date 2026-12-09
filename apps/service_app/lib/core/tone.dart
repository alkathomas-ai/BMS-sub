import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/widgets.dart';

/// Tone key (`ok|warn|bad|info|mute`) → [BmsTone].
BmsTone toneOf(String key) => switch (key) {
  'ok' => BmsTone.ok,
  'warn' => BmsTone.warn,
  'bad' => BmsTone.bad,
  'info' => BmsTone.info,
  _ => BmsTone.mute,
};

/// Work-order status tone (spec §5.3).
BmsTone statusTone(WorkOrderStatus s) => toneOf(WorkOrderWorkflow.tone(s));

/// Priority colour: High `t.bad`, Medium `t.warn`, Low `t.mute`.
Color priorityColor(BmsTokens t, Priority p) => switch (p) {
  Priority.high => t.bad,
  Priority.medium => t.warn,
  Priority.low => t.mute,
};

/// SM-facing engineer status colours (ring, chip bg, chip fg).
(Color, Color, Color) availabilityColors(BmsTokens t, EngineerAvailability a) => switch (a) {
  EngineerAvailability.available => (t.hRing, t.chip, t.accText),
  EngineerAvailability.busy => (t.warn, t.warnBg, t.warn),
  EngineerAvailability.offline => (t.mute, t.surf2, t.mute),
};

/// Label colour for an engineer status (Free uses `t.accText`).
Color availabilityText(BmsTokens t, EngineerAvailability a) => availabilityColors(t, a).$3;
