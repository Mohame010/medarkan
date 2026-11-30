import 'dart:async';

import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';

class VerificationChallengeCard extends StatefulWidget {
  const VerificationChallengeCard({
    required this.code,
    required this.expiresAt,
    this.compact = false,
    this.instruction,
    super.key,
  });

  final String code;
  final DateTime expiresAt;
  final bool compact;
  final String? instruction;

  @override
  State<VerificationChallengeCard> createState() =>
      _VerificationChallengeCardState();
}

class _VerificationChallengeCardState extends State<VerificationChallengeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _highlight;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _highlight = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _highlight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final remaining = widget.expiresAt.difference(DateTime.now());
    final expired = remaining <= Duration.zero;
    final seconds = expired ? 0 : remaining.inSeconds;
    final time =
        '${(seconds ~/ 60).toString().padLeft(2, '0')}:'
        '${(seconds % 60).toString().padLeft(2, '0')}';

    return AnimatedBuilder(
      animation: _highlight,
      builder: (context, child) => Container(
        width: double.infinity,
        padding: EdgeInsets.all(widget.compact ? 12 : 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: expired
                ? AppColors.error
                : Color.lerp(
                    AppColors.primaryTeal,
                    AppColors.mintAccent,
                    _highlight.value,
                  )!,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryTeal.withValues(
                alpha: expired ? 0 : 0.08 + _highlight.value * 0.12,
              ),
              blurRadius: 12,
            ),
          ],
        ),
        child: child,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.instruction ?? l10n.verificationSelfiePaperInstruction,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            label: l10n.verificationCodeCardTitle,
            child: Text(
              widget.code,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                color: expired ? AppColors.error : AppColors.primaryTeal,
                fontSize: widget.compact ? 28 : 36,
                fontWeight: FontWeight.w900,
                letterSpacing: 5,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            expired
                ? l10n.verificationCodeExpired
                : '${l10n.verificationCodeExpiryNotice} $time',
            style: TextStyle(
              color: expired ? AppColors.error : AppColors.primaryTeal,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
