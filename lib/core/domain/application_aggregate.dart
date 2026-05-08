import 'temporal_physics.dart';
import 'status_consequences.dart';
import 'focused_attention.dart';
import 'memory_context.dart';

/// The Aggregate Root for an application record in the Ledger domain.
/// 
/// This class serves as the Single Source of Truth for a job application,
/// composing persisted raw data with derived capability-driven logic.
/// 
/// It is strictly immutable and acts as a pure read model for downstream layers.
class Application {
  // --- Persisted Fields (The Row Data) ---
  final String id;
  final String companyName;
  final String role;
  
  /// The immutable temporal anchor.
  final DateTime appliedDate;
  
  /// The current status label (e.g., 'applied', 'interview').
  final String status;
  
  /// Optional context directly tied to the record.
  final String? notes;

  /// Attached context (Capability 4: Memory Without Burden).
  /// This is inert and does not influence the aggregate's logic.
  final List<MemoryContext> memory;

  const Application({
    required this.id,
    required this.companyName,
    required this.role,
    required this.appliedDate,
    required this.status,
    this.notes,
    this.memory = const [],
  });

  /// Factory for constructing the aggregate from raw persistence data.
  /// 
  /// Responsibility: Map raw fields into the immutable aggregate.
  /// Calculation of derived capabilities is deferred to the getters.
  factory Application.fromRaw(Map<String, dynamic> raw) {
    return Application(
      id: raw['id'] as String,
      companyName: raw['company_name'] as String,
      role: raw['role'] as String,
      appliedDate: DateTime.parse(raw['applied_date'] as String),
      status: raw['status'] as String,
      notes: raw['notes'] as String?,
      // Memory mapping is handled separately or ignored if not present in the aggregate's raw row
      memory: [], 
    );
  }

  // --- Derived Capabilities (Calculated on Access) ---

  /// Capability 1: Time Awareness
  /// Derived strictly from strictly elapsed time.
  TemporalState get temporalState => TemporalPhysics.computeState(
        appliedDate: appliedDate,
        relativeTo: DateTime.now(), // Real-world time reference
      );

  /// Capability 2: Status With Consequences
  /// Evaluates the eligibility and lifecycle gates of the current status.
  StatusEligibility get eligibility => StatusConsequences.getEligibility(status);

  /// Capability 3: Focused Attention
  /// Determines if the application belongs in the user's primary cognitive scope.
  bool get isIncludedInDefaultScope => FocusedAttention.shouldIncludeInActiveSet(
        timeState: temporalState,
        eligibility: eligibility,
      );

  /// Capability 2 Bridge: Decay Enforcement
  /// Explicitly determines if the physics of time-decay should be operationally
  /// applied to this record.
  bool get isDecaying => StatusConsequences.shouldEnforceDecay(
        eligibility, 
        temporalState,
      );

  // --- Constraints ---
  // No repositories, no UI code, no persistence logic.
  // Equality and ToString could be added here for model hygiene, 
  // but logic is the priority.
}
