import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<bool> loadIdeaNoticeVisible() async {
  final file = await _noticeFile();
  return !file.existsSync();
}

Future<void> hideLoadIdeaNotice() async {
  final file = await _noticeFile();
  await file.writeAsString('off');
}

Future<File> _noticeFile() async {
  final dir = await getApplicationSupportDirectory();
  return File('${dir.path}/load_idea_notice_off');
}
