import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'route_names.dart';
import '../../../features/home/screens/home_screen.dart';
import '../../../features/scanner/screens/scanner_screen.dart';
import '../../../features/scanner/screens/crop_screen.dart';
import '../../../features/scanner/screens/filter_screen.dart';
import '../../../features/scanner/screens/pages_review_screen.dart';
import '../../../features/documents/screens/documents_screen.dart';
import '../../../features/folders/screens/folder_management_screen.dart';
import '../../../features/viewer/screens/pdf_viewer_screen.dart';
import '../../../features/viewer/screens/pdf_editor_screen.dart';
import '../../../features/pdf_tools/screens/merge_pdf_screen.dart';
import '../../../features/pdf_tools/screens/split_pdf_screen.dart';
import '../../../features/pdf_tools/screens/compress_pdf_screen.dart';
import '../../../features/pdf_tools/screens/password_protect_screen.dart';
import '../../../features/pdf_tools/screens/watermark_screen.dart';
import '../../../features/pdf_tools/screens/signature_screen.dart';
import '../../../features/scanner/screens/qr_scanner_screen.dart';
import '../../../features/scanner/screens/qr_history_screen.dart';
import '../../../features/documents/screens/favorites_screen.dart';
import '../../../features/documents/screens/trash_screen.dart';
import '../../../features/settings/screens/settings_screen.dart';
import '../../../features/settings/screens/performance_screen.dart';
import '../../../features/onboarding/screens/onboarding_screen.dart';
import '../../../features/permissions/screens/permissions_screen.dart';
import '../../../features/search/screens/search_screen.dart';
import '../../../features/settings/providers/settings_provider.dart';

