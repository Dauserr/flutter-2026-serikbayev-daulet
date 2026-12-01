import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/error_message.dart';
import '../../core/widgets/async_views.dart';
import '../insights/widgets/insights_button.dart';
import '../settings/settings_model.dart';
import 'shelf_entry.dart';
import 'shelf_form_screen.dart';
import 'shelf_model.dart';

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key});

  Future<void> _delete(
    BuildContext context,
    ShelfModel model,
    ShelfEntry entry,
  ) async {
    final id = entry.id;

    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete "${entry.title}"?'),
        content: const Text('This removes the entry from your shelf.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final error = await model.delete(id);

    if (!context.mounted || error == null) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(apiErrorMessage(error))));
  }

  Widget _tile(BuildContext context, ShelfModel model, ShelfEntry entry) {
    return ListTile(
      leading: Icon(entry.finished ? Icons.check_circle : Icons.book_outlined),
      title: Text(entry.title),
      subtitle: Text(
        '${entry.authors} · ${entry.status} · '
        '${entry.pagesRead} pages · '
        '${entry.targetDate.toLocal().toString().split(' ').first}',
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) async {
          if (value == 'edit') {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ShelfFormScreen(entry: entry),
              ),
            );
          } else if (value == 'delete') {
            await _delete(context, model, entry);
          }
        },
        itemBuilder: (context) => const [
          PopupMenuItem(value: 'edit', child: Text('Edit')),
          PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
    );
  }

  Widget _data(BuildContext context, ShelfModel model, List<ShelfEntry> items) {
    return RefreshIndicator(
      onRefresh: model.load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          return _tile(context, model, items[index]);
        },
      ),
    );
  }

  Widget _body(BuildContext context, ShelfModel model, String filter) {
    if (model.loading) {
      return const LoadingView(message: 'Loading your shelf...');
    }

    final error = model.error;

    if (error != null) {
      return ApiErrorView(error: error, onRetry: model.load);
    }

    final items = filter == 'all'
        ? model.items
        : model.items.where((item) => item.status == filter).toList();

    if (items.isEmpty) {
      return EmptyView(
        message: filter == 'all'
            ? 'Your shelf is empty.'
            : 'No books with status "$filter".',
        actionLabel: 'Browse catalogue',
        onAction: () => Navigator.of(context).maybePop(),
      );
    }

    return _data(context, model, items);
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ShelfModel>();
    final settings = context.watch<SettingsModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My shelf'),
        actions: const [InsightsButton()],
      ),
      body: _body(context, model, settings.defaultStatus),
    );
  }
}
