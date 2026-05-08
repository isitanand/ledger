import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/domain/application_aggregate.dart';
import '../../core/domain/application_repository.dart';

/// Supabase-backed implementation of the [ApplicationRepository].
/// 
/// Responsibility: Execute persistence operations against the 'applications' table.
/// 
/// Constraints:
/// - Logic-Free: Performs no domain-level calculations (Time, Status, Attention).
/// - Pure Persistence: Focuses entirely on I/O and raw data mapping.
/// - Auth-Transparent: Relies on Supabase RLS (Row Level Security) for data isolation.
class SupabaseApplicationRepository implements ApplicationRepository {
  final _client = Supabase.instance.client;

  @override
  Future<List<Application>> getAll() async {
    // Note: No ordering or filtering logic is performed here.
    // The domain layer is responsible for any necessary sorting of the active set.
    final List<dynamic> response = await _client
        .from('applications')
        .select();

    return response
        .map((row) => Application.fromRaw(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Application?> getById(String id) async {
    final Map<String, dynamic>? response = await _client
        .from('applications')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    
    return Application.fromRaw(response);
  }

  @override
  Future<void> create(Map<String, dynamic> rawData) async {
    // Responsibility: Passively persist the raw data.
    // Logic: Database generated fields (id, created_at) and RLS (user_id) 
    // are handled by the Supabase infrastructure.
    await _client.from('applications').insert(rawData);
  }

  @override
  Future<void> update(String id, Map<String, dynamic> rawData) async {
    // Responsibility: Passively update the raw record.
    // Constraints: Pre-condition checks (Terminal vs Active) are handled 
    // by the domain aggregate BEFORE the repository is called.
    await _client
        .from('applications')
        .update(rawData)
        .eq('id', id);
  }

  @override
  Future<void> delete(String id) async {
    await _client
        .from('applications')
        .delete()
        .eq('id', id);
  }
}
