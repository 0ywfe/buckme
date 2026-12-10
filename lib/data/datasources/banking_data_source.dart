import '../models/models.dart';

/// Raw access to banking data. Implementations: [MockBankingDataSource] today;
/// a REST / Firebase / Supabase source later, with the same contract.
abstract interface class BankingDataSource {
  Future<CurrentAccount> fetchCurrentAccount();
  Future<FamilySavingsAccount> fetchFamilyAccount();
  Future<List<FamilyMember>> fetchMembers();
  Future<List<Transaction>> fetchTransactions({required String accountId});

  Future<List<Contact>> fetchContacts();

  /// Moves [amount] from the current account to the family savings account.
  Future<void> transferToFamily(int amount);

  /// Pays [amount] from the current account to [contactId].
  Future<void> payContact(String contactId, int amount);

  Future<void> updateFamilyGoal(int goal);

  /// Switches the account level (demo: loads that level's data set).
  Future<void> selectTier(AccountTier tier);

  Future<List<Perk>> fetchPerks();
}

abstract interface class ContentDataSource {
  Future<List<FaqItem>> fetchFaqs();
}
