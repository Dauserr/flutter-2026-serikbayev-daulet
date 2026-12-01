import '../../core/api/api_exception.dart';
import '../catalogue/fake_book_repository.dart';
import '../shelf/shelf_entry.dart';
import 'insights_repository.dart';
import 'reading_insights.dart';

class FakeInsightsRepository implements InsightsRepository {
  FakeInsightsRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;

  static final insights = ReadingInsights.join(
    entries: [
      ShelfEntry(
        id: '1',
        bookKey: '/works/OL1W',
        title: 'Flutter in Action',
        authors: 'Eric Windmill',
        status: 'reading',
        rating: 4,
        pagesRead: 120,
        notes: 'State management chapter',
        targetDate: DateTime(2026, 12, 1),
        finished: false,
      ),
      ShelfEntry(
        id: '2',
        bookKey: '/works/OL2W',
        title: 'The Pragmatic Programmer',
        authors: 'Andrew Hunt',
        status: 'want',
        rating: null,
        pagesRead: 0,
        notes: '',
        targetDate: DateTime(2026, 12, 20),
        finished: false,
      ),
      ShelfEntry(
        id: '3',
        bookKey: '/works/OL3W',
        title: 'Clean Code',
        authors: 'Robert Martin',
        status: 'read',
        rating: 5,
        pagesRead: 300,
        notes: '',
        targetDate: DateTime(2026, 11, 1),
        finished: true,
      ),
    ],
    cached: FakeBookRepository.books,
  );

  @override
  Future<ReadingInsights> load() async {
    if (delay != Duration.zero) await Future<void>.delayed(delay);

    if (fail) throw const NoConnectionException();

    return insights;
  }
}
