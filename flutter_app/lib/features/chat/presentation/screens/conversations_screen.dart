import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_theme.dart';

final conversationsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final supabase = Supabase.instance.client;
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) return Stream.value([]);

  return supabase
      .from('conversations')
      .stream(primaryKey: ['id'])
      .order('last_message_at', ascending: false)
      .map((rows) => rows
          .where((r) => r['user_a'] == userId || r['user_b'] == userId)
          .toList());
});

final incomingHellosProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final supabase = Supabase.instance.client;
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) return Stream.value([]);

  return supabase
      .from('hello_requests')
      .stream(primaryKey: ['id'])
      .eq('receiver_id', userId)
      .eq('status', 'pending')
      .order('created_at', ascending: false)
      .map((rows) => rows);
});

class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final convAsync = ref.watch(conversationsProvider);
    final hellosAsync = ref.watch(incomingHellosProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Text('Messages',
                    style: Theme.of(context).textTheme.displaySmall),
              ),
            ),

            // Incoming hellos
            hellosAsync.when(
              data: (hellos) => hellos.isEmpty
                  ? const SliverToBoxAdapter(child: SizedBox.shrink())
                  : SliverToBoxAdapter(
                      child: _IncomingHellosSection(hellos: hellos),
                    ),
              loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
              error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
            ),

            // Conversations
            convAsync.when(
              loading: () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator())),
              error: (e, _) => SliverFillRemaining(
                  child: Center(child: Text('Error: $e'))),
              data: (convs) => convs.isEmpty
                  ? SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('💬', style: TextStyle(fontSize: 48)),
                            const Gap(12),
                            Text('No conversations yet',
                                style: Theme.of(context).textTheme.headlineMedium),
                            const Gap(8),
                            Text(
                              'Say Hello to someone nearby to start chatting',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: AppTheme.muted),
                            ),
                          ],
                        ),
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => _ConvTile(conv: convs[i]),
                        childCount: convs.length,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IncomingHellosSection extends ConsumerWidget {
  final List<Map<String, dynamic>> hellos;
  const _IncomingHellosSection({required this.hellos});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      decoration: BoxDecoration(
        color: AppTheme.pulse.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.pulse.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Text(
              '${hellos.length} incoming Hello${hellos.length > 1 ? 's' : ''}',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontSize: 14, color: AppTheme.pulse),
            ),
          ),
          ...hellos.map((h) => _HelloTile(hello: h)),
        ],
      ),
    );
  }
}

class _HelloTile extends ConsumerWidget {
  final Map<String, dynamic> hello;
  const _HelloTile({required this.hello});

  Future<void> _respond(WidgetRef ref, String action) async {
    final supabase = Supabase.instance.client;
    await supabase.functions.invoke(
      'respond-hello',
      body: {'request_id': hello['id'], 'action': action},
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: AppTheme.warm,
            child: Text('?', style: TextStyle(fontSize: 16)),
          ),
          const Gap(12),
          const Expanded(child: Text('Someone says Hello!')),
          TextButton(
            onPressed: () => _respond(ref, 'declined'),
            child: const Text('Decline', style: TextStyle(color: AppTheme.muted)),
          ),
          const Gap(4),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.ink),
            onPressed: () => _respond(ref, 'accepted'),
            child: const Text('Accept'),
          ),
        ],
      ),
    );
  }
}

class _ConvTile extends StatelessWidget {
  final Map<String, dynamic> conv;
  const _ConvTile({required this.conv});

  @override
  Widget build(BuildContext context) {
    final myId = Supabase.instance.client.auth.currentUser?.id;
    final isA = conv['user_a'] == myId;
    // In a full implementation, profiles are joined
    final name = isA
        ? (conv['user_b_profile']?['display_name'] ?? 'User')
        : (conv['user_a_profile']?['display_name'] ?? 'User');

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: AppTheme.warm,
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: const Text(
        'Tap to open conversation',
        style: TextStyle(color: AppTheme.muted, fontSize: 13),
      ),
      onTap: () => context.push('/chat/${conv['id']}'),
    );
  }
}
