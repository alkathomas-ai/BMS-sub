import 'package:bms_core/bms_core.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/di.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies(AppEnvironment.fromDefines());
  runApp(const StationManagerApp());
}
