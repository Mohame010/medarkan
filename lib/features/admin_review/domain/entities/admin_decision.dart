enum AdminDecision { approve, needsResubmission, reject }

extension AdminDecisionCode on AdminDecision {
  String get code => switch (this) {
    AdminDecision.approve => 'approve',
    AdminDecision.needsResubmission => 'needs_resubmission',
    AdminDecision.reject => 'reject',
  };
}
