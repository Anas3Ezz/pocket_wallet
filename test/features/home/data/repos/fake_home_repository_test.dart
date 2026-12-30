import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/home/data/repos/fake_home_repository.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';

void main() {
  Future<List<Transaction>> page({required int offset, int limit = 20}) async {
    final result = await FakeHomeRepository().getTransactions(
      offset: offset,
      limit: limit,
    );
    return (result as ApiSuccess<List<Transaction>>).data;
  }

  group('FakeHomeRepository getTransactions', () {
    test('returns transactions newest first', () async {
      final dates = [for (final t in await page(offset: 0)) t.createdAt];

      expect(dates, [...dates]..sort((a, b) => b.compareTo(a)));
    });

    test('returns no more than the limit', () async {
      expect(await page(offset: 0, limit: 5), hasLength(5));
    });

    test('returns every transaction once across the pages', () async {
      final ids = {
        for (final offset in [0, 20, 40])
          for (final t in await page(offset: offset)) t.id,
      };

      expect(ids, hasLength(50));
    });

    test('returns a short last page', () async {
      expect(await page(offset: 40), hasLength(10));
    });

    test('returns nothing past the end', () async {
      expect(await page(offset: 50), isEmpty);
    });
  });
}
