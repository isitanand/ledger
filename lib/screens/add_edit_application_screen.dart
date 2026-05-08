import 'package:flutter/material.dart';
import '../../models/application_model.dart';
import '../../core/services/application_repository.dart';

class AddEditApplicationScreen extends StatefulWidget {
  final ApplicationModel? application;

  const AddEditApplicationScreen({super.key, this.application});

  @override
  State<AddEditApplicationScreen> createState() => _AddEditApplicationScreenState();
}

class _AddEditApplicationScreenState extends State<AddEditApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyController = TextEditingController();
  final _roleController = TextEditingController();
  final _notesController = TextEditingController();
  
  DateTime _appliedDate = DateTime.now();
  String _status = 'applied';
  bool _isLoading = false;

  final _statusOptions = ['applied', 'interview', 'offer', 'rejected'];

  @override
  void initState() {
    super.initState();
    if (widget.application != null) {
      _companyController.text = widget.application!.companyName;
      _roleController.text = widget.application!.role;
      _notesController.text = widget.application!.notes ?? '';
      _appliedDate = widget.application!.appliedDate;
      _status = widget.application!.status;
    }
  }

  @override
  void dispose() {
    _companyController.dispose();
    _roleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveApplication() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final repository = ApplicationRepository();
      
      final app = ApplicationModel(
        // ID and CreatedAt are handled by the Repository/DB for new items,
        // but required by the Model. We pass existing values or place-holders.
        id: widget.application?.id ?? '', 
        userId: widget.application?.userId ?? '', 
        companyName: _companyController.text.trim(),
        role: _roleController.text.trim(),
        status: _status,
        appliedDate: _appliedDate,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        createdAt: widget.application?.createdAt ?? DateTime.now(), 
      );

      if (widget.application != null) {
        await repository.updateApplication(app);
      } else {
        await repository.addApplication(app);
      }

      if (mounted) {
        // Return true to signal the list to refresh.
        Navigator.of(context).pop(true); 
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _appliedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _appliedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.application != null ? 'Edit Application' : 'Add Application'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _companyController,
                decoration: const InputDecoration(
                  labelText: 'Company / Organization',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _roleController,
                decoration: const InputDecoration(
                  labelText: 'Role / Position',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: _statusOptions.map((s) => DropdownMenuItem(
                  value: s,
                  child: Text(s.toUpperCase()),
                )).toList(),
                onChanged: (value) => setState(() => _status = value!),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date Applied',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    "${_appliedDate.toLocal()}".split(' ')[0],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveApplication,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(widget.application != null ? 'Update Record' : 'Save Record'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
