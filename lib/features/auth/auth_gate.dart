import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/config/constants.dart';
import '../../services/auth_service.dart';
import '../../shared/models/user_model.dart';
import '../provider/dashboard/provider_dashboard.dart';
import '../shell/main_shell.dart';
import 'login_screen.dart';

/// Decides what to show: login, a loader, the customer app or the provider
/// dashboard - driven live by Firebase Auth + the users/{uid} document.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    return StreamBuilder<User?>(
      stream: auth.authStateChanges,
      builder: (context, snap) {
        Widget child;
        if (snap.connectionState == ConnectionState.waiting) {
          child = const _Splash(key: ValueKey('splash'));
        } else if (!snap.hasData) {
          child = const LoginScreen(key: ValueKey('login'));
        } else {
          final uid = snap.data!.uid;
          child = StreamBuilder<UserModel?>(
            key: ValueKey('profile-$uid'),
            stream: auth.watchProfile(uid),
            builder: (context, psnap) {
              if (psnap.hasError) {
                return _ProfileError(onSignOut: auth.signOut, error: psnap.error!);
              }
              final user = psnap.data;
              if (user == null) return const _Splash(showSignOut: true);
              return Provider<UserModel>.value(
                value: user,
                child: user.role == UserRole.provider
                    ? ProviderDashboard(user: user)
                    : const MainShell(),
              );
            },
          );
        }
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          switchInCurve: Curves.easeOutCubic,
          child: child,
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  final bool showSignOut;
  const _Splash({super.key, this.showSignOut = false});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.8, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(color: AppColors.red.withValues(alpha: 0.4), blurRadius: 30, offset: const Offset(0, 10)),
                    ],
                  ),
                  child: const Icon(Icons.car_repair_rounded, color: Colors.white, size: 46),
                ),
              ),
              const SizedBox(height: 22),
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.red),
              ),
              if (showSignOut) ...[
                const SizedBox(height: 28),
                TextButton(
                  onPressed: () => AuthService().signOut(),
                  child: const Text('Taking long? Sign out', style: TextStyle(color: AppColors.textDim)),
                ),
              ],
            ],
          ),
        ),
      );
}

class _ProfileError extends StatelessWidget {
  final VoidCallback onSignOut;
  final Object error;
  const _ProfileError({required this.onSignOut, required this.error});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 48, color: AppColors.redLight),
                const SizedBox(height: 16),
                const Text('Could not load your profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(AuthService.friendlyError(error),
                    textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textDim)),
                const SizedBox(height: 20),
                OutlinedButton(onPressed: onSignOut, child: const Text('Sign out')),
              ],
            ),
          ),
        ),
      );
}
