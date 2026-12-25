import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:istiqamati/features/knowledge/data/knowledge_repository.dart';
import 'package:istiqamati/features/knowledge/domain/knowledge_models.dart';

final Provider<KnowledgeRepository> knowledgeRepositoryProvider =
    Provider<KnowledgeRepository>((ref) => KnowledgeRepository());

final FutureProvider<List<AllahNameEntry>> allahNamesProvider =
    FutureProvider<List<AllahNameEntry>>((ref) {
      return ref.watch(knowledgeRepositoryProvider).loadAllahNames();
    });

final FutureProvider<List<HistoryEra>> islamicHistoryErasProvider =
    FutureProvider<List<HistoryEra>>((ref) {
      return ref.watch(knowledgeRepositoryProvider).loadHistoryEras();
    });
