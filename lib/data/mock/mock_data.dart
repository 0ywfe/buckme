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

  static const currentAccount = CurrentAccount(
    id: 'cc-001',
    balance: 14476,
    limit: 15000,
  );

  /// Premium (operator's own photos, 5 Dec 2026): black card, $2M limit.
  static const premiumCurrentAccount = CurrentAccount(
    id: 'cc-001',
    balance: 61585,
    limit: 2000000,
    tier: AccountTier.premium,
  );

  static CurrentAccount currentAccountFor(AccountTier tier) => switch (tier) {
    AccountTier.standard => currentAccount,
    AccountTier.premium => premiumCurrentAccount,
  };

  static FamilySavingsAccount familyAccountFor(AccountTier tier) =>
      switch (tier) {
        AccountTier.standard => familyAccount,
        AccountTier.premium => premiumFamilyAccount,
      };

  static List<Transaction> transactionsFor(AccountTier tier) => switch (tier) {
    AccountTier.standard => transactions,
    AccountTier.premium => premiumTransactions,
  };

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

  /// Premium Family Savings: $1,000,000 saved, next goal $2M ("$1,000,000 to
  /// next goal"). Tier names as the guides list them; the $500K name is not
  /// shown in any source, so it stays blank.
  static const premiumFamilyAccount = FamilySavingsAccount(
    id: 'fam-001',
    balance: 1000000,
    goal: 2000000,
    levels: [
      SavingsLevel(name: "Buckin' Broke", threshold: 5000, unlocked: true),
      SavingsLevel(name: 'Bucked Dry', threshold: 100000, unlocked: true),
      SavingsLevel(name: '', threshold: 500000, unlocked: true),
      SavingsLevel(name: "Buckin' Set", threshold: 1000000, unlocked: true),
      SavingsLevel(name: 'Rich as Buck', threshold: 2000000, unlocked: false),
    ],
  );

  static const yHotel = FamilyMember(id: 'y-hotel', name: 'Y Hotel');
  static const yasmani = FamilyMember(id: 'yasmani', name: 'Yasmani');

  /// The four fully visible Premium transactions (photo IMG_2481), newest first.
  static List<Transaction> get premiumTransactions {
    final now = DateTime(2026, 12, 5);
    return [
      Transaction(id: 'p1', member: yHotel, amount: -10, date: now),
      Transaction(id: 'p2', member: jason, amount: -228600, date: now),
      Transaction(id: 'p3', member: yasmani, amount: -10000, date: now),
      Transaction(id: 'p4', member: yasmani, amount: 171180, date: now),
    ];
  }

  /// Premium perks (photos IMG_2407, IMG_2408).
  static const premiumPerks = [
    Perk(brand: 'RydeMe', label: '20% off all RydeMe journeys'),
    Perk(brand: 'Vice City Real Estate', label: '20% off garage purchases'),
    Perk(brand: 'Vice Vinyl', label: '10% off liveries'),
  ];

  /// The five visible rows of the "Transazioni" list (7814), newest first.
  static List<Transaction> get transactions {
    final now = DateTime(2026, 11, 27);
    return [
      Transaction(id: 't1', member: lucia, amount: 1450, date: now),
      Transaction(
        id: 't2',
        member: jason,
        amount: 2100,
        date: now.subtract(const Duration(days: 3)),
      ),
      Transaction(
        id: 't3',
        member: jason,
        amount: 1000,
        date: now.subtract(const Duration(days: 9)),
      ),
      Transaction(
        id: 't4',
        member: lucia,
        amount: 50,
        date: now.subtract(const Duration(days: 14)),
      ),
      Transaction(
        id: 't5',
        member: lucia,
        amount: 250,
        date: now.subtract(const Duration(days: 20)),
      ),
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
