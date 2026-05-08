/// The available temporal states of an application.
/// Derived strictly from time physics and status overrides.
enum TemporalState {
  newApp,
  active,
  aging,
  stale,
}

/// Pure domain logic for Temporal Physics.
/// 
/// This class encapsulates the immutable rules of time awareness.
/// It depends ONLY on pure Dart types (DateTime, String).
class TimePhysics {
  // Constant thresholds (in hours/days) defined by Capability 1 rules.
  static const int _newThresholdHours = 48;
  static const int _activeThresholdDays = 14;
  static const int _agingThresholdDays = 30;

  /// Computes the [TemporalState] for a given application context.
  ///
  /// [appliedDate]: The immutable anchor point.
  /// [status]: The current lifecycle status (Rule: Status 2 overrides Time 1).
  /// [now]: The current reference time (Dependency Injection for testability).
  static TemporalState computeState({
    required DateTime appliedDate,
    required String status,
    required DateTime now,
  }) {
    // Rule 1: Calculate Elapsed Time.
    // We use difference() to get the generic duration.
    final elapsed = now.difference(appliedDate);

    // Rule 9: Future-Date Prevention (Sanity check, though ideally impossible by DB constraint)
    if (elapsed.isNegative) {
      return TemporalState.newApp; // Treat future dates as effectively "now"/new.
    }

    final hoursElapsed = elapsed.inHours;
    final daysElapsed = elapsed.inDays;

    // Rule 2: New (< 48 Hours)
    // "New" is an absolute property of recency. It applies regardless of status
    // (e.g., you can be "Rejected" immediately, but the record is still "New" temporally).
    if (hoursElapsed < _newThresholdHours) {
      return TemporalState.newApp;
    }

    // Capability 2 (Status With Consequences) Overrides
    // "Interview", "Offer", and "Rejected" suspend decay logic.
    // They cannot become "Aging" or "Stale".
    // We normalize the status string to handle case-insensitivity domain-side.
    final normalizedStatus = status.toLowerCase().trim();
    final isDecayExempt = _isDecayExempt(normalizedStatus);

    if (isDecayExempt) {
      // If exempt from decay, and older than "New", it remains "Active" indefinitely.
      return TemporalState.active;
    }

    // Rule 3: Active (48h <= t < 14d)
    if (daysElapsed < _activeThresholdDays) {
      return TemporalState.active;
    }

    // Rule 4: Aging (14d <= t < 30d)
    if (daysElapsed < _agingThresholdDays) {
      return TemporalState.aging;
    }

    // Rule 5: Stale (>= 30d)
    return TemporalState.stale;
  }

  /// Determines if a status exempts the application from decay (Aging/Stale).
  static bool _isDecayExempt(String status) {
    switch (status) {
      case 'interview':
      case 'offer':
      case 'rejected':
        return true;
      default:
        // 'applied' is the only status subject to decay (silence).
        return false;
    }
  }
}
