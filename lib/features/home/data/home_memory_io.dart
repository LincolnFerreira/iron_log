import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<String?> readHomeMemory(String userId) async {
  final file = await _file(userId);
  if (!file.existsSync()) return null;
  return file.readAsString();
}

Future<void> writeHomeMemory(String userId, String json) async {
  final file = await _file(userId);
  await file.writeAsString(json);
}

Future<File> _file(String userId) async {
  final dir = await getApplicationSupportDirectory();
  final safe = userId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  return File('${dir.path}/home_memory_$safe.json');
}
