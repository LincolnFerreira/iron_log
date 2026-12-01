import 'package:iron_log/features/workout_day/domain/entities/workout_draft.dart';

abstract class WorkoutDraftRepository {
  Future<WorkoutDraft?> getActiveInProgress(String userId);

  Future<List<WorkoutDraft>> listPendingUpload(String userId);

  Future<WorkoutDraft?> getById(String draftId);

  Future<void> saveInProgress(WorkoutDraft draft);

  /// Persists one creation key on the draft and returns it for the first POST.
  Future<String?> ensureCreateMutationId(String draftId);

  Future<void> markPendingUpload({
    required String draftId,
    required Map<String, dynamic> apiPayload,
    String? serverWorkoutId,
    required PendingOperation operation,
    DateTime? endedAt,
    DraftUploadError? error,
  });

  Future<void> deleteAfterSuccessfulUpload(String draftId);

  Future<void> recordUploadFailure(String draftId, DraftUploadError error);
}
