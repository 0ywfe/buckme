import '../datasources/banking_data_source.dart';
import '../models/models.dart';

/// Repository contracts used by the state layer. The presentation layer never
/// touches data sources directly, so swapping mock → real backend only means
/// passing a different [BankingDataSource] in `AppDependencies`.
abstract interface class AccountRepository {
  Future<CurrentAccount> getCurrentAccount();
  Future<FamilySavingsAccount> getFamilyAccount();
  Future<List<FamilyMember>> getMembers();
  Future<List<Transaction>> getTransactions(String accountId);
  Future<void> transferToFamily(int amount);
  Future<List<Contact>> getContacts();
  Future<void> payContact(String contactId, int amount);
  Future<void> updateFamilyGoal(int goal);
  Future<void> selectTier(AccountTier tier);
  Future<List<Perk>> getPerks();
}

abstract interface class ContentRepository {
  Future<List<FaqItem>> getFaqs();
}

class DefaultAccountRepository implements AccountRepository {
  DefaultAccountRepository(this._source);

  final BankingDataSource _source;

  @override
  Future<CurrentAccount> getCurrentAccount() => _source.fetchCurrentAccount();

  @override
  Future<FamilySavingsAccount> getFamilyAccount() =>
      _source.fetchFamilyAccount();

  @override
  Future<List<FamilyMember>> getMembers() => _source.fetchMembers();

  @override
  Future<List<Transaction>> getTransactions(String accountId) =>
      _source.fetchTransactions(accountId: accountId);

  @override
  Future<void> transferToFamily(int amount) => _source.transferToFamily(amount);

  @override
  Future<List<Contact>> getContacts() => _source.fetchContacts();

  @override
  Future<void> payContact(String contactId, int amount) =>
      _source.payContact(contactId, amount);

  @override
  Future<void> updateFamilyGoal(int goal) => _source.updateFamilyGoal(goal);

  @override
  Future<void> selectTier(AccountTier tier) => _source.selectTier(tier);

  @override
  Future<List<Perk>> getPerks() => _source.fetchPerks();
}

class DefaultContentRepository implements ContentRepository {
  DefaultContentRepository(this._source);

  final ContentDataSource _source;

  @override
  Future<List<FaqItem>> getFaqs() => _source.fetchFaqs();
}
