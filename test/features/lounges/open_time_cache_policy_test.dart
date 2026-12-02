import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:play_spot_dashboard/features/lounges/data/datasources/lounge_remote_data_source.dart';
import 'package:play_spot_dashboard/features/lounges/data/models/lounge_model.dart';
import 'package:play_spot_dashboard/features/lounges/data/repositories/lounge_cache_helper.dart';
import '../../support/mock_local_cache_service.dart';

class _Remote extends Mock implements LoungeRemoteDataSource {}

void main() {
  for (final enabled in [true, false]) {
    test(
      'list and individual cache preserve server Open Time policy $enabled',
      () async {
        final cache = MockLocalCacheService();
        final stored = <String, dynamic>{};
        when(
          () => cache.getJson(any()),
        ).thenAnswer((call) => stored[call.positionalArguments.first]);
        when(() => cache.setJson(any(), any())).thenAnswer((call) async {
          stored[call.positionalArguments[0] as String] =
              call.positionalArguments[1];
        });
        final helper = LoungeCacheHelper(cache, _Remote());
        final lounge = LoungeModel(
          id: 'branch',
          name: 'Synthetic',
          imageUrl: '',
          opensAt: '00:00',
          closesAt: '23:59',
          allowOpenTimeSessions: enabled,
          allowCashPayment: false,
          requirePrepaidFirstTime: true,
        );
        await helper.cacheLounges([lounge]);
        await helper.cacheLoungeById(lounge.id, lounge);
        for (final restored in [
          helper.getCachedLounges()!.single,
          helper.getCachedLoungeById(lounge.id)!,
        ]) {
          expect(restored.allowOpenTimeSessions, enabled);
          expect(restored.allowCashPayment, false);
          expect(restored.requirePrepaidFirstTime, true);
        }
      },
    );
  }
  test('old lossy cache is not used as authoritative policy', () {
    final cache = MockLocalCacheService();
    when(() => cache.getJson(any())).thenReturn(null);
    final helper = LoungeCacheHelper(cache, _Remote());
    expect(helper.getCachedLounges(), isNull);
    expect(helper.getCachedLoungeById('branch'), isNull);
    verifyNever(() => cache.getJson('cache_lounges_v2'));
    verifyNever(() => cache.getJson('cache_lounge_branch'));
  });
}
