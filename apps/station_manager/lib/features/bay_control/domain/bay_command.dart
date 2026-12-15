import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';

/// Bay command catalogue (spec §3.5 "Controls"). The Station Manager never
/// opens a bay door (brief §4): the engineer does that from the Service app.
enum BayCommand {
  lock('Lock bay', 'Stop riders taking this pack', BmsIcons.lock, BmsTone.warn, CommandType.lockOut),
  hold('Hold', 'Keep for a rider', BmsIcons.clock, BmsTone.info, CommandType.hold),
  faulty('Faulty battery', 'Flag this pack', BmsIcons.battery, BmsTone.bad, CommandType.markFaultyBattery),
  pod('Pod maintenance', 'Service this pod', BmsIcons.wrench, BmsTone.warn, CommandType.podMaintenance),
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
