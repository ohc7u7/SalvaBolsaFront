import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app/aplicacion.dart';
import 'plataforma/movil.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized().ensureSemantics();
  if (kIsWeb) {
    usePathUrlStrategy();
  } else {
    await configurarMovil();
  }
  runApp(const Aplicacion());
}
