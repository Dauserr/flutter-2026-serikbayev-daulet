import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:shelf/features/insights/fake_insights_repository.dart';
import 'package:shelf/features/insights/insights_model.dart';
import 'package:shelf/features/insights/insights_screen.dart';

Widget screen(InsightsModel model) {
  return ChangeNotifierProvider.value(
    value: model,
    child: const MaterialApp(home: InsightsScreen()),
  );
}

void main() {
  testWidgets('shows the insights from the joined shelf', (tester) async {
    final model = InsightsModel(FakeInsightsRepository());

    await tester.pumpWidget(screen(model));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.text('Reading insights'), findsOneWidget);
    expect(find.text('420'), findsOneWidget);
    expect(find.text('Flutter in Action'), findsOneWidget);
    expect(find.text('Clean Code'), findsOneWidget);
  });

  testWidgets('shows NoConnection and Retry', (tester) async {
    final model = InsightsModel(
      FakeInsightsRepository(
        fail: true,
        delay: const Duration(milliseconds: 10),
      ),
    );

    await tester.pumpWidget(screen(model));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump();

    expect(find.text('No connection'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump();
  });

  testWidgets('works with a large system font', (tester) async {
    final model = InsightsModel(FakeInsightsRepository());

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: MaterialApp(
          home: const InsightsScreen(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Reading insights'), findsOneWidget);
  });
}
