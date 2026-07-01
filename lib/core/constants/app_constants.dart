/// Application-wide constants.
abstract final class AppConstants {
  /// Date format for generated file names: DOC_20260626_143500.pdf
  static const String fileNameDateFormat = 'yyyyMMdd_HHmmss';

  /// Date format for display: Jun 26, 2026
  static const String displayDateFormat = 'MMM dd, yyyy';

  /// Date format for detailed display: Jun 26, 2026 2:35 PM
  static const String detailedDateFormat = 'MMM dd, yyyy h:mm a';

  /// Animation duration constants
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  /// Splash screen duration
  static const Duration splashDuration = Duration(seconds: 2);

  /// Snackbar display duration
  static const Duration snackBarDuration = Duration(seconds: 3);
}
