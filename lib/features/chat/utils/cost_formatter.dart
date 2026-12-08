/// Formats an exact or estimated USD reply cost for compact inline display.
///
/// Returns `null` when [costUsd] is null, non-finite, or negative.
String? formatReplyCost(double? costUsd, {required String freeLabel}) {
  if (costUsd == null || !costUsd.isFinite || costUsd < 0) {
    return null;
  }
  if (costUsd == 0) {
    return freeLabel;
  }
  if (costUsd < 0.0001) {
    return '<\$0.0001';
  }
  if (costUsd < 0.01) {
    return '\$${costUsd.toStringAsFixed(4)}';
  }
  if (costUsd < 0.1) {
    return '\$${costUsd.toStringAsFixed(3)}';
  }
  return '\$${costUsd.toStringAsFixed(2)}';
}

/// Formats [costUsd] with higher precision for the detailed stats sheet and
/// tooltip.
///
/// Returns `null` when [costUsd] is null, non-finite, or negative.
String? formatDetailedReplyCost(double? costUsd, {required String freeLabel}) {
  if (costUsd == null || !costUsd.isFinite || costUsd < 0) {
    return null;
  }
  if (costUsd == 0) {
    return freeLabel;
  }
  if (costUsd < 0.000001) {
    return '<\$0.000001';
  }
  if (costUsd < 0.01) {
    var formatted = costUsd.toStringAsFixed(6);
    final dotIndex = formatted.indexOf('.');
    while (formatted.length > dotIndex + 5 && formatted.endsWith('0')) {
      formatted = formatted.substring(0, formatted.length - 1);
    }
    return '\$$formatted';
  }
  if (costUsd < 0.1) {
    return '\$${costUsd.toStringAsFixed(3)}';
  }
  return '\$${costUsd.toStringAsFixed(2)}';
}
