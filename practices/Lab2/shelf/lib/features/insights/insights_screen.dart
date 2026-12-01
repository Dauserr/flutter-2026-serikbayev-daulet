import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/async_views.dart';
import 'insights_model.dart';
import 'reading_insights.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      unawaited(context.read<InsightsModel>().load());
    });
  }

  Widget _summary(ReadingInsights insights) {
    final cards = [
      _Stat(
        icon: Icons.menu_book_outlined,
        value: '${insights.totalBooks}',
        label: 'Books',
      ),
      _Stat(
        icon: Icons.check_circle_outline,
        value: '${insights.finished}',
        label: 'Finished',
      ),
      _Stat(
        icon: Icons.auto_stories_outlined,
        value: '${insights.totalPages}',
        label: 'Pages read',
      ),
      _Stat(
        icon: Icons.star_outline,
        value: insights.averageRating?.toStringAsFixed(1) ?? '—',
        label: 'Average rating',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 4 : 2;
        final width = (constraints.maxWidth - (columns - 1) * 12) / columns;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final card in cards) SizedBox(width: width, child: card),
          ],
        );
      },
    );
  }

  Widget _progress(ReadingInsights insights) {
    final percent = (insights.finishedShare * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${insights.finished} of ${insights.totalBooks} books finished',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: insights.finishedShare),
            const SizedBox(height: 4),
            Text('$percent% of the shelf'),
          ],
        ),
      ),
    );
  }

  Widget _books(ReadingInsights insights) {
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 20;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Books on the shelf',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 600 && !largeText) {
              final width = (constraints.maxWidth - 12) / 2;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final book in insights.books)
                    SizedBox(
                      width: width,
                      child: _BookInsightCard(book: book),
                    ),
                ],
              );
            }

            return Column(
              children: [
                for (final book in insights.books) _BookInsightCard(book: book),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _data(BuildContext context, InsightsModel model) {
    final insights = model.insights;

    if (insights == null) {
      return const EmptyView(message: 'No reading data yet.');
    }

    return RefreshIndicator(
      onRefresh: model.load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _summary(insights),
          const SizedBox(height: 12),
          _progress(insights),
          const SizedBox(height: 20),
          _books(insights),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, InsightsModel model) {
    if (model.loading) {
      return const LoadingView(message: 'Reading your shelf...');
    }

    final error = model.error;

    if (error != null) {
      return ApiErrorView(error: error, onRetry: model.retry);
    }

    final insights = model.insights;

    if (insights == null || insights.isEmpty) {
      return EmptyView(
        message: 'Add books to your shelf to see reading insights.',
        actionLabel: 'Browse catalogue',
        onAction: () {
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      );
    }

    return _data(context, model);
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<InsightsModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Reading insights')),
      body: _body(context, model),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            Text(label),
          ],
        ),
      ),
    );
  }
}

class _BookInsightCard extends StatelessWidget {
  const _BookInsightCard({required this.book});

  final BookInsight book;

  @override
  Widget build(BuildContext context) {
    final rating = book.rating;
    final details = [
      book.statusLabel,
      '${book.pagesRead} pages',
      if (rating != null) '${rating.toStringAsFixed(0)} / 5',
    ].join(' · ');

    return Card(
      child: ListTile(
        leading: SizedBox(
          width: 48,
          height: 64,
          child: _Cover(url: book.coverUrl),
        ),
        title: Text(book.title),
        subtitle: Text('${book.authors}\n$details'),
        isThreeLine: true,
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final image = url;
    final colors = Theme.of(context).colorScheme;
    final fallback = Container(
      color: colors.primaryContainer,
      child: Icon(Icons.book, color: colors.onPrimaryContainer),
    );

    if (image == null) return fallback;

    return Image.network(
      image,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
