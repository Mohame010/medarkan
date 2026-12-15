import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class TrialModeConfig {
  static const String configKey = 'trial_mode_enabled';

  static bool? _cachedValue;

  static Future<bool> isEnabled({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedValue != null) return _cachedValue!;

    try {
      final row = await Supabase.instance.client
          .from('app_config')
          .select('value_en')
          .eq('key', configKey)
          .maybeSingle();
      final value = row?['value_en']?.toString().trim().toLowerCase();
      _cachedValue = value == 'true' || value == '1' || value == 'enabled';
    } catch (_) {
      _cachedValue = false;
    }
    return _cachedValue!;
  }
}
