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
      SavingsLevel(name: 'Bucko di un quattrino', threshold: 5000, unlocked: true),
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
      question: 'Come funzionano i limiti?',
      answer: [
        'Se raggiungi il saldo massimo, i pagamenti in arrivo rimarranno in sospeso '
            'finché sul conto non ci sarà lo spazio necessario per eseguire l\'accredito.',
        'Puoi prelevare da uno sportello automatico o trasferire soldi al tuo conto di '
            'risparmio per famiglie per liberare spazio.',
      ],
    ),
    FaqItem(
      id: 'upgrade',
      question: 'Ogni quanto sarà possibile fare un upgrade al mio conto?',
      answer: [
        'Tutti gli account BuckMe includono un conto corrente, un conto di risparmio per '
            'famiglie e l\'accesso agli sportelli automatici di tutta la Leonida.',
        'Ai nostri clienti più affezionati offriamo periodicamente degli upgrade che danno '
            'accesso a determinati vantaggi, come un limite di saldo più alto, sconti e '
            'commissioni più basse.',
      ],
    ),
    FaqItem(
      id: 'family',
      question: 'Come funziona il conto di risparmio per famiglie?',
      answer: [
        'Prepara te e la tua famiglia a un futuro migliore grazie al conto di risparmio '
            'per famiglie.',
        'Qualsiasi somma depositata in questo conto è bloccata e non può essere prelevata. '
            'Controlla il tuo conto di risparmio per famiglie per saperne di più e scopri '
            'quanto devi risparmiare per raggiungere il prossimo traguardo.',
      ],
    ),
    FaqItem(
      id: 'family-video',
      question: 'Video del conto di risparmio per famiglie',
      kind: FaqKind.video,
    ),
  ];
}
