import 'package:ledger/core/domain/application_aggregate.dart';

/// Persistence boundary for the Application aggregate root.
/// 
/// Responsibility: Retrieve and persist application record state, 
/// delegating the construction of the [Application] aggregate to the domain layer.
/// 
/// Constraints:
/// - Logic-Free: Performs zero calculation of Time Awareness or Status consequences.
/// - Raw Mapping: Maps persistence data (e.g. JSON/DB rows) directly to [Application] fields.
/// - Non-Filtering: Returns records as-is without applying Focused Attention predicates.
abstract class ApplicationRepository {
  /// Loads all application records.
  Future<List<Application>> getAll();

  /// Loads a single application record by its unique identifier.
  Future<Application?> getById(String id);

  /// Persists a new application.
  Future<void> create(Map<String, dynamic> rawData);

  /// Updates an existing application.
  Future<void> update(String id, Map<String, dynamic> rawData);

  /// Removes an application by its unique identifier.
  Future<void> delete(String id);
}
