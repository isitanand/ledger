/// Domain model representing a job or internship application.
/// 
/// This is the core data structure for the Ledger application.
class ApplicationModel {
  final String id;
  final String userId; // Encapsulates ownership
  final String companyName;
  final String role;
  
  /// Status of the application. 
  /// Values enforced by DB constraint: 'applied', 'interview', 'offer', 'rejected'
  final String status; 
  
  final DateTime appliedDate;
  final String? notes; // Optional context
  final DateTime createdAt; // Audit field

  ApplicationModel({
    required this.id,
    required this.userId,
    required this.companyName,
    required this.role,
    required this.status,
    required this.appliedDate,
    this.notes,
    required this.createdAt,
  });

  /// Factory constructor for deserializing JSON from Supabase.
  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      companyName: json['company_name'] as String,
      role: json['role'] as String,
      status: json['status'] as String,
      appliedDate: DateTime.parse(json['applied_date'] as String),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Serializes the model for database operations.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'company_name': companyName,
      'role': role,
      'status': status,
      'applied_date': appliedDate.toIso8601String(),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
