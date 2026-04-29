import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_theme.dart';

final myProfileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final supabase = Supabase.instance.client;
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) return null;
  return supabase.from('profiles').select().eq('id', userId).single();
});

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(myProfileProvider);

    return Scaffold(
      body: SafeArea(
        child: profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (profile) => profile == null
              ? const Center(child: Text('No profile found'))
              : _ProfileBody(profile: profile),
        ),
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  final Map<String, dynamic> profile;
  const _ProfileBody({required this.profile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = profile['display_name'] as String? ?? '';
    final bio = profile['bio'] as String? ?? '';
    final avatarUrl = profile['avatar_url'] as String?;
    final isVerified = profile['is_verified'] as bool? ?? false;
    final mode = profile['mode'] as String? ?? 'social';

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Profile',
                        style: Theme.of(context).textTheme.displaySmall),
                    IconButton(
                      icon: const Icon(Icons.settings_rounded),
                      onPressed: () => context.push('/profile/edit'),
                    ),
                  ],
                ),
                const Gap(24),

                // Avatar
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: avatarUrl != null
                          ? CachedNetworkImage(
                              imageUrl: avatarUrl,
                              width: 96, height: 96, fit: BoxFit.cover,
                            )
                          : Container(
                              width: 96, height: 96,
                              color: AppTheme.warm,
                              child: Center(
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                                  style: const TextStyle(
                                      fontSize: 40, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                    ),
                    if (isVerified)
                      Positioned(
                        bottom: 0, right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppTheme.success,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check, color: Colors.white, size: 12),
                        ),
                      ),
                  ],
                ),
                const Gap(16),

                Text(name, style: Theme.of(context).textTheme.headlineLarge),
                if (bio.isNotEmpty) ...[
                  const Gap(4),
                  Text(bio,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppTheme.muted)),
                ],
                const Gap(12),

                // Mode selector
                _ModeSelector(currentMode: mode),
                const Gap(24),

                // Stats row
                Row(
                  children: [
                    _StatCard(label: 'Connections', value: '—'),
                    const Gap(12),
                    _StatCard(label: 'Venues visited', value: '—'),
                    const Gap(12),
                    _StatCard(label: 'Moments', value: '—'),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Actions
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                _ActionTile(
                  icon: Icons.history_rounded,
                  label: 'Venue Echoes',
                  subtitle: 'Places you\'ve been detected before',
                  onTap: () {},
                ),
                _ActionTile(
                  icon: Icons.card_giftcard_rounded,
                  label: 'Shared Moments',
                  subtitle: 'Your saved moment cards',
                  onTap: () {},
                ),
                _ActionTile(
                  icon: Icons.security_rounded,
                  label: 'Privacy & Security',
                  subtitle: 'BLE ID, blocks, account',
                  onTap: () {},
                ),
                const Gap(8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100)),
                    ),
                    onPressed: () async {
                      await Supabase.instance.client.auth.signOut();
                    },
                    child: const Text('Sign out'),
                  ),
                ),
                const Gap(32),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ModeSelector extends StatefulWidget {
  final String currentMode;
  const _ModeSelector({required this.currentMode});

  @override
  State<_ModeSelector> createState() => _ModeSelectorState();
}

class _ModeSelectorState extends State<_ModeSelector> {
  late String _mode;

  @override
  void initState() {
    super.initState();
    _mode = widget.currentMode;
  }

  Future<void> _setMode(String mode) async {
    setState(() => _mode = mode);
    final supabase = Supabase.instance.client;
    await supabase
        .from('profiles')
        .update({'mode': mode})
        .eq('id', supabase.auth.currentUser!.id);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.warm,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _ModeBtn(label: 'Social', value: 'social', current: _mode, onTap: _setMode),
          _ModeBtn(label: 'Professional', value: 'professional', current: _mode, onTap: _setMode),
          _ModeBtn(label: 'Conference', value: 'conference', current: _mode, onTap: _setMode),
        ],
      ),
    );
  }
}

class _ModeBtn extends StatelessWidget {
  final String label, value, current;
  final void Function(String) onTap;

  const _ModeBtn({
    required this.label, required this.value,
    required this.current, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selected = current == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppTheme.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: selected ? AppTheme.paper : AppTheme.muted,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.warm,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .displaySmall
                    ?.copyWith(fontSize: 22)),
            const Gap(2),
            Text(label,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppTheme.muted, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label, subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon, required this.label,
    required this.subtitle, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 44, height: 44,
        decoration: BoxDecoration(
          color: AppTheme.warm,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20, color: AppTheme.ink),
      ),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(subtitle,
          style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.muted),
      onTap: onTap,
    );
  }
}
