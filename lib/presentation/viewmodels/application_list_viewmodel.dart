import '../../core/domain/application_aggregate.dart';
import '../../core/domain/application_repository.dart';

/// ViewModel responsible for surfacing the Default Active Application list.
/// 
/// Responsibility: Fetch raw aggregates and apply the [FocusedAttention] 
/// inclusion and sorting rules.
/// 
/// Constraints:
/// - Presentation-Only: Contains no domain logic or persistence code.
/// - Rule-Consuming: Delegates all importance and age decisions to the [Application] aggregate.
/// - Stateless (Derived): Does not cache filtered results; computes them on-demand.
class ApplicationListViewModel {
  final ApplicationRepository _repository;
  
  List<Application> _allApplications = [];

  ApplicationListViewModel(this._repository);

  /// The complete set of application records retrieved from the repository.
  List<Application> get allApplications => List.unmodifiable(_allApplications);

  /// The "Default Active Set" of applications, filtered by [FocusedAttention] 
  /// and ordered by [TemporalPhysics] priority.
  /// 
  /// INVARIANTS:
  /// - Priority: newApp (0) < active (1) < aging (2).
  /// - Silence: Sorting and filtering is a passive property access; triggers no state mutation.
  /// - Access: Suppression is visual only; excluded records remain in [allApplications].
  List<Application> get activeApplications {
    return _allApplications
        .where((app) => app.isIncludedInDefaultScope)
        .toList()
      ..sort((a, b) {
        // First Sort: By Temporal State severity (index)
        // newApp (0) < active (1) < aging (2)
        final timeComparison = a.temporalState.index.compareTo(b.temporalState.index);
        if (timeComparison != 0) return timeComparison;

        // Second Sort: Recency within the same state
        return b.appliedDate.compareTo(a.appliedDate);
      });
  }

  /// The "History" set of applications, containing all records NOT in the focus set.
  /// 
  /// INVARIANTS:
  /// - Factual Complement: history = total - focus.
  /// - Order: Chronological recency (appliedDate descending).
  List<Application> get historyApplications {
    return _allApplications
        .where((app) => !app.isIncludedInDefaultScope)
        .toList()
      ..sort((a, b) => b.appliedDate.compareTo(a.appliedDate));
  }

  /// Refreshes the application data from the repository.
  Future<void> load() async {
    try {
      _allApplications = await _repository.getAll();
    } catch (e) {
      _allApplications = [];
      rethrow;
    }
  }

  /// Persists a new application silently.
  /// 
  /// Semantics: Factual insertion. Triggers no success messaging or celebrations.
  Future<void> createApplication(Map<String, dynamic> rawData) async {
    await _repository.create(rawData);
    await load();
  }

  /// Updates an existing application silently.
  /// 
  /// Semantics: State correction. Mutation never resets [appliedDate] or "refreshes" age
  /// unless the date itself is explicitly updated by the user.
  Future<void> updateApplication(String id, Map<String, dynamic> rawData) async {
    await _repository.update(id, rawData);
    await load();
  }

  /// Removes an application silently.
  /// 
  /// Semantics: Permanent resolution via removal. Selection must be handled by UI.
  Future<void> deleteApplication(String id) async {
    await _repository.delete(id);
    await load();
  }
}
