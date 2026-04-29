import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_theme.dart';

class HelloRequestSheet extends ConsumerStatefulWidget {
  final Map<String, dynamic> user;
  const HelloRequestSheet({super.key, required this.user});

  @override
  ConsumerState<HelloRequestSheet> createState() => _HelloRequestSheetState();
}

class _HelloRequestSheetState extends ConsumerState<HelloRequestSheet> {
  bool _sending = false;
  bool _sent = false;

  Future<void> _sendHello() async {
    setState(() => _sending = true);
    try {
      final supabase = Supabase.instance.client;
      await supabase.functions.invoke(
        'send-hello',
        body: {'receiver_id': widget.user['id']},
      );
      setState(() { _sent = true; _sending = false; });
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _sending = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.user['display_name'] as String? ?? 'Unknown';
    final bio = widget.user['bio'] as String? ?? '';
    final avatarUrl = widget.user['avatar_url'] as String?;

    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.paper,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 36, height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: AppTheme.muted.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Avatar
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: avatarUrl != null
                  ? Image.network(avatarUrl, width: 80, height: 80, fit: BoxFit.cover)
                  : Container(
                      width: 80, height: 80,
                      color: AppTheme.warm,
                      child: Center(
                        child: Text(
                          name[0].toUpperCase(),
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
            ),

            const Gap(16),

            Text(name, style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 24)),
            if (bio.isNotEmpty) ...[
              const Gap(6),
              Text(bio,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.muted)),
            ],

            const Gap(32),

            if (_sent)
              Column(
                children: [
                  const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 48),
                  const Gap(12),
                  Text('Hello sent!', style: Theme.of(context).textTheme.headlineMedium),
                  const Gap(8),
                  Text('Waiting for $name to accept…',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.muted)),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _sending ? null : _sendHello,
                  child: _sending
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Say Hello 👋'),
                ),
              ),

            const Gap(12),

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel',
                  style: TextStyle(color: AppTheme.muted)),
            ),
          ],
        ),
      ),
    );
  }
}
