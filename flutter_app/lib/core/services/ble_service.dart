import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../config/app_config.dart';

part 'ble_service.g.dart';

/// Current BLE broadcast state
class BleState {
  final bool isScanning;
  final bool isAdvertising;
  final String? currentBleId;
  final DateTime? lastRotated;
  final List<String> detectedBleIds;
  final Map<String, int> rssiMap; // bleId -> RSSI

  const BleState({
    this.isScanning = false,
    this.isAdvertising = false,
    this.currentBleId,
    this.lastRotated,
    this.detectedBleIds = const [],
    this.rssiMap = const {},
  });

  BleState copyWith({
    bool? isScanning,
    bool? isAdvertising,
    String? currentBleId,
    DateTime? lastRotated,
    List<String>? detectedBleIds,
    Map<String, int>? rssiMap,
  }) =>
      BleState(
        isScanning: isScanning ?? this.isScanning,
        isAdvertising: isAdvertising ?? this.isAdvertising,
        currentBleId: currentBleId ?? this.currentBleId,
        lastRotated: lastRotated ?? this.lastRotated,
        detectedBleIds: detectedBleIds ?? this.detectedBleIds,
        rssiMap: rssiMap ?? this.rssiMap,
      );
}

@riverpod
class BleService extends _$BleService {
  Timer? _rotationTimer;
  Timer? _scanTimer;
  StreamSubscription? _scanSubscription;
  final _uuid = const Uuid();

  @override
  BleState build() => const BleState();

  /// Start BLE broadcasting and scanning
  Future<void> startPresence() async {
    final isSupported = await FlutterBluePlus.isSupported;
    if (!isSupported) {
      debugPrint('[BLE] Bluetooth not supported on this device');
      return;
    }

    // Generate initial BLE ID
    await _rotateBleId();

    // Start scanning for nearby devices
    _startScan();

    // Schedule periodic rotation
    _rotationTimer = Timer.periodic(AppConfig.bleRotationInterval, (_) {
      _rotateBleId();
    });

    // Schedule periodic scans
    _scanTimer = Timer.periodic(AppConfig.bleScanInterval, (_) {
      _startScan();
    });
  }

  /// Stop all BLE activity
  Future<void> stopPresence() async {
    _rotationTimer?.cancel();
    _scanTimer?.cancel();
    _scanSubscription?.cancel();
    await FlutterBluePlus.stopScan();
    state = const BleState();
  }

  /// Generate and register a new rotating BLE ID
  Future<void> _rotateBleId() async {
    final newBleId = _generateBleId();
    state = state.copyWith(currentBleId: newBleId, lastRotated: DateTime.now());

    try {
      final supabase = Supabase.instance.client;
      await supabase.functions.invoke('rotate-ble-id');
    } catch (e) {
      debugPrint('[BLE] Failed to register BLE ID rotation: $e');
    }
  }

  /// Generate a privacy-preserving BLE ID
  String _generateBleId() {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final random = Random.secure().nextInt(999999).toString();
    final input = '$userId:$timestamp:$random';
    final bytes = utf8.encode(input);
    final hash = sha256.convert(bytes);
    // Format as MAC-like hex string: XX:XX:XX:XX:XX:XX
    final hex = hash.toString().substring(0, 12);
    return [0, 2, 4, 6, 8, 10]
        .map((i) => hex.substring(i, i + 2).toUpperCase())
        .join(':');
  }

  /// Start a BLE scan cycle
  Future<void> _startScan() async {
    try {
      if (FlutterBluePlus.isScanningNow) await FlutterBluePlus.stopScan();

      final detected = <String>[];
      final rssiMap = <String, int>{};

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 8),
        androidUsesFineLocation: true,
      );

      state = state.copyWith(isScanning: true);

      _scanSubscription?.cancel();
      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        for (final result in results) {
          if (result.rssi < AppConfig.bleMinRssi) continue;

          // Parse Kalkli BLE IDs from manufacturer data or service data
          final bleId = _extractKalkliBleId(result);
          if (bleId != null && !detected.contains(bleId)) {
            detected.add(bleId);
            rssiMap[bleId] = result.rssi;
          }
        }
        state = state.copyWith(
          detectedBleIds: List.from(detected),
          rssiMap: Map.from(rssiMap),
        );
      });

      // Wait for scan to complete
      await Future.delayed(const Duration(seconds: 9));
      state = state.copyWith(isScanning: false);

      // Report to backend if we detected anything
      if (detected.isNotEmpty) {
        await _reportDetections(detected, rssiMap);
      }
    } catch (e) {
      debugPrint('[BLE] Scan error: $e');
      state = state.copyWith(isScanning: false);
    }
  }

  /// Extract Kalkli BLE ID from scan result manufacturer data
  String? _extractKalkliBleId(ScanResult result) {
    // In production: parse manufacturer-specific data from the advertisement
    // For now, use device name as fallback for testing
    final name = result.device.platformName;
    if (name.startsWith('KALKLI_')) {
      return name.replaceFirst('KALKLI_', '');
    }
    // Parse from service data in real implementation
    return null;
  }

  /// Send detected BLE IDs to backend for user resolution
  Future<void> _reportDetections(
    List<String> detectedIds,
    Map<String, int> rssiMap,
  ) async {
    try {
      final supabase = Supabase.instance.client;
      await supabase.functions.invoke(
        'detect-nearby',
        body: {
          'detected_ble_ids': detectedIds,
          'rssi_values': detectedIds.map((id) => rssiMap[id]).toList(),
        },
      );
    } catch (e) {
      debugPrint('[BLE] Failed to report detections: $e');
    }
  }
}

@riverpod
Stream<List<Map<String, dynamic>>> nearbyUsers(NearbyUsersRef ref) {
  final supabase = Supabase.instance.client;
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) return Stream.value([]);

  // Real-time subscription to nearby detections
  return supabase
      .from('detections')
      .stream(primaryKey: ['id'])
      .eq('user_a', userId)
      .order('detected_at', ascending: false)
      .map((rows) => rows
          .where((r) => r['is_mutual'] == true)
          .take(20)
          .toList());
}
