import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app/aplicacion.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized().ensureSemantics();
  usePathUrlStrategy();
  runApp(const Aplicacion());
}
