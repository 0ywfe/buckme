import '../mock/mock_data.dart';
import '../models/models.dart';
import 'banking_data_source.dart';

/// In-memory implementation with a small artificial latency so loading
/// states behave like a real network source.
class MockBankingDataSource implements BankingDataSource {
  MockBankingDataSource({
    this.latency = const Duration(milliseconds: 250),
    AccountTier tier = AccountTier.standard,
  }) {
    _load(tier);
  }

  final Duration latency;

  late CurrentAccount _current;
  late FamilySavingsAccount _family;
  late List<Transaction> _transactions;

  void _load(AccountTier tier) {
    _current = MockData.currentAccountFor(tier);
    _family = MockData.familyAccountFor(tier);
    _transactions = MockData.transactionsFor(tier);
  }

  @override
  Future<void> selectTier(AccountTier tier) async {
    await Future.delayed(latency);
    _load(tier);
  }

  @override
  Future<List<Perk>> fetchPerks() => _delay(
    _current.tier == AccountTier.premium
        ? MockData.premiumPerks
        : const <Perk>[],
  );

  Future<T> _delay<T>(T value) => Future.delayed(latency, () => value);

  @override
  Future<CurrentAccount> fetchCurrentAccount() => _delay(_current);

  @override
  Future<FamilySavingsAccount> fetchFamilyAccount() => _delay(_family);

  @override
  Future<List<FamilyMember>> fetchMembers() => _delay(MockData.members);

  @override
  Future<List<Transaction>> fetchTransactions({required String accountId}) =>
      _delay(List.unmodifiable(_transactions));

  @override
  Future<List<Contact>> fetchContacts() => _delay(MockData.contacts);

  @override
  Future<void> payContact(String contactId, int amount) async {
    await Future.delayed(latency * 3); // feels like a real payment
    _checkAmount(amount);
    _current = _current.copyWith(balance: _current.balance - amount);
  }

  @override
  Future<void> updateFamilyGoal(int goal) async {
    await Future.delayed(latency);
    if (goal <= 0) throw ArgumentError.value(goal, 'goal', 'Invalid goal');
    _family = _family.copyWith(goal: goal);
  }

  void _checkAmount(int amount) {
    if (amount <= 0 || amount > _current.balance) {
      throw ArgumentError.value(amount, 'amount', 'Invalid amount');
    }
  }

  @override
  Future<void> transferToFamily(int amount) async {
    await Future.delayed(latency * 3);
    _checkAmount(amount);
    _current = _current.copyWith(balance: _current.balance - amount);
    _family = _family.copyWith(balance: _family.balance + amount);
  }
}

class MockContentDataSource implements ContentDataSource {
  @override
  Future<List<FaqItem>> fetchFaqs() async => MockData.faqs;
}
