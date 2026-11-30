import 'package:flutter/material.dart';

import 'app_gate_config.dart';

class MaintenanceGateScreen extends StatelessWidget {
  const MaintenanceGateScreen({
    required this.config,
    required this.onRetry,
    required this.isRetrying,
    super.key,
  });

  final AppGateConfig config;
  final Future<void> Function() onRetry;
  final bool isRetrying;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final message = isArabic
        ? config.maintenanceMessageAr
        : config.maintenanceMessageEn;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.construction_outlined, size: 76),
                  const SizedBox(height: 24),
                  const Text(
                    'التطبيق تحت الصيانة\n\nThe app is temporarily under maintenance.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  if (message.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(message, textAlign: TextAlign.center),
                  ],
                  if (config.maintenanceExpectedTime.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(config.maintenanceExpectedTime),
                  ],
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: isRetrying ? null : onRetry,
                    icon: isRetrying
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh),
                    label: Text(isRetrying ? 'جارٍ التحقق...' : 'إعادة المحاولة'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
