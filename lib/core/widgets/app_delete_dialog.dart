import 'package:flutter/material.dart';
import '../constants/app_spacing.dart';

/// Delete confirmation dialog with red accent for destructive actions.
class AppDeleteDialog extends StatelessWidget {
  const AppDeleteDialog({
    super.key,
    required this.title,
    required this.message,
    this.deleteLabel = 'Delete',
    this.cancelLabel = 'Cancel',
    required this.onDelete,
    this.onCancel,
  });

  final String title;
  final String message;
  final String deleteLabel;
  final String cancelLabel;
  final VoidCallback onDelete;
  final VoidCallback? onCancel;

  /// Shows the delete dialog and returns true if deleted.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String deleteLabel = 'Delete',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AppDeleteDialog(
        title: title,
        message: message,
        deleteLabel: deleteLabel,
        onDelete: () => Navigator.of(context).pop(true),
        onCancel: () => Navigator.of(context).pop(false),
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final deleteColor = colorScheme.error;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.delete_outline_rounded,
                size: 48,
                color: deleteColor,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxl),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onCancel ?? () => Navigator.of(context).pop(false),
                      child: Text(cancelLabel),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      onPressed: onDelete,
                      style: FilledButton.styleFrom(
                        backgroundColor: deleteColor,
                      ),
                      child: Text(deleteLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
