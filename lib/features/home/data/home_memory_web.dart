import 'package:web/web.dart';

Future<String?> readHomeMemory(String userId) async {
  return window.localStorage.getItem('home_memory_$userId');
}

Future<void> writeHomeMemory(String userId, String json) async {
  window.localStorage.setItem('home_memory_$userId', json);
}
