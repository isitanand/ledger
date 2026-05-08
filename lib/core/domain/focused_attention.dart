import 'temporal_physics.dart';
import 'status_consequences.dart';

/// Selector for Capability 3: Focused Attention.
/// 
/// Responsibility: Determine if a record belongs in the "Default Active Set"
/// based on its temporal state and lifecycle eligibility.
/// 
/// Constraints:
/// - Pure: Deterministic boolean logic.
/// - Isolated: Aggregates upstream capability outputs only.
/// - Non-visual: Does not define priority, order, or presentation tiers.
abstract class FocusedAttention {
  
  /// Predicate that defines the default cognitive scope for the user.
  /// 
  /// The inclusion rule ensures that the user is only presented with records
  /// that are intrinsically fresh (New/Active) or operationally critical (Exempt),
  /// while legally excluding concluding (Terminal) or stagnant (Stale) data.
  static bool shouldIncludeInActiveSet({
    required TemporalState timeState,
    required StatusEligibility eligibility,
  }) {
    // Law: A record must participate in the lifecycle and NOT be terminal to be considered.
    final isActiveCandidate = eligibility.participatesInLifecycle && !eligibility.isTerminal;

    if (!isActiveCandidate) {
      return false;
    }

    // Inclusion Rule:
    // A record is included if it is freshly applied/updated (New/Active)
    // OR if its status explicitly prevents it from decaying (isDecayExempt).
    final isTemporallyRelevant = timeState == TemporalState.newApp || timeState == TemporalState.active;
    final isOperationallyRelevant = eligibility.isDecayExempt;

    return isTemporallyRelevant || isOperationallyRelevant;
  }
}
