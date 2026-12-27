import 'package:astralis_cosmos/domain/models/explorer_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ExplorerProgress advances rank, streak, and round-trips JSON', () {
    final day1 = DateTime.utc(2026, 12, 27);
    var p = ExplorerProgress.initial(nowUtc: day1);
    expect(p.rankTitle, 'Observador');
    expect(p.streakDays, 1);

    p = p.registerDailyVisit(DateTime.utc(2026, 12, 28));
    expect(p.streakDays, 2);

    p = p.copyWith(xp: 180, discoveredIds: {'ton_618'}, favoriteIds: {'jwst'});
    expect(p.rankTitle, 'Astrofísico');

    final restored = ExplorerProgress.fromJson(p.toJson());
    expect(restored.xp, 180);
    expect(restored.streakDays, 2);
    expect(restored.discoveredIds, {'ton_618'});
    expect(restored.favoriteIds, {'jwst'});
  });
}
