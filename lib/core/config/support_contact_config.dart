import 'package:supabase_flutter/supabase_flutter.dart';

class SupportContactConfig {
  const SupportContactConfig({required this.whatsapp, required this.email});

  static const defaultWhatsApp = '01033912891';
  static const defaultEmail = 'medarkan.app@gmail.com';

  final String whatsapp;
  final String email;

  static Future<SupportContactConfig> load() async {
    try {
      final rows = await Supabase.instance.client
          .from('app_config')
          .select('key, value_en')
          .inFilter('key', const ['support_whatsapp', 'support_email']);
      final values = <String, String>{
        for (final row in rows as List<dynamic>)
          row['key'].toString(): row['value_en'].toString().trim(),
      };
      return SupportContactConfig(
        whatsapp: values['support_whatsapp']?.isNotEmpty == true
            ? values['support_whatsapp']!
            : defaultWhatsApp,
        email: values['support_email']?.isNotEmpty == true
            ? values['support_email']!
            : defaultEmail,
      );
    } catch (_) {
      return const SupportContactConfig(
        whatsapp: defaultWhatsApp,
        email: defaultEmail,
      );
    }
  }
}
