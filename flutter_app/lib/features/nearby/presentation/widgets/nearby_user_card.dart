import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/app_theme.dart';

class NearbyUserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onHello;

  const NearbyUserCard({
    super.key,
    required this.user,
    required this.onHello,
  });

  @override
  Widget build(BuildContext context) {
    final name = user['display_name'] as String? ?? 'Unknown';
    final bio = user['bio'] as String? ?? '';
    final avatarUrl = user['avatar_url'] as String?;
    final mode = user['mode'] as String? ?? 'social';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.ink.withOpacity(0.08)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Avatar
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: avatarUrl != null
                      ? CachedNetworkImage(
                          imageUrl: avatarUrl,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => _avatarPlaceholder(name),
                          errorWidget: (_, __, ___) => _avatarPlaceholder(name),
                        )
                      : _avatarPlaceholder(name),
                ),
                // Online indicator
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppTheme.success,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),

            const Gap(14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontSize: 15),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Gap(6),
                      _ModeBadge(mode: mode),
                    ],
                  ),
                  if (bio.isNotEmpty) ...[
                    const Gap(2),
                    Text(
                      bio,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppTheme.muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            const Gap(12),

            // Hello button
            GestureDetector(
              onTap: onHello,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.ink,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  'Hello 👋',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.paper,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatarPlaceholder(String name) {
    return Container(
      width: 56,
      height: 56,
      color: AppTheme.warm,
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppTheme.muted,
          ),
        ),
      ),
    );
  }
}

class _ModeBadge extends StatelessWidget {
  final String mode;
  const _ModeBadge({required this.mode});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (mode) {
      'professional' => ('Pro', AppTheme.blue),
      'conference' => ('Conf', AppTheme.gold),
      _ => ('Social', AppTheme.muted),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.05,
        ),
      ),
    );
  }

  Color get blue => const Color(0xFF1A3A5C);
}
