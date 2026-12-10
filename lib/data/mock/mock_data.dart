import '../models/models.dart';

/// Demo data transcribed from the reference screens.
abstract final class MockData {
  static const jason = FamilyMember(
    id: 'jason',
    name: 'Jason',
    avatarAsset: 'assets/images/avatars/jason.png',
  );
  static const lucia = FamilyMember(
    id: 'lucia',
    name: 'Lucia',
    avatarAsset: 'assets/images/avatars/lucia.png',
  );

  static const members = [jason, lucia];

  /// "Paga qualcuno": family first (suggested), then other demo contacts.
  static const contacts = [
    Contact(id: 'lucia', name: 'Lucia', handle: '@lucia', member: lucia),
    Contact(id: 'jason', name: 'Jason', handle: '@jason', member: jason),
    Contact(id: 'marco', name: 'Marco', handle: '@marco.v'),
    Contact(id: 'giulia', name: 'Giulia', handle: '@giuly'),
    Contact(id: 'sofia', name: 'Sofia', handle: '@sofia_r'),
    Contact(id: 'luca', name: 'Luca', handle: '@luca88'),
    Contact(id: 'elena', name: 'Elena', handle: '@elena.b'),
  ];

  static const suggestedContactIds = ['lucia', 'jason', 'marco', 'giulia'];

  static const currentAccount = CurrentAccount(id: 'cc-001', balance: 14476, limit: 15000);

  // Only the first level name is visible in the assets; the other three are
  // locked and their names/thresholds are unknown (see docs/02).
  static const familyAccount = FamilySavingsAccount(
    id: 'fam-001',
    balance: 5000,
    goal: 5000,
    levels: [
      SavingsLevel(name: "Buckin' Broke", threshold: 5000, unlocked: true),
      SavingsLevel(name: '', threshold: 0, unlocked: false),
      SavingsLevel(name: '', threshold: 0, unlocked: false),
      SavingsLevel(name: '', threshold: 0, unlocked: false),
    ],
  );

  /// The five visible rows of the "Transazioni" list (7814), newest first.
  static List<Transaction> get transactions {
    final now = DateTime(2026, 11, 27);
    return [
      Transaction(id: 't1', member: lucia, amount: 1450, date: now),
      Transaction(id: 't2', member: jason, amount: 2100, date: now.subtract(const Duration(days: 3))),
      Transaction(id: 't3', member: jason, amount: 1000, date: now.subtract(const Duration(days: 9))),
      Transaction(id: 't4', member: lucia, amount: 50, date: now.subtract(const Duration(days: 14))),
      Transaction(id: 't5', member: lucia, amount: 250, date: now.subtract(const Duration(days: 20))),
    ];
  }

  static const faqs = [
    FaqItem(
      id: 'limits',
      question: 'How do limits work?',
      answer: [
        'If you hit your balance limit, any incoming payments will remain pending '
            'until there is space in your account for the full deposit.',
        'You can withdraw cash at an ATM or transfer funds to your Family Savings '
            'account to free up space.',
      ],
    ),
    FaqItem(
      id: 'upgrade',
      question: 'When will my account upgrade?',
      answer: [
        'All BuckMe accounts include a checking account, a Family Savings account, '
            'and access to ATMs across Leonida.',
        'We periodically offer our loyal customers account upgrades that unlock '
            'special perks, like increased balance limits, discounts, and lower '
            'maintenance fees.',
      ],
    ),
    FaqItem(
      id: 'family',
      question: 'How does the Family Savings account work?',
      answer: [
        'Prepare you and your family for a brighter future by saving with the '
            'Family Savings account.',
        'Any deposits you make into this account are locked in and can\'t be '
            'withdrawn. Check your Family Savings account to learn more and see how '
            'much you need to save to reach your next milestone.',
      ],
    ),
    FaqItem(
      id: 'family-video',
      question: 'Family Savings Video',
      kind: FaqKind.video,
    ),
  ];
}
