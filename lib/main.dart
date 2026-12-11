import 'package:finroute_collect/bootstrap.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> main() async {
  LucideIcons.forceCompileTimeTreeShaking();
  await bootstrap();
}
