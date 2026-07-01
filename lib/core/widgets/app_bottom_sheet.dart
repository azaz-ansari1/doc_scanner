import 'package:flutter/material.dart';
import '../constants/app_spacing.dart';

/// Reusable bottom sheet helper with consistent styling.
/// Rounded top corners (24dp), draggable handle, optional title.
class AppBottomSheet {
  /// Shows a bottom sheet with a title and child content.
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget child,
    bool isDismissible = true,
    bool enableDrag = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      isScrollControlled: true,
      builder: (_) => _SheetContent(title: title, child: child),
    );
  }

  /// Shows a bottom sheet with a list of actions.
  static Future<T?> showActions<T>(
    BuildContext context, {
    String? title,
    required List<_SheetAction<T>> actions,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      builder: (_) => _ActionsContent(title: title, actions: actions),
    );
  }
}

/// A single action item in a bottom sheet.
class _SheetAction<T> {
  const _SheetAction({
    required this.icon,
    required this.label,
    required this.value,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final T value;
  final bool isDestructive;
}

/// Creates a sheet action helper.
_SheetAction<T> sheetAction<T>({
  required IconData icon,
  required String label,
  required T value,
  bool isDestructive = false,
}) {
  return _SheetAction<T>(
    icon: icon,
    label: label,
    value: value,
    isDestructive: isDestructive,
  );
}

/// Bottom sheet content with title and child.
class _SheetContent extends StatelessWidget {
  const _SheetContent({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurfaceVariant.withAlpha(80),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Flexible(child: child),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet content with a list of action items.
class _ActionsContent<T> extends StatelessWidget {
  const _ActionsContent({this.title, required this.actions});

  final String? title;
  final List<_SheetAction<T>> actions;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.onSurfaceVariant.withAlpha(80),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          if (title != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: Text(
                title!,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          for (int i = 0; i < actions.length; i++) ...[
            ListTile(
              leading: Icon(
                actions[i].icon,
                color: actions[i].isDestructive
                    ? colorScheme.error
                    : colorScheme.onSurfaceVariant,
              ),
              title: Text(
                actions[i].label,
                style: TextStyle(
                  color: actions[i].isDestructive
                      ? colorScheme.error
                      : colorScheme.onSurface,
                ),
              ),
              onTap: () => Navigator.of(context).pop(actions[i].value),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxl,
              ),
            ),
            if (i < actions.length - 1) const Divider(height: 1, indent: 56),
          ],
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}
