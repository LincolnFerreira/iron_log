/// Configuração centralizada de todas as URLs e endpoints da API
/// Segue o Single Responsibility Principle - apenas URLs
library;

import 'package:iron_log/core/env.dart';

class ApiEndpoints {
  // Base URL (switchable via FLAVOR)
  static final String baseUrl = Env.apiBaseUrl;

  // Auth endpoints
  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String meMetrics = '/auth/me/metrics';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';

  // User endpoints
  static const String userProfile = '/user-profiles';
  static String userActiveRoutine(String routineId) =>
      '/user-profiles/active-routine/$routineId';

  // Routine endpoints
  static const String routines = '/routine';
  static String routine(String id) => '/routine/$id';
  static String routineById(String id) => '/routine/$id';
  static String routineWorkouts(String routineId) => '/routine/$routineId/workouts';
  static String routinesByUser(String userId) => '/routine/user/$userId';

  // Session endpoints
  static const String sessions = '/session';
  static String sessionById(String id) => '/session/$id';
  static String sessionsByRoutine(String routineId) =>
      '/session/routine/$routineId';
  static String removeExerciseFromSession(
    String sessionId,
    String exerciseId,
  ) => '/session/$sessionId/exercises/$exerciseId';

  // Exercise endpoints
  static const String exercises = '/exercises';
  static const String exerciseSearchPath = '/exercises/search';
  static const String exerciseBrowse = '/exercises/browse';
  static const String exerciseFindOrCreate = '/exercises/find-or-create';
  static const String exerciseCreate = '/exercises';
  static String exerciseSearch(String query, {int limit = 30}) =>
      '$exerciseSearchPath?q=$query&limit=$limit';
  static String exerciseById(String id) => '/exercises/$id';

  // Workout endpoints
  static const String workouts = '/workout';
  static const String createWorkout = '/workout';
  static String workoutById(String id) => '/workout/$id';
  static String workoutsByUser(String userId) => '/workout/user/$userId';
  static String workoutCalendar({int days = 14}) =>
      '/workout/calendar?days=$days';

  // Rest Day endpoints
  static const String restDay = '/rest-day';
  // Regra de carga por exercício (feature 018): GET e PUT no mesmo caminho.
  static const String exerciseLoadRule = '/exercise-load-rule';
  static const String exerciseLoadRuleAll = '/exercise-load-rule/all';

  // Workout history per exercise
  static String exerciseLastSets(
    String exerciseId, {
    int limit = 2,
    String? stationId,
  }) {
    final station = stationId == null || stationId.isEmpty
        ? ''
        : '&stationId=$stationId';
    return '/workout/exercise/$exerciseId/last-sets?limit=$limit$station';
  }

  // AI suggestion for an exercise
  static String exerciseSuggestion(String exerciseId, {String? stationId}) {
    final station = stationId == null || stationId.isEmpty
        ? ''
        : '&stationId=$stationId';
    return '/suggestion?exerciseId=$exerciseId$station';
  }

  static const String gyms = '/gyms';
  static String gymById(String id) => '/gyms/$id';
  static const String exerciseStations = '/exercise-stations';
  static String exerciseStationById(String id) => '/exercise-stations/$id';
}

/// Configuração de parâmetros de query padrão
class ApiQueryParams {
  static const int defaultLimit = 30;
  static const int maxLimit = 100;
  static const String defaultSort = 'createdAt';
  static const String defaultOrder = 'desc';

  static Map<String, dynamic> pagination({
    int page = 1,
    int limit = defaultLimit,
  }) => {'page': page, 'limit': limit};

  static Map<String, dynamic> search({
    required String query,
    int limit = defaultLimit,
  }) => {'q': query, 'limit': limit};
}
