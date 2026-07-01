import 'package:flutter/material.dart';

/// Extension on BuildContext for convenient access to theme, media query, etc.
extension ContextExtensions on BuildContext {
  /// Current theme data.
  ThemeData get theme => Theme.of(this);

  /// Current color scheme.
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Current text theme.
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Screen size.
  Size get screenSize => MediaQuery.of(this).size;

  /// Screen width.
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Screen height.
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Top padding (status bar).
  double get topPadding => MediaQuery.of(this).padding.top;

  /// Bottom padding (safe area).
  double get bottomPadding => MediaQuery.of(this).padding.bottom;

  /// Keyboard height.
  double get keyboardHeight => MediaQuery.of(this).viewInsets.bottom;

  /// Check if keyboard is visible.
  bool get isKeyboardVisible => MediaQuery.of(this).viewInsets.bottom > 0;

  /// Show a snackbar with the given message.
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colorScheme.error : null,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
