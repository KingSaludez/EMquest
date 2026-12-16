import 'package:flutter/material.dart';

/// Shows a destructive confirmation dialog and returns whether the
/// teacher really wants to remove the item.
Future<bool> confirmDelete(
  BuildContext context, {
  required String itemLabel,
  required String name,
  String? extraWarning,
}) async {
  final theme = Theme.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Delete $itemLabel?'),
      content: Text(
        '"$name" will be removed for everyone.'
        '${extraWarning == null ? '' : '\n\n$extraWarning'}'
        '\n\nThis cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result ?? false;
}
