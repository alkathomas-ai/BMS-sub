import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';

/// Bay command catalogue (spec §3.5 "Controls").
enum BayCommand {
  lock('Lock out', 'Riders can’t use it', BmsIcons.lock, BmsTone.warn, CommandType.lockOut),
  hold('Hold', 'Keep for a rider', BmsIcons.clock, BmsTone.info, CommandType.hold),
  faulty('Faulty battery', 'Flag this pack', BmsIcons.battery, BmsTone.bad, CommandType.markFaultyBattery),
  pod('Pod maintenance', 'Service this pod', BmsIcons.wrench, BmsTone.warn, CommandType.podMaintenance),
  door('Open door', 'Within 200 m', BmsIcons.latch, BmsTone.ok, CommandType.openDoor),
  remote('Remote release door', 'Always available', BmsIcons.arrowUp, BmsTone.info, CommandType.remoteReleaseDoor),
  release('Release hold', 'Free it for anyone', BmsIcons.close, BmsTone.warn, CommandType.releaseHold),
  back('Return to service', '', BmsIcons.check, BmsTone.ok, CommandType.returnToService)
  ;

  const BayCommand(this.label, this.sub, this.icon, this.tone, this.type);
  final String label;
  final String sub;
  final String icon;
  final BmsTone tone;
  final CommandType type;
}

/// Bay control mode, which decides the set of controls.
enum BayMode { ready, reserved, faulted }

extension BayModeX on BayMode {
  List<BayCommand> get controls => switch (this) {
    BayMode.ready => const [
      BayCommand.lock,
      BayCommand.hold,
      BayCommand.faulty,
      BayCommand.pod,
      BayCommand.door,
      BayCommand.remote,
    ],
    BayMode.reserved => const [
      BayCommand.release,
      BayCommand.lock,
      BayCommand.hold,
      BayCommand.faulty,
      BayCommand.pod,
      BayCommand.door,
      BayCommand.remote,
    ],
    BayMode.faulted => const [BayCommand.back, BayCommand.door, BayCommand.remote],
  };
}

/// Station-level commands (Station controls sheet).
enum StationCommand {
  maintenanceOn('Put into maintenance', BmsIcons.wrench, BmsTone.warn, CommandType.maintenanceOn),
  maintenanceOff('End maintenance', BmsIcons.check, BmsTone.ok, CommandType.maintenanceOff),
  takeOffline('Take offline', BmsIcons.power, BmsTone.bad, CommandType.takeOffline),
  bringOnline('Bring online', BmsIcons.bolt, BmsTone.ok, CommandType.bringOnline)
  ;

  const StationCommand(this.label, this.icon, this.tone, this.type);
  final String label;
  final String icon;
  final BmsTone tone;
  final CommandType type;

  /// Whether the command makes sense in [mode], and the option's subline.
  (bool, String) availability(StationMode mode) => switch (this) {
    maintenanceOn =>
      mode == StationMode.online
          ? (true, 'Riders can’t swap here until you end it')
          : (false, mode == StationMode.maintenance ? 'Station is already in maintenance' : 'Station is offline'),
    maintenanceOff =>
      mode == StationMode.maintenance ? (true, 'Riders can swap here again') : (false, 'Station isn’t in maintenance'),
    takeOffline =>
      mode == StationMode.offline ? (false, 'Station is already offline') : (true, 'Stops all swaps and commands'),
    bringOnline =>
      mode == StationMode.offline ? (true, 'Reconnects swaps and commands') : (false, 'Station is already online'),
  };
}