/// GoRouter provider configured with all application routes.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RouteNames.splash,
    routes: [
      GoRoute(
        path: RouteNames.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RouteNames.permissions,
        name: 'permissions',
        builder: (context, state) => const PermissionsScreen(),
      ),
      GoRoute(
        path: RouteNames.search,
        name: 'search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: RouteNames.folders,
        name: 'folders',
        builder: (context, state) => const FolderManagementScreen(),
      ),
      GoRoute(
        path: RouteNames.merge,
        name: 'merge',
        builder: (context, state) => const MergePdfScreen(),
      ),
      GoRoute(
        path: RouteNames.signature,
        name: 'signature',
        builder: (context, state) => const SignatureScreen(),
      ),
      GoRoute(
        path: RouteNames.qrScanner,
        name: 'qrScanner',
        builder: (context, state) => const QRScannerScreen(),
      ),
      GoRoute(
        path: RouteNames.qrHistory,
        name: 'qrHistory',
        builder: (context, state) => const QRHistoryScreen(),
      ),
      GoRoute(
        path: RouteNames.favorites,
        name: 'favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: RouteNames.trash,
        name: 'trash',
        builder: (context, state) => const TrashScreen(),
      ),
      GoRoute(
        path: RouteNames.performance,
        name: 'performance',
        builder: (context, state) => const PerformanceScreen(),
      ),
      GoRoute(
        path: RouteNames.crop,
        name: 'crop',
        builder: (context, state) {
          final imagePath = state.uri.queryParameters['path'] ?? '';
          final pageIndexParam = state.uri.queryParameters['pageIndex'];
          final pageIndex = pageIndexParam != null ? int.tryParse(pageIndexParam) : null;
          return CropScreen(
            imagePath: imagePath,
            pageIndex: pageIndex,
          );
        },
      ),
      GoRoute(
        path: '/pages-review',
        name: 'pagesReview',
        builder: (context, state) => const PagesReviewScreen(),
      ),
      GoRoute(
        path: RouteNames.filter,
        name: 'filter',
        builder: (context, state) {
          final imagePath = state.uri.queryParameters['path'] ?? '';
          final pathsParam = state.uri.queryParameters['paths'];

          // Handle multi-page mode (comma-separated paths)
          List<String>? allImagePaths;
          String effectivePath = imagePath;

          if (pathsParam != null && pathsParam.isNotEmpty) {
            allImagePaths = pathsParam.split(',').map(Uri.decodeComponent).toList();
            effectivePath = allImagePaths.first; // Use first for preview
          }

          return FilterScreen(
            imagePath: effectivePath,
            allImagePaths: allImagePaths,
          );
        },
      ),
      GoRoute(
        path: RouteNames.viewer,
        name: 'viewer',
        builder: (context, state) {
          final filePath = state.uri.queryParameters['path'] ?? '';
          final title = state.uri.queryParameters['title'] ?? 'Document';
          return PdfViewerScreen(filePath: filePath, title: title);
        },
      ),
      GoRoute(
        path: RouteNames.editor,
        name: 'editor',
        builder: (context, state) {
          final filePath = state.uri.queryParameters['path'] ?? '';
          final title = state.uri.queryParameters['title'] ?? 'Edit Document';
          return PdfEditorScreen(filePath: filePath, title: title);
        },
      ),
      GoRoute(
        path: RouteNames.split,
        name: 'split',
        builder: (context, state) {
          final filePath = state.uri.queryParameters['path'] ?? '';
          return SplitPdfScreen(filePath: filePath);
        },
      ),
      GoRoute(
        path: RouteNames.compress,
        name: 'compress',
        builder: (context, state) {
          final filePath = state.uri.queryParameters['path'] ?? '';
          final fileName = state.uri.queryParameters['name'] ?? 'Document';
          return CompressPdfScreen(filePath: filePath, fileName: fileName);
        },
      ),
      GoRoute(
        path: RouteNames.passwordProtect,
        name: 'passwordProtect',
        builder: (context, state) {
          final filePath = state.uri.queryParameters['path'] ?? '';
          final fileName = state.uri.queryParameters['name'] ?? 'Document';
          final isLocked = state.uri.queryParameters['locked'] == 'true';
          return PasswordProtectScreen(
            filePath: filePath,
            fileName: fileName,
            isLocked: isLocked,
          );
        },
      ),
      GoRoute(
        path: RouteNames.watermark,
        name: 'watermark',
        builder: (context, state) {
          final filePath = state.uri.queryParameters['path'] ?? '';
          final fileName = state.uri.queryParameters['name'] ?? 'Document';
          return WatermarkScreen(filePath: filePath, fileName: fileName);
        },
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: RouteNames.home,
            name: 'home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: RouteNames.scanner,
            name: 'scanner',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ScannerScreen()),
          ),
          GoRoute(
            path: RouteNames.documents,
            name: 'documents',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DocumentsScreen()),
          ),
          GoRoute(
            path: RouteNames.settings,
            name: 'settings',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsScreen()),
          ),
        ],
      ),
    ],
  );
});

/// Shell with bottom navigation bar for main screens.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith(RouteNames.scanner)) return 1;
    if (location.startsWith(RouteNames.documents)) return 2;
    if (location.startsWith(RouteNames.settings)) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final index = _selectedIndex(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: child,
      bottomNavigationBar: NavigationBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        selectedIndex: index,
        onDestinationSelected: (i) {
          switch (i) {
            case 0:
              context.go(RouteNames.home);
            case 1:
              context.go(RouteNames.scanner);
            case 2:
              context.go(RouteNames.documents);
            case 3:
              context.go(RouteNames.settings);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.document_scanner_outlined),
            selectedIcon: Icon(Icons.document_scanner_rounded),
            label: 'Scanner',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder_rounded),
            label: 'Documents',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

/// Splash screen that routes to onboarding or home based on first launch.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    // Brief delay for splash visibility
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final settings = ref.read(settingsProvider);

    if (!settings.onboardingCompleted) {
      context.go(RouteNames.onboarding);
    } else {
      context.go(RouteNames.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.document_scanner_rounded,
              size: 72,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Doc Scanner',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
