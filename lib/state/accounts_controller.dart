import 'package:flutter/foundation.dart';

import '../data/models/models.dart';
import '../data/repositories/repositories.dart';

enum LoadStatus { idle, loading, ready, error }

/// Holds the accounts state shared by Home, Conto corrente, Conto per famiglie,
/// Transazioni and Quantità.
class AccountsController extends ChangeNotifier {
  AccountsController(this._repository);

  final AccountRepository _repository;

  LoadStatus status = LoadStatus.idle;
  CurrentAccount? current;
  FamilySavingsAccount? family;
  List<FamilyMember> members = const [];
  List<Transaction> transactions = const [];
  List<Contact> contacts = const [];
  List<Perk> perks = const [];
  Object? error;

  bool get isReady => status == LoadStatus.ready;
  AccountTier get tier => current?.tier ?? AccountTier.standard;

  /// Demo switch between account levels (tap the logo on Home).
  Future<void> switchTier() async {
    await _repository.selectTier(tier.next);
    status = LoadStatus.idle;
    await load();
  }

  Future<void> load() async {
    if (status == LoadStatus.loading) return;
    status = LoadStatus.loading;
    notifyListeners();
    try {
      final results = await Future.wait([
        _repository.getCurrentAccount(),
        _repository.getFamilyAccount(),
        _repository.getMembers(),
      ]);
      current = results[0] as CurrentAccount;
      family = results[1] as FamilySavingsAccount;
      members = results[2] as List<FamilyMember>;
      transactions = await _repository.getTransactions(family!.id);
      contacts = await _repository.getContacts();
      perks = await _repository.getPerks();
      status = LoadStatus.ready;
    } catch (e) {
      error = e;
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> transferToFamily(int amount) async {
    await _repository.transferToFamily(amount);
    await _refreshAccounts();
  }

  Future<void> payContact(Contact contact, int amount) async {
    await _repository.payContact(contact.id, amount);
    await _refreshAccounts();
  }

  Future<void> updateFamilyGoal(int goal) async {
    await _repository.updateFamilyGoal(goal);
    await _refreshAccounts();
  }

  Future<void> _refreshAccounts() async {
    current = await _repository.getCurrentAccount();
    family = await _repository.getFamilyAccount();
    notifyListeners();
  }
}

class ContentController extends ChangeNotifier {
  ContentController(this._repository);

  final ContentRepository _repository;

  List<FaqItem> faqs = const [];

  Future<void> load() async {
    faqs = await _repository.getFaqs();
    notifyListeners();
  }
}
