import 'package:web/web.dart';

const _key = 'load_idea_notice_off';

Future<bool> loadIdeaNoticeVisible() async {
  return window.localStorage.getItem(_key) == null;
}

Future<void> hideLoadIdeaNotice() async {
  window.localStorage.setItem(_key, 'off');
}
