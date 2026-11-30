import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_gate_config.dart';

class AppGateService {
  const AppGateService({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  Future<AppGateConfig> load() async {
    final rows = await _client
        .from('app_config')
        .select('key,value_ar,value_en');
    final values = <String, Map<String, String>>{};
    for (final raw in rows) {
      final row = Map<String, dynamic>.from(raw as Map);
      values[row['key'].toString()] = {
        'ar': row['value_ar']?.toString() ?? '',
        'en': row['value_en']?.toString() ?? '',
      };
    }

    String value(String key, [String language = 'en']) =>
        values[key]?[language] ?? values[key]?['en'] ?? '';
    bool enabled(String key) {
      final raw = value(key).trim().toLowerCase();
      return raw == 'true' || raw == '1' || raw == 'enabled';
    }

    return AppGateConfig(
      forceUpdateEnabled: enabled('force_update_enabled'),
      forceUpdateStoreUrl: value('force_update_store_url'),
      maintenanceEnabled: enabled('maintenance_enabled'),
      maintenanceMessageAr: value('maintenance_message', 'ar'),
      maintenanceMessageEn: value('maintenance_message', 'en'),
      maintenanceExpectedTime: value('maintenance_expected_time'),
    );
  }
}
