import 'package:flutter/material.dart';

/// A neutral, factual form for creating or editing application data.
/// 
/// Responsibility: Capture raw data fields without emotional framing
/// or productivity tracking.
class ApplicationFormDialog extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final String title;

  const ApplicationFormDialog({
    super.key,
    this.initialData,
    required this.title,
  });

  @override
  State<ApplicationFormDialog> createState() => _ApplicationFormDialogState();
}

class _ApplicationFormDialogState extends State<ApplicationFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _companyController;
  late final TextEditingController _roleController;
  late final TextEditingController _notesController;
  late String _status;
  late DateTime _appliedDate;

  @override
  void initState() {
    super.initState();
    _companyController = TextEditingController(text: widget.initialData?['company_name'] ?? '');
    _roleController = TextEditingController(text: widget.initialData?['role'] ?? '');
    _notesController = TextEditingController(text: widget.initialData?['notes'] ?? '');
    _status = widget.initialData?['status'] ?? 'applied';
    _appliedDate = widget.initialData?['applied_date'] != null 
        ? DateTime.parse(widget.initialData!['applied_date']) 
        : DateTime.now();
  }

  @override
  void dispose() {
    _companyController.dispose();
    _roleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop({
        'company_name': _companyController.text.trim(),
        'role': _roleController.text.trim(),
        'status': _status,
        'applied_date': _appliedDate.toIso8601String(),
        'notes': _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(32),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 32),
              _FormField(
                label: 'COMPANY',
                child: TextFormField(
                  controller: _companyController,
                  decoration: const InputDecoration(hintText: 'e.g. Acme Corp'),
                  validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                ),
              ),
              const SizedBox(height: 24),
              _FormField(
                label: 'ROLE',
                child: TextFormField(
                  controller: _roleController,
                  decoration: const InputDecoration(hintText: 'e.g. Software Engineer'),
                  validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _FormField(
                      label: 'STATUS',
                      child: DropdownButtonFormField<String>(
                        value: _status,
                        items: const [
                          DropdownMenuItem(value: 'applied', child: Text('Applied')),
                          DropdownMenuItem(value: 'interview', child: Text('Interview')),
                          DropdownMenuItem(value: 'offer', child: Text('Offer')),
                          DropdownMenuItem(value: 'rejected', child: Text('Rejected')),
                        ],
                        onChanged: (v) => setState(() => _status = v!),
                        decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _FormField(
                      label: 'DATE',
                      child: InkWell(
                        onTap: () async {
                          // Note: applied_date is immutable in domain, but creation allows setting it.
                          // Edits only allowed if domain rules permit (not enforced in UI layer yet).
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _appliedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) setState(() => _appliedDate = date);
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12)),
                          child: Text(_appliedDate.toIso8601String().split('T')[0]),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _FormField(
                label: 'NOTES',
                child: TextFormField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: const InputDecoration(hintText: 'Provide factual context...'),
                ),
              ),
              const SizedBox(height: 48),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('CANCEL', style: TextStyle(color: Color(0xFFADB5BD), fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A1A1A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('SAVE RECORD', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final Widget child;

  const _FormField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: Color(0xFFADB5BD),
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}
