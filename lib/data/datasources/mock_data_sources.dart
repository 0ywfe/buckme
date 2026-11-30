import '../mock/mock_data.dart';
import '../models/models.dart';
import 'banking_data_source.dart';

/// In-memory implementation with a small artificial latency so loading
/// states behave like a real network source.
class MockBankingDataSource implements BankingDataSource {
  MockBankingDataSource({this.latency = const Duration(milliseconds: 250)});

  final Duration latency;

  CurrentAccount _current = MockData.currentAccount;
  FamilySavingsAccount _family = MockData.familyAccount;
  final List<Transaction> _transactions = MockData.transactions;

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
    if (goal <= 0) throw ArgumentError.value(goal, 'goal', 'Obiettivo non valido');
    _family = _family.copyWith(goal: goal);
  }

  void _checkAmount(int amount) {
    if (amount <= 0 || amount > _current.balance) {
      throw ArgumentError.value(amount, 'amount', 'Importo non valido');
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
