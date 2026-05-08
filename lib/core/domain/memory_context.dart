/// Domain model for Capability 4: Memory Without Burden.
/// 
/// Responsibility: Store unstructured contextual information tied to a record.
/// 
/// Non-Influence Guarantees:
/// 1. Temporal Isolation: Presence or content of memory NEVER alters [TemporalState].
/// 2. Status Isolation: Memory NEVER influences [StatusEligibility] or lifecycle gates.
/// 3. Attention Isolation: Memory NEVER expands the inclusion set of [FocusedAttention].
/// 4. Metric Isolation: Memory is NEVER factored into velocity or momentum scoring.
class MemoryContext {
  /// Unique identifier for the memory unit.
  final String id;

  /// The record ID this memory is bound to (Parent Containment).
  final String parentRecordId;

  /// The unstructured content (notes, links, raw thoughts).
  final String? content;

  /// Metadata for internal tracking, never exposed to behavior layers.
  final DateTime createdAt;
  final DateTime lastModified;

  const MemoryContext({
    required this.id,
    required this.parentRecordId,
    this.content,
    required this.createdAt,
    required this.lastModified,
  });

  /// Immutability Guard: Creates a new instance with updated content.
  /// 
  /// This enforces the rule that memory is only changed via explicit 
  /// user-initiated modification.
  MemoryContext copyWith({
    String? content,
    DateTime? lastModified,
  }) {
    return MemoryContext(
      id: id,
      parentRecordId: parentRecordId,
      content: content ?? this.content,
      createdAt: createdAt,
      lastModified: lastModified ?? DateTime.now(),
    );
  }

  /// Visibility Verification Rule.
  /// 
  /// Memory has no independent visibility. It is surfaced strictly through
  /// the successful resolution of its parent record.
  bool isVisibleInContext(bool isParentIncluded) {
    return isParentIncluded;
  }
}
