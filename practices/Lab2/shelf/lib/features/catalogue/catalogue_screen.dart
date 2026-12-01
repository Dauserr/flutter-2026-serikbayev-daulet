import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/async_views.dart';
import '../../core/widgets/offline_banner.dart';
import '../insights/widgets/insights_button.dart';
import '../settings/settings_screen.dart';
import 'book.dart';
import 'book_detail_screen.dart';
import 'catalogue_model.dart';
import 'widgets/book_card.dart';
import 'widgets/wishlist_button.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _search = TextEditingController(text: 'flutter');
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _searchNow(String value, CatalogueModel model) {
    _debounce?.cancel();
    model.search(value);
  }

  void _onChanged(String value, CatalogueModel model) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      model.search(value);
    });
  }

  void _open(Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BookDetailScreen(book: book)),
    );
  }

  Widget _grid(CatalogueModel model, int columns) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        childAspectRatio: 0.72,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: model.items.length,
      itemBuilder: (context, index) {
        final book = model.items[index];

        return BookCard(book: book, onTap: () => _open(book));
      },
    );
  }

  Widget _list(CatalogueModel model) {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: model.items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final book = model.items[index];
        final cover = book.coverUrl;

        return ListTile(
          leading: SizedBox(
            width: 44,
            height: 60,
            child: cover == null
                ? const Icon(Icons.book)
                : Image.network(
                    cover,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(Icons.book),
                  ),
          ),
          title: Text(book.title),
          subtitle: Text(
            book.authors.isEmpty
                ? 'Unknown author'
                : book.authors.map((author) => author.name).join(', '),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(book),
        );
      },
    );
  }

  Widget _data(CatalogueModel model) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isGrid = constraints.maxWidth >= 600;
        final content = isGrid
            ? _grid(model, constraints.maxWidth >= 900 ? 3 : 2)
            : _list(model);

        return RefreshIndicator(
          onRefresh: () => model.search(model.query),
          child: content,
        );
      },
    );
  }

  Widget _body(CatalogueModel model) {
    if (model.loading) {
      return const LoadingView(message: 'Loading books...');
    }

    final error = model.error;

    if (error != null) {
      return ApiErrorView(
        error: error,
        onRetry: () => model.search(model.query),
      );
    }

    if (model.items.isEmpty) {
      return EmptyView(
        message: 'No books found for "${model.query}".',
        actionLabel: 'Show Flutter books',
        onAction: () {
          _search.text = 'flutter';
          model.search('flutter');
        },
      );
    }

    final content = _data(model);

    if (!model.fromCache) return content;

    return Column(
      children: [
        OfflineBanner(onRetry: () => model.search(model.query)),
        Expanded(child: content),
      ],
    );
  }

  Widget _searchField(CatalogueModel model) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: TextField(
        controller: _search,
        textInputAction: TextInputAction.search,
        onChanged: (value) => _onChanged(value, model),
        onSubmitted: (value) => _searchNow(value, model),
        decoration: InputDecoration(
          hintText: 'Search Open Library',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _search.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  onPressed: () {
                    _search.clear();
                    _searchNow('', model);
                  },
                  icon: const Icon(Icons.close),
                ),
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogueModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shelf'),
        actions: [
          const InsightsButton(),
          const WishlistButton(),
          IconButton(
            tooltip: 'Settings',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: _searchField(model),
        ),
      ),
      body: _body(model),
    );
  }
}
