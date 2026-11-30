import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class OnlinePaymentsAvailability {
  static const String configKey = 'online_payments_enabled';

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
      // Payment UI must stay hidden when the remote setting cannot be read.
      _cachedValue = false;
    }
    return _cachedValue!;
  }
}
