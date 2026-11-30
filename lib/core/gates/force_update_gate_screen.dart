import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_gate_config.dart';

class ForceUpdateGateScreen extends StatelessWidget {
  const ForceUpdateGateScreen({required this.config, super.key});

  final AppGateConfig config;

  Future<void> _openStore(BuildContext context) async {
    final uri = Uri.tryParse(config.forceUpdateStoreUrl);
    if (uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح المتجر. حاول مرة أخرى.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.system_update_alt, size: 76),
                const SizedBox(height: 24),
                const Text(
                  'تحديث مطلوب\n\nA required update is available.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: config.forceUpdateStoreUrl.isEmpty
                      ? null
                      : () => _openStore(context),
                  icon: const Icon(Icons.download),
                  label: const Text('تحديث التطبيق / Update app'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
