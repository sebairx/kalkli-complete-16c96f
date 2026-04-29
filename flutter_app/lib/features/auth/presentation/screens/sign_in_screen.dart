import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_theme.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _loading = false;

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'kalkli://auth/callback',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign in failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signInWithApple() async {
    setState(() => _loading = true);
    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: 'kalkli://auth/callback',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign in failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),

              // Logo + headline
              Text(
                'Kalkli',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: AppTheme.pulse,
                      letterSpacing: -3,
                    ),
              ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),

              const Gap(16),

              Text(
                'Real presence.\nReal connections.',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: 32,
                      height: 1.1,
                    ),
              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),

              const Gap(16),

              Text(
                'Connect with people truly around you — verified, private, and instant.',
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: AppTheme.muted),
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),

              const Spacer(),

              // Privacy assurance
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.warm,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_rounded, size: 18, color: AppTheme.muted),
                    const Gap(12),
                    Expanded(
                      child: Text(
                        'No phone number required. Your email is never shown to anyone.',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppTheme.muted),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 400.ms),

              const Gap(24),

              // Apple sign in
              _SocialSignInButton(
                onTap: _signInWithApple,
                loading: _loading,
                icon: Icons.apple_rounded,
                label: 'Continue with Apple',
                backgroundColor: AppTheme.ink,
                foregroundColor: AppTheme.paper,
              ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1, end: 0),

              const Gap(12),

              // Google sign in
              _SocialSignInButton(
                onTap: _signInWithGoogle,
                loading: _loading,
                icon: Icons.g_mobiledata_rounded,
                label: 'Continue with Google',
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.ink,
                hasBorder: true,
              ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1, end: 0),

              const Gap(24),

              Center(
                child: Text(
                  'By continuing, you agree to our Terms of Service\nand Privacy Policy.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppTheme.muted.withOpacity(0.7)),
                ),
              ).animate().fadeIn(delay: 700.ms),

              const Gap(8),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialSignInButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool loading;
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool hasBorder;

  const _SocialSignInButton({
    required this.onTap,
    required this.loading,
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.hasBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: loading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100),
            side: hasBorder
                ? BorderSide(color: AppTheme.ink.withOpacity(0.1))
                : BorderSide.none,
          ),
          elevation: 0,
        ),
        child: loading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foregroundColor,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 22),
                  const Gap(10),
                  Text(label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: foregroundColor,
                      )),
                ],
              ),
      ),
    );
  }
}
