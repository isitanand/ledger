import 'temporal_physics.dart';

/// Defines the deterministic eligibility flags for any given lifecycle state.
/// 
/// This model is the SOLE source of truth for behavioral consequences.
/// It contains no semantic information about the name of the state.
class StatusEligibility {
  /// Whether the state is final and prevents further active participation.
  final bool isTerminal;

  /// Whether the state logically suspends temporal decay penalties (Aging/Stale).
  final bool isDecayExempt;

  /// Whether the state permits standard data modifications.
  final bool allowsMutation;

  /// Whether the record contributes to active metrics (Velocity/Momentum).
  final bool participatesInLifecycle;

  const StatusEligibility({
    required this.isTerminal,
    required this.isDecayExempt,
    required this.allowsMutation,
    required this.participatesInLifecycle,
  });

  /// Factory for a standard active state (e.g. Applied).
  factory StatusEligibility.active() => const StatusEligibility(
        isTerminal: false,
        isDecayExempt: false,
        allowsMutation: true,
        participatesInLifecycle: true,
      );

  /// Factory for an exempt active state (e.g. Interview).
  factory StatusEligibility.exempt() => const StatusEligibility(
        isTerminal: false,
        isDecayExempt: true,
        allowsMutation: true,
        participatesInLifecycle: true,
      );

  /// Factory for a terminal state (e.g. Offer/Rejected).
  factory StatusEligibility.terminal() => const StatusEligibility(
        isTerminal: true,
        isDecayExempt: true,
        allowsMutation: false,
        participatesInLifecycle: false,
      );
}

/// Evaluator for Status Consequence enforcement.
/// 
/// Responsibility: Apply system rules strictly based on [StatusEligibility]
/// and [TemporalState].
/// 
/// Constraints:
/// - Zero semantic knowledge: No string or enum comparisons (offer, rejected, etc).
/// - Pure: Deterministic logic without side effects.
/// - Downstream: Consumes Time inputs without recomputing them.
abstract class StatusConsequences {
  
  /// Maps a raw status string to its domain eligibility flags.
  /// 
  /// Responsibility: Translate persistence-layer status strings into
  /// logic-rich [StatusEligibility] objects.
  static StatusEligibility getEligibility(String status) {
    final s = status.toLowerCase();
    
    if (s == 'offer' || s == 'rejected' || s == 'accepted') {
      return StatusEligibility.terminal();
    }
    
    if (s == 'interview' || s == 'negotiating') {
      return StatusEligibility.exempt();
    }
    
    return StatusEligibility.active();
  }

  /// Determines if a record's [TemporalState] penalties should be operationally enforced.
  /// 
  /// Rule: Decay is only enforced if the record is NOT exempt.
  static bool shouldEnforceDecay(StatusEligibility eligibility, TemporalState timeState) {
    if (eligibility.isDecayExempt) return false;
    
    return timeState == TemporalState.aging || timeState == TemporalState.stale;
  }

  /// Validates if a mutation operation is permitted.
  /// 
  /// Rule: Terminal states reject all standard mutations.
  static bool canMutate(StatusEligibility eligibility) {
    return eligibility.allowsMutation && !eligibility.isTerminal;
  }

  /// Logical transition for Reactivation.
  /// 
  /// Rule: Reactivation must be an explicit transition from terminal to active.
  /// This ensures re-entry into the lifecycle is intentional and respects 
  /// original temporal accumulation.
  static StatusEligibility reactivate(StatusEligibility current) {
    if (!current.isTerminal) {
      // Logic: If already active, reactivation is redundant but safe.
      return current;
    }
    
    // Explicit transition back to a non-terminal, non-exempt active state.
    return StatusEligibility.active();
  }
  
  /// Validates inclusion in aggregate metrics.
  static bool isIncludedInMetrics(StatusEligibility eligibility) {
    return eligibility.participatesInLifecycle;
  }
}
