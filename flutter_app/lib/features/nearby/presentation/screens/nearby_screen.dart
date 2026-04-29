import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/ble_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../profile/domain/models/profile.dart';
import '../widgets/nearby_user_card.dart';
import '../widgets/ble_radar_painter.dart';
import '../widgets/hello_request_sheet.dart';

class NearbyScreen extends ConsumerStatefulWidget {
  const NearbyScreen({super.key});

  @override
  ConsumerState<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends ConsumerState<NearbyScreen>
    with TickerProviderStateMixin {
  late AnimationController _radarController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Start BLE scanning
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(bleServiceProvider.notifier).startPresence();
    });
  }

  @override
  void dispose() {
    _radarController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bleState = ref.watch(bleServiceProvider);
    final nearbyAsync = ref.watch(nearbyUsersProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, bleState),
            Expanded(
              child: nearbyAsync.when(
                loading: () => _buildRadarView(context, bleState, []),
                error: (e, _) => Center(
                  child: Text('Error: $e',
                      style: Theme.of(context).textTheme.bodyMedium),
                ),
                data: (users) => users.isEmpty
                    ? _buildEmptyState(context, bleState)
                    : _buildNearbyList(context, bleState, users),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, BleState bleState) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nearby', style: Theme.of(context).textTheme.displaySmall),
              const Gap(2),
              Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: bleState.isScanning
                          ? AppTheme.success
                          : AppTheme.muted,
                    ),
                  ),
                  const Gap(6),
                  Text(
                    bleState.isScanning
                        ? 'Scanning…'
                        : 'Ready — tap to scan',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppTheme.muted),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          // Pause toggle
          GestureDetector(
            onTap: () => _togglePause(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.warm,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.pause_rounded, size: 14),
                  const Gap(6),
                  Text('Pause',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, BleState bleState) {
    return Column(
      children: [
        Expanded(
          child: _buildRadarView(context, bleState, []),
        ),
        Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Text(
                'No one detected nearby',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontSize: 20),
              ),
              const Gap(8),
              Text(
                'Make sure Bluetooth is on.\nKalkli shows people within ~10 metres.',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppTheme.muted),
              ),
              const Gap(24),
              OutlinedButton.icon(
                onPressed: () =>
                    ref.read(bleServiceProvider.notifier).startPresence(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Scan again'),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100)),
                  side: const BorderSide(color: AppTheme.muted),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNearbyList(
    BuildContext context,
    BleState bleState,
    List<Map<String, dynamic>> users,
  ) {
    return Column(
      children: [
        // Mini radar
        SizedBox(
          height: 160,
          child: _buildRadarView(context, bleState, users),
        ),
        // User count
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            children: [
              Text(
                '${users.length} ${users.length == 1 ? 'person' : 'people'} nearby',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppTheme.muted),
              ),
            ],
          ),
        ),
        // User list
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            itemCount: users.length,
            separatorBuilder: (_, __) => const Gap(12),
            itemBuilder: (context, index) {
              final user = users[index];
              return NearbyUserCard(
                user: user,
                onHello: () => _showHelloSheet(context, user),
              )
                  .animate(delay: Duration(milliseconds: index * 60))
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: 0.1, end: 0);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRadarView(
    BuildContext context,
    BleState bleState,
    List<Map<String, dynamic>> users,
  ) {
    return Center(
      child: AnimatedBuilder(
        animation: Listenable.merge([_radarController, _pulseController]),
        builder: (context, _) {
          return CustomPaint(
            size: const Size(200, 200),
            painter: BleRadarPainter(
              scanAngle: _radarController.value * 2 * math.pi,
              pulseValue: _pulseController.value,
              userCount: users.length,
              isScanning: bleState.isScanning,
            ),
          );
        },
      ),
    );
  }

  Future<void> _showHelloSheet(
    BuildContext context,
    Map<String, dynamic> user,
  ) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HelloRequestSheet(user: user),
    );
  }

  void _togglePause(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Pause presence',
            style: Theme.of(context).textTheme.headlineMedium),
        content: const Text(
          'While paused, you\'re invisible to other users and cannot detect anyone nearby.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.ink),
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(bleServiceProvider.notifier).stopPresence();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('You\'re now paused')),
              );
            },
            child: const Text('Pause'),
          ),
        ],
      ),
    );
  }
}
