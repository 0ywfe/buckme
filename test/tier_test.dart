import 'package:buckme/core/utils/money_format.dart';
import 'package:buckme/data/datasources/mock_data_sources.dart';
import 'package:buckme/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MoneyFormat', () {
    test('formats dollars the way the English game does', () {
      expect(MoneyFormat.amount(14476), r'$14,476');
      expect(MoneyFormat.amount(-228600, signed: true), r'-$228,600');
      expect(MoneyFormat.amount(171180, signed: true), r'+$171,180');
    });

    test('compact shortens round millions and thousands', () {
      expect(MoneyFormat.compact(2000000), r'$2M');
      expect(MoneyFormat.compact(15000), r'$15K');
      expect(MoneyFormat.compact(5000), r'$5K');
      expect(MoneyFormat.compact(1500000), r'$1,500,000');
    });
  });

  group('MockBankingDataSource tiers', () {
    test('starts on Standard and switches to Premium data', () async {
      final source = MockBankingDataSource(latency: Duration.zero);
      expect((await source.fetchCurrentAccount()).tier, AccountTier.standard);
      expect(await source.fetchPerks(), isEmpty);

      await source.selectTier(AccountTier.premium);
      final premium = await source.fetchCurrentAccount();
      expect(premium.tier, AccountTier.premium);
      expect(premium.balance, 61585);
      expect(premium.limit, 2000000);
      expect((await source.fetchFamilyAccount()).balance, 1000000);
      expect(await source.fetchPerks(), hasLength(3));
    });

    test('tier cycles Standard → Premium → Standard', () {
      expect(AccountTier.standard.next, AccountTier.premium);
      expect(AccountTier.premium.next, AccountTier.standard);
    });
  });
}
