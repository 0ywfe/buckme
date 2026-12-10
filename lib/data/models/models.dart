/// Plain immutable data models. Amounts are integer dollars, as shown in the
/// UI (no decimals anywhere in the reference screens).
library;

class FamilyMember {
  const FamilyMember({required this.id, required this.name, this.avatarAsset});

  final String id;
  final String name;

  /// Optional image path (e.g. `assets/images/avatars/jason.png`).
  final String? avatarAsset;
}

/// BuckMe account level. Standard is the early-game account; Premium is the
/// black-card account with Perks (both seen in the reference photos).
enum AccountTier {
  standard('Standard'),
  premium('Premium');

  const AccountTier(this.label);
  final String label;

  AccountTier get next =>
      AccountTier.values[(index + 1) % AccountTier.values.length];
}

class CurrentAccount {
  const CurrentAccount({
    required this.id,
    required this.balance,
    required this.limit,
    this.tier = AccountTier.standard,
  });

  final String id;
  final int balance;
  final int limit;
  final AccountTier tier;

  CurrentAccount copyWith({int? balance}) => CurrentAccount(
    id: id,
    balance: balance ?? this.balance,
    limit: limit,
    tier: tier,
  );
}

/// A Premium perk: a partner brand and its discount.
class Perk {
  const Perk({required this.brand, required this.label});

  final String brand;
  final String label;
}

class SavingsLevel {
  const SavingsLevel({
    required this.name,
    required this.threshold,
    required this.unlocked,
  });

  final String name;
  final int threshold;
  final bool unlocked;
}

class FamilySavingsAccount {
  const FamilySavingsAccount({
    required this.id,
    required this.balance,
    required this.goal,
    required this.levels,
  });

  final String id;
  final int balance;
  final int goal;
  final List<SavingsLevel> levels;

  double get progress =>
      goal == 0 ? 0 : (balance / goal).clamp(0, 1).toDouble();
  bool get goalReached => balance >= goal;

  /// The last unlocked level (shown in the pill, e.g. "Bucko di un quattrino").
  SavingsLevel get currentLevel =>
      levels.lastWhere((l) => l.unlocked, orElse: () => levels.first);

  int get missingToGoal => goalReached ? 0 : goal - balance;

  FamilySavingsAccount copyWith({int? balance, int? goal}) =>
      FamilySavingsAccount(
        id: id,
        balance: balance ?? this.balance,
        goal: goal ?? this.goal,
        levels: levels,
      );
}

/// Someone the user can pay ("Paga qualcuno").
class Contact {
  const Contact({
    required this.id,
    required this.name,
    required this.handle,
    this.member,
  });

  final String id;
  final String name;
  final String handle;

  /// Set when the contact is a family member (reuses the memoji avatar).
  final FamilyMember? member;

  FamilyMember get asMember => member ?? FamilyMember(id: id, name: name);
}

class Transaction {
  const Transaction({
    required this.id,
    required this.member,
    required this.amount,
    required this.date,
  });

  final String id;
  final FamilyMember member;

  /// Signed amount: positive = incoming.
  final int amount;
  final DateTime date;
}

enum FaqKind { article, video }

class FaqItem {
  const FaqItem({
    required this.id,
    required this.question,
    this.answer = const [],
    this.kind = FaqKind.article,
  });

  final String id;
  final String question;

  /// Answer paragraphs.
  final List<String> answer;
  final FaqKind kind;
}
