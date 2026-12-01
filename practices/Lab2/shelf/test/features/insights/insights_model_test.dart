import 'package:flutter_test/flutter_test.dart';

import 'package:shelf/core/api/api_exception.dart';
import 'package:shelf/features/insights/fake_insights_repository.dart';
import 'package:shelf/features/insights/insights_model.dart';

void main() {
  test('load fills the reading insights', () async {
    final model = InsightsModel(FakeInsightsRepository());

    await model.load();

    expect(model.insights, isNotNull);
    expect(model.insights?.totalBooks, 3);
    expect(model.insights?.finished, 1);
    expect(model.error, isNull);
    expect(model.loading, isFalse);
  });

  test('NoConnection sets the insights error', () async {
    final model = InsightsModel(FakeInsightsRepository(fail: true));

    await model.load();

    expect(model.insights, isNull);
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  test('retry reloads the same repository', () async {
    final model = InsightsModel(FakeInsightsRepository());

    await model.retry();

    expect(model.insights, isNotNull);
    expect(model.error, isNull);
  });
}
