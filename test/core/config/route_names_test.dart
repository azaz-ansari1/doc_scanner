import 'package:flutter_test/flutter_test.dart';
import '../../../lib/core/config/router/route_names.dart';

void main() {
  group('RouteNames', () {
    test('should have all required route constants', () {
      expect(RouteNames.splash, '/');
      expect(RouteNames.onboarding, '/onboarding');
      expect(RouteNames.permissions, '/permissions');
      expect(RouteNames.home, '/home');
      expect(RouteNames.scanner, '/scanner');
      expect(RouteNames.crop, '/crop');
      expect(RouteNames.filter, '/filter');
      expect(RouteNames.documents, '/documents');
      expect(RouteNames.folders, '/folders');
      expect(RouteNames.search, '/search');
      expect(RouteNames.viewer, '/viewer');
      expect(RouteNames.editor, '/editor');
      expect(RouteNames.settings, '/settings');
    });

    test('should have PDF tool routes', () {
      expect(RouteNames.merge, '/merge');
      expect(RouteNames.split, '/split');
      expect(RouteNames.compress, '/compress');
      expect(RouteNames.passwordProtect, '/password-protect');
      expect(RouteNames.watermark, '/watermark');
      expect(RouteNames.signature, '/signature');
    });

    test('should have QR/Favorites/Trash routes', () {
      expect(RouteNames.qrScanner, '/qr-scanner');
      expect(RouteNames.qrHistory, '/qr-history');
      expect(RouteNames.favorites, '/favorites');
      expect(RouteNames.trash, '/trash');
    });

    test('should have performance route', () {
      expect(RouteNames.performance, '/performance');
    });

    test('all routes should start with /', () {
      final routes = [
        RouteNames.splash,
        RouteNames.onboarding,
        RouteNames.permissions,
        RouteNames.home,
        RouteNames.scanner,
        RouteNames.crop,
        RouteNames.filter,
        RouteNames.documents,
        RouteNames.folders,
        RouteNames.search,
        RouteNames.viewer,
        RouteNames.editor,
        RouteNames.merge,
        RouteNames.split,
        RouteNames.compress,
        RouteNames.passwordProtect,
        RouteNames.watermark,
        RouteNames.signature,
        RouteNames.qrScanner,
        RouteNames.qrHistory,
        RouteNames.favorites,
        RouteNames.trash,
        RouteNames.settings,
        RouteNames.performance,
      ];
      for (final route in routes) {
        expect(route.startsWith('/'), true, reason: '$route should start with /');
      }
    });

    test('all route names should be unique', () {
      final routes = [
        RouteNames.splash,
        RouteNames.onboarding,
        RouteNames.permissions,
        RouteNames.home,
        RouteNames.scanner,
        RouteNames.crop,
        RouteNames.filter,
        RouteNames.documents,
        RouteNames.folders,
        RouteNames.search,
        RouteNames.viewer,
        RouteNames.editor,
        RouteNames.merge,
        RouteNames.split,
        RouteNames.compress,
        RouteNames.passwordProtect,
        RouteNames.watermark,
        RouteNames.signature,
        RouteNames.qrScanner,
        RouteNames.qrHistory,
        RouteNames.favorites,
        RouteNames.trash,
        RouteNames.settings,
        RouteNames.performance,
      ];
      final unique = routes.toSet();
      expect(unique.length, routes.length, reason: 'Duplicate route names found');
    });
  });
}
