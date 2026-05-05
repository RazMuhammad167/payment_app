import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/utils/app_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final bootstrap = await AppBootstrap.initialize();
  runApp(PaymentApp(bootstrap: bootstrap));
}
