import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/config/constants.dart';
import '../../../services/auth_service.dart';
import '../../../services/seed_service.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/widgets/ui.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = AuthService();
  bool _seeding = false;

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _seed() async {
    final phone = TextEditingController();
    final go = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Load demo workshops'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text(
            'Adds 14 fictional, clearly-labelled workshops across Islamabad to Firestore for testing. '
            'Optionally enter YOUR OWN number so the Call buttons ring you (never a stranger).',
            style: TextStyle(fontSize: 13, height: 1.45),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(hintText: 'Your number (optional)'),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Load')),
        ],
      ),
    );
    if (go != true) return;
    setState(() => _seeding = true);
    try {
      final n = await SeedService.seed(testPhone: phone.text.trim());
      _toast('Loaded $n demo workshops.');
    } catch (e) {
      _toast(AuthService.friendlyError(e));
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserModel>();
    final verified = FirebaseAuth.instance.currentUser?.emailVerified ?? true;

    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
        children: [
          const Text('Profile', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          FadeSlideIn(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: AppColors.red.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10)),
                ],
              ),
              child: Row(children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white,
                  child: Text(
                    user.initials,
                    style: const TextStyle(color: AppColors.red, fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(user.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(user.email ?? '', style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                    if (user.phoneNumber.isNotEmpty)
                      Text(user.phoneNumber, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                  ]),
                ),
              ]),
            ),
          ),
          if (!verified) ...[
            const SizedBox(height: 14),
            FadeSlideIn(
              delayMs: 80,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
                ),
                child: Row(children: [
                  const Icon(Icons.mark_email_unread_outlined, color: AppColors.gold),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Verify your email to secure your account.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.gold),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      await _auth.resendVerification();
                      _toast('Verification email sent.');
                    },
                    child: const Text('Resend'),
                  ),
                ]),
              ),
            ),
          ],
          const SizedBox(height: 22),
          FadeSlideIn(
            delayMs: 140,
            child: _tile(Icons.lock_reset_rounded, 'Change password', 'Send a reset link to your email', () async {
              if (user.email == null) return;
              try {
                await _auth.resetPassword(user.email!);
                _toast('Reset link sent to ${user.email}');
              } catch (e) {
                _toast(AuthService.friendlyError(e));
              }
            }),
          ),
          FadeSlideIn(
            delayMs: 200,
            child: _tile(
              Icons.info_outline_rounded,
              'About PitStop PK',
              'A connector between car owners and independent providers. We do not guarantee service quality, '
                  'arrival time or part authenticity.',
              null,
            ),
          ),
          if (kDebugMode)
            FadeSlideIn(
              delayMs: 260,
              child: _tile(
                Icons.science_outlined,
                'Load demo workshops (debug)',
                'Fills Firestore with fictional providers for testing',
                _seeding ? null : _seed,
              ),
            ),
          const SizedBox(height: 18),
          FadeSlideIn(
            delayMs: 320,
            child: OutlinedButton.icon(
              onPressed: _auth.signOut,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.redLight,
                side: const BorderSide(color: AppColors.redLight),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String title, String subtitle, VoidCallback? onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Pressable(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, color: AppColors.redLight),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(subtitle, style: const TextStyle(color: AppColors.textDim, fontSize: 12, height: 1.4)),
                ]),
              ),
              if (onTap != null) const Icon(Icons.chevron_right_rounded, color: AppColors.textDim),
            ]),
          ),
        ),
      );
}
