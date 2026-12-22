import '../domain/entities/analytics_entities.dart';

/// Persistence-agnostic contract for XP ledger events and progression totals.
abstract interface class GamificationRepository {
  Stream<List<XpEvent>> watchXpEvents();

  Future<List<XpEvent>> getXpEvents();

  Future<void> addXpEvent(XpEvent event);

  Stream<int> watchTotalXp();
}
