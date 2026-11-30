import 'dart:async';

class AdminLeaseController {
  AdminLeaseController({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  Timer? _timer;
  DateTime? _deadline;

  void start({
    required Duration duration,
    required void Function(Duration remaining) onTick,
    required Future<void> Function() onExpired,
  }) {
    cancel();
    _deadline = _now().add(duration);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      final remaining = remainingTime;
      if (remaining <= Duration.zero) {
        cancel();
        await onExpired();
      } else {
        onTick(remaining);
      }
    });
  }

  Duration get remainingTime {
    final deadline = _deadline;
    if (deadline == null) return Duration.zero;
    final remaining = deadline.difference(_now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    _deadline = null;
  }
}
