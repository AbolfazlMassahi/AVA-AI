import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ava_core/ava_core.dart';
import 'app/ava_app.dart';
import 'app/ava_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final docsDir = await getApplicationDocumentsDirectory();
  final database = await AvaDatabase.open(directoryPath: docsDir.path);
  final controller = AvaAppController(database: database);
  await controller.initialize();

  runApp(AvaApp(controller: controller));
}
