import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/config/router/route_names.dart';
import '../../../core/services/permissions_service.dart';

/// Permissions screen requesting camera and storage access after onboarding.
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  bool _cameraGranted = false;
  bool _storageGranted = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkExistingPermissions();
  }

  Future<void> _checkExistingPermissions() async {
    final camera = await PermissionsService.isCameraGranted();
    final storage = await PermissionsService.isStorageGranted();
    setState(() {
      _cameraGranted = camera;
      _storageGranted = storage;
    });

    // If all permissions already granted, go to home
    if (_cameraGranted && _storageGranted && mounted) {
      context.go(RouteNames.home);
    }
  }

  Future<void> _requestPermissions() async {
    setState(() => _isLoading = true);

    final camera = await PermissionsService.requestCamera();
    final storage = await PermissionsService.requestStorage();

    setState(() {
      _cameraGranted = camera;
      _storageGranted = storage;
      _isLoading = false;
    });

    if (_cameraGranted && _storageGranted && mounted) {
      context.go(RouteNames.home);
    } else if (mounted) {
      _showPermissionDeniedDialog();
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        icon: Icon(
          Icons.warning_amber_rounded,
          color: Theme.of(context).colorScheme.error,
          size: 48,
        ),
        title: const Text('Permissions Required'),
        content: const Text(
          'Doc Scanner needs camera and storage permissions to scan and save documents. '
          'Please grant them in Settings.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _goToHome(); // Continue with limited features
            },
            child: const Text('Continue Anyway'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await PermissionsService.openSettings();
              // Re-check when coming back
              if (mounted) _checkExistingPermissions();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _goToHome() {
    context.go(RouteNames.home);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            children: [
              const Spacer(),

              // Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_open_rounded,
                  size: 60,
                  color: colorScheme.primary,
                ),
              ),

              const SizedBox(height: AppSpacing.xxxl),

              // Title
              Text(
                'Enable Permissions',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppSpacing.lg),

              // Description
              Text(
                'Doc Scanner needs access to your camera and storage '
                'to scan and save documents.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppSpacing.xxxl),

              // Permission items
              _PermissionItem(
                icon: Icons.camera_alt_rounded,
                title: 'Camera',
                description: 'Capture documents',
                isGranted: _cameraGranted,
              ),
              const SizedBox(height: AppSpacing.sm),
              _PermissionItem(
                icon: Icons.photo_library_rounded,
                title: 'Storage',
                description: 'Save and access documents',
                isGranted: _storageGranted,
              ),

              const Spacer(),

              // Allow button
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isLoading ? null : _requestPermissions,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Allow Permissions'),
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              // Skip button
              TextButton(
                onPressed: _goToHome,
                child: const Text('Skip for Now'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A single permission status row.
class _PermissionItem extends StatelessWidget {
  const _PermissionItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.isGranted,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool isGranted;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Icon(icon, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            Icon(
              isGranted
                  ? Icons.check_circle_rounded
                  : Icons.arrow_forward_ios_rounded,
              color: isGranted
                  ? const Color(0xFF16A34A)
                  : colorScheme.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
