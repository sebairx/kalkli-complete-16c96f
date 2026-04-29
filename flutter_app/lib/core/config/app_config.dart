class AppConfig {
  AppConfig._();

  // ─── Supabase ───────────────────────────────────────────────────────────────
  static const String supabaseUrl = 'https://tpxvuboavuhockgmxwpi.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRweHZ1Ym9hdnVob2NrZ214d3BpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzE5NDg0NDAsImV4cCI6MjA4NzUyNDQ0MH0.j9rXAp_heHvl66v3twp_VV6xUXOWfO0n0oWw8z4DRGM';

  // ─── BLE ────────────────────────────────────────────────────────────────────
  static const String bleServiceUuid = '12345678-1234-5678-1234-56789abcdef0';
  static const String bleCharacteristicUuid = '12345678-1234-5678-1234-56789abcdef1';
  static const Duration bleRotationInterval = Duration(minutes: 15);
  static const Duration bleScanInterval = Duration(seconds: 10);
  static const int bleMinRssi = -80; // minimum signal strength to count as "near"

  // ─── App behaviour ──────────────────────────────────────────────────────────
  static const Duration helloRequestTtl = Duration(minutes: 10);
  static const int maxBioLength = 160;
  static const int maxDisplayNameLength = 30;

  // ─── Feature flags ──────────────────────────────────────────────────────────
  static const bool enableVenueEchoes = true;
  static const bool enableMomentCards = true;
  static const bool enableConferenceMode = true;
}
