class AppGateConfig {
  const AppGateConfig({
    this.forceUpdateEnabled = false,
    this.forceUpdateStoreUrl = '',
    this.maintenanceEnabled = false,
    this.maintenanceMessageAr = '',
    this.maintenanceMessageEn = '',
    this.maintenanceExpectedTime = '',
  });

  final bool forceUpdateEnabled;
  final String forceUpdateStoreUrl;
  final bool maintenanceEnabled;
  final String maintenanceMessageAr;
  final String maintenanceMessageEn;
  final String maintenanceExpectedTime;

  bool get hasGate => forceUpdateEnabled || maintenanceEnabled;
}
