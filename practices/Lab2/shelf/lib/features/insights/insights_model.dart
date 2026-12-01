import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'insights_repository.dart';
import 'reading_insights.dart';

class InsightsModel extends ChangeNotifier {
  InsightsModel(this._repo);

  final InsightsRepository _repo;

  ReadingInsights? insights;
  ApiException? error;
  bool loading = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      insights = await _repo.load();
    } on ApiException catch (failure) {
      insights = null;
      error = failure;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> retry() => load();
}
