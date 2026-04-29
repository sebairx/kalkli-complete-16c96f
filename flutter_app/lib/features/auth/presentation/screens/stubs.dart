import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Welcome to Kalkli', style: Theme.of(context).textTheme.displayMedium),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => context.go('/auth/sign-in'),
          child: const Text('Get Started'),
        ),
      ]),
    ),
  );
}

class LivenessCheckScreen extends StatelessWidget {
  const LivenessCheckScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Verify your identity')),
    body: Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.face_rounded, size: 80, color: AppTheme.pulse),
        const SizedBox(height: 16),
        Text('Live selfie verification', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text('This confirms you\'re a real person.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.muted)),
        const SizedBox(height: 32),
        ElevatedButton.icon(
          onPressed: () => context.go('/auth/profile-setup'),
          icon: const Icon(Icons.camera_alt_rounded),
          label: const Text('Take selfie'),
        ),
      ]),
    ),
  );
}

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Set up your profile')),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        TextField(controller: _nameCtrl, decoration: const InputDecoration(hintText: 'Display name')),
        const SizedBox(height: 16),
        TextField(controller: _bioCtrl, decoration: const InputDecoration(hintText: 'Short bio (optional)')),
        const Spacer(),
        ElevatedButton(
          onPressed: () => context.go('/nearby'),
          child: const Text('Done'),
        ),
      ]),
    ),
  );
}

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit profile')),
    body: const Center(child: Text('Edit profile — coming soon')),
  );
}
