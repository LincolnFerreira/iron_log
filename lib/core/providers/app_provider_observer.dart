import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_log/core/debug/diag_log.dart';

/// Logs provider lifecycle in debug builds to trace state/DI during development.
base class AppProviderObserver extends ProviderObserver {
  String _name(ProviderObserverContext context) =>
      context.provider.name ?? context.provider.runtimeType.toString();

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) {
    if (!kDebugMode) return;
    DiagLog.provider('created', detail: _name(context));
  }

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    if (!kDebugMode) return;
    DiagLog.provider('disposed', detail: _name(context));
  }

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    if (!kDebugMode) return;
    DiagLog.provider('updated', detail: '${_name(context)} → $newValue');
  }
}
