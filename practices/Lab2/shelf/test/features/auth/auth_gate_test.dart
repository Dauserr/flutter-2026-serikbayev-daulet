import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:shelf/features/auth/auth_model.dart';
import 'package:shelf/features/auth/login_screen.dart';
import 'package:shelf/features/catalogue/catalogue_model.dart';
import 'package:shelf/features/catalogue/catalogue_screen.dart';
import 'package:shelf/features/catalogue/fake_book_repository.dart';
import 'package:shelf/features/insights/fake_insights_repository.dart';
import 'package:shelf/features/insights/insights_model.dart';
import 'package:shelf/features/settings/settings_model.dart';
import 'package:shelf/features/shelf/fake_shelf_repository.dart';
import 'package:shelf/features/shelf/shelf_model.dart';
import 'package:shelf/main.dart';

import '../../support/memory_store.dart';
import '../../support/prefs.dart';

Widget app(AuthModel auth, SettingsModel settings) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider.value(value: auth),
      ChangeNotifierProvider.value(value: CatalogueModel(FakeBookRepository())),
      ChangeNotifierProvider.value(value: ShelfModel(FakeShelfRepository())),
      ChangeNotifierProvider.value(
        value: InsightsModel(FakeInsightsRepository()),
      ),
    ],
    child: App(navigatorKey: GlobalKey<NavigatorState>()),
  );
}

void main() {
  setUp(useMemoryPrefs);

  testWidgets('a missing token opens the login screen', (tester) async {
    final settings = SettingsModel(
      memoryPrefs(),
      dark: false,
      defaultStatus: 'all',
    );
    final auth = AuthModel(MemoryStore());

    await tester.pumpWidget(app(auth, settings));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(CatalogueScreen), findsNothing);
  });

  testWidgets('a stored token opens the catalogue screen', (tester) async {
    final settings = SettingsModel(
      memoryPrefs(),
      dark: false,
      defaultStatus: 'all',
    );
    final auth = AuthModel(MemoryStore(token: 'token'), token: 'token');

    await tester.pumpWidget(app(auth, settings));

    expect(find.byType(CatalogueScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });
}
