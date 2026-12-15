import 'package:flutter_riverpod/legacy.dart';

/// Filtro ativo na tela de histórico.
/// Valores: 'all', 'week', 'month'
final historyFilterProvider = StateProvider<String>((ref) => 'all');
