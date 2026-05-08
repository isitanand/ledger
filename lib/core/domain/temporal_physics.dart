/// Defines the fundamental temporal states in the Ledger system.
/// 
/// These states are derived strictly from the elapsed time between
/// the application's creation (appliedDate) and the present moment.
enum TemporalState {
  /// < 48 hours elapsed
  newApp,
  
  /// 48 hours <= t < 14 days
  active,
  
  /// 14 days <= t < 30 days
  aging,
  
  /// >= 30 days
  stale,
}

/// The immutable source of truth for Time Awareness in the Ledger domain.
/// 
/// Responsibility: Perform deterministic calculation of [TemporalState].
/// 
/// Constraints:
/// - Stateless: Does not cache or store derived states.
/// - Pure: Operates only on Time inputs.
/// - Isolated: Zero dependency on UI, Status, or Persistence.
abstract class TemporalPhysics {
  static const Duration _newThreshold = Duration(hours: 48);
  static const Duration _activeThreshold = Duration(days: 14);
  static const Duration _agingThreshold = Duration(days: 30);

  /// Derived Temporal State calculation.
  /// 
  /// [appliedDate] remains the immutable anchor.
  /// [relativeTo] provides the current system time (Now).
  static TemporalState computeState({
    required DateTime appliedDate,
    required DateTime relativeTo,
  }) {
    final elapsed = relativeTo.difference(appliedDate);

    // Future-date protection: Negative elapsed time is treated as New.
    if (elapsed.isNegative || elapsed < _newThreshold) {
      return TemporalState.newApp;
    }

    if (elapsed < _activeThreshold) {
      return TemporalState.active;
    }

    if (elapsed < _agingThreshold) {
      return TemporalState.aging;
    }

    return TemporalState.stale;
  }
}
