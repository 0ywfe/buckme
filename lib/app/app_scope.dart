import 'package:flutter/widgets.dart';

import '../data/datasources/banking_data_source.dart';
import '../data/datasources/mock_data_sources.dart';
import '../data/repositories/repositories.dart';
import '../state/accounts_controller.dart';

/// Composition root. This is the only place that decides which concrete data
/// sources are used: replace the mock sources with REST/Firebase/Supabase
/// implementations here and nothing else changes.
class AppDependencies {
  AppDependencies({BankingDataSource? banking, ContentDataSource? content})
    : accountRepository = DefaultAccountRepository(
        banking ?? MockBankingDataSource(),
      ),
      contentRepository = DefaultContentRepository(
        content ?? MockContentDataSource(),
      ) {
    accounts = AccountsController(accountRepository);
    this.content = ContentController(contentRepository);
  }

  final AccountRepository accountRepository;
  final ContentRepository contentRepository;
  late final AccountsController accounts;
  late final ContentController content;

  Future<void> warmUp() => Future.wait([accounts.load(), content.load()]);

  void dispose() {
    accounts.dispose();
    content.dispose();
  }
}

/// Exposes [AppDependencies] to the widget tree.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.dependencies, required super.child});

  final AppDependencies dependencies;

  static AppDependencies of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in context');
    return scope!.dependencies;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      dependencies != oldWidget.dependencies;
}
