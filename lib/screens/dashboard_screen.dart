import 'package:flutter/material.dart';
import '../presentation/viewmodels/application_list_viewmodel.dart';
import '../infrastructure/repositories/supabase_application_repository.dart';
import '../core/domain/application_aggregate.dart';
import '../core/domain/temporal_physics.dart';
import '../core/domain/status_consequences.dart';
import '../presentation/widgets/application_form_dialog.dart';

/// The central hub of the Ledger application.
/// 
/// Implements the three-column mental model:
/// 1. Navigation Sidebar (Persistent)
/// 2. Application List (Focused Attention)
/// 3. Detail Panel (Contextual Memory)
/// Semantics Constraints:
/// - Selection Persistence: Selection must survive reloads and temporal decay.
/// - Silent Drift: Temporal changes update UI without animations or alerts.
/// - Input Parity: Identical behavior for mouse and keyboard.
enum AppSection { applications, history, settings }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final ApplicationListViewModel _viewModel;
  Application? _selectedApplication;
  AppSection _currentSection = AppSection.applications;
  bool _isViewingDetail = false;

  @override
  void initState() {
    super.initState();
    _viewModel = ApplicationListViewModel(SupabaseApplicationRepository());
    _loadData();
  }

  Future<void> _loadData() async {
    await _viewModel.load();
    if (mounted) setState(() {});
  }

  void _onSectionChanged(AppSection section) {
    setState(() {
      _currentSection = section;
      _isViewingDetail = false; // Reset mobile detail state
      // Rule: Selection is observational; switching sections doesn't clear it
      // unless it was cleared by removal.
    });
    // Rule: Close drawer immediately after selection
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _onSelectApplication(Application app) {
    setState(() {
      _selectedApplication = app;
      _isViewingDetail = true; // Trigger single-surface detail on mobile
    });
  }

  Future<void> _onCreate() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const ApplicationFormDialog(title: 'LOG NEW APPLICATION'),
    );

    if (result != null) {
      await _viewModel.createApplication(result);
      if (mounted) setState(() {});
    }
  }

  Future<void> _onEdit(Application app) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => ApplicationFormDialog(
        title: 'EDIT RECORD',
        initialData: {
          'company_name': app.companyName,
          'role': app.role,
          'status': app.status,
          'applied_date': app.appliedDate.toIso8601String(),
          'notes': app.notes,
        },
      ),
    );

    if (result != null) {
      await _viewModel.updateApplication(app.id, result);
      if (mounted) {
        setState(() {
          if (_selectedApplication?.id == app.id) {
            _selectedApplication = _viewModel.allApplications.firstWhere((a) => a.id == app.id);
          }
        });
      }
    }
  }

  Future<void> _onDelete(Application app) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Removal', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: const Text('This record will be permanently removed from the ledger.', style: TextStyle(fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('REMOVE', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await _viewModel.deleteApplication(app.id);
      if (mounted) {
        setState(() {
          if (_selectedApplication?.id == app.id) {
            _selectedApplication = null;
            _isViewingDetail = false;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB), // Off-white neutral surface
      drawer: isMobile 
          ? Drawer(
              width: 280,
              backgroundColor: const Color(0xFF0F1715),
              child: _SidebarNavigation(
                currentSection: _currentSection,
                onSectionChanged: _onSectionChanged,
              ),
            ) 
          : null,
      body: Row(
        children: [
          if (!isMobile) 
            _SidebarNavigation(
              currentSection: _currentSection,
              onSectionChanged: _onSectionChanged,
            ),
          
          Expanded(
            child: _buildMainContent(isMobile),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(bool isMobile) {
    // Mobile Single-Surface Mode: Detail View
    if (isMobile && _isViewingDetail && _selectedApplication != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF9FAFB),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
            onPressed: () => setState(() => _isViewingDetail = false),
          ),
          title: const Text(
            'DETAIL',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5, color: Color(0xFFADB5BD)),
          ),
          centerTitle: true,
        ),
        body: _DetailPanelColumn(
          application: _selectedApplication,
          onEdit: () => _onEdit(_selectedApplication!),
          onDelete: () => _onDelete(_selectedApplication!),
        ),
      );
    }

    switch (_currentSection) {
      case AppSection.applications:
        if (isMobile) {
          return _ApplicationListColumn(
            title: 'Focus',
            applications: _viewModel.activeApplications,
            selectedId: _selectedApplication?.id,
            onSelect: _onSelectApplication,
            onCreate: _onCreate,
            showMenuButton: true,
          );
        }
        return Row(
          children: [
            Expanded(
              flex: 4,
              child: _ApplicationListColumn(
                title: 'Focus',
                applications: _viewModel.activeApplications,
                selectedId: _selectedApplication?.id,
                onSelect: (app) => setState(() {
                  _selectedApplication = app;
                  _isViewingDetail = true;
                }),
                onCreate: _onCreate,
                showMenuButton: false,
              ),
            ),
            const VerticalDivider(width: 1, thickness: 1, color: Color(0xFFF1F3F5)),
            Expanded(
              flex: 7,
              child: _DetailPanelColumn(
                application: _selectedApplication,
                onEdit: () => _onEdit(_selectedApplication!),
                onDelete: () => _onDelete(_selectedApplication!),
              ),
            ),
          ],
        );
      case AppSection.history:
        return _buildHistoryView(isMobile);
      case AppSection.settings:
        return _buildSettingsView(isMobile);
    }
  }

  Widget _buildHistoryView(bool isMobile) {
    if (isMobile) {
      return _ApplicationListColumn(
        title: 'History',
        applications: _viewModel.historyApplications,
        selectedId: _selectedApplication?.id,
        onSelect: _onSelectApplication,
        onCreate: _onCreate,
        showMenuButton: true,
      );
    }
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: _ApplicationListColumn(
            title: 'History',
            applications: _viewModel.historyApplications,
            selectedId: _selectedApplication?.id,
            onSelect: (app) => setState(() {
              _selectedApplication = app;
              _isViewingDetail = true;
            }),
            onCreate: _onCreate,
            showMenuButton: false,
          ),
        ),
        const VerticalDivider(width: 1, thickness: 1, color: Color(0xFFF1F3F5)),
        Expanded(
          flex: 7,
          child: _DetailPanelColumn(
            application: _selectedApplication,
            onEdit: () => _onEdit(_selectedApplication!),
            onDelete: () => _onDelete(_selectedApplication!),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsView(bool isMobile) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: isMobile ? AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Color(0xFF1A1A1A)),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ) : null,
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.settings_outlined, size: 48, color: Color(0xFFDEE2E6)),
            SizedBox(height: 16),
            Text(
              'SETTINGS',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5, color: Color(0xFFADB5BD)),
            ),
            SizedBox(height: 8),
            Text(
              'System configuration is currently read-only.',
              style: TextStyle(fontSize: 13, color: Color(0xFFADB5BD)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarNavigation extends StatelessWidget {
  final AppSection currentSection;
  final ValueChanged<AppSection> onSectionChanged;

  const _SidebarNavigation({
    required this.currentSection,
    required this.onSectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0F1715), // Muted dark green (Structural only)
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 48),
            child: Text(
              'Ledger',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.8,
              ),
            ),
          ),
          _SidebarItem(
            icon: Icons.layers_outlined, 
            label: 'Applications', 
            isActive: currentSection == AppSection.applications,
            onTap: () => onSectionChanged(AppSection.applications),
          ),
          _SidebarItem(
            icon: Icons.archive_outlined, 
            label: 'History', 
            isActive: currentSection == AppSection.history,
            onTap: () => onSectionChanged(AppSection.history),
          ),
          _SidebarItem(
            icon: Icons.settings_outlined, 
            label: 'Settings', 
            isActive: currentSection == AppSection.settings,
            onTap: () => onSectionChanged(AppSection.settings),
          ),
          const Spacer(),
          // Structural Decoration: Subtle static gradient footer (non-interactive)
          Container(
            padding: const EdgeInsets.all(32.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF0F1715),
                  Colors.white.withOpacity(0.02),
                ],
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SYSTEM REALITY',
                  style: TextStyle(
                    color: Colors.white24,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'OBSERVATIONAL PROTOCOL v1.0',
                  style: TextStyle(
                    color: Colors.white10, 
                    fontSize: 9, 
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon, 
    required this.label, 
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isActive ? Colors.white.withOpacity(0.05) : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  icon, 
                  color: isActive ? Colors.white : Colors.white24, 
                  size: 18,
                ),
                const SizedBox(width: 16),
                Text(
                  label,
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.white24,
                    fontSize: 14,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ApplicationListColumn extends StatelessWidget {
  final String title;
  final List<Application> applications;
  final String? selectedId;
  final ValueChanged<Application> onSelect;
  final VoidCallback onCreate;
  final bool showMenuButton;

  const _ApplicationListColumn({
    required this.title,
    required this.applications,
    required this.selectedId,
    required this.onSelect,
    required this.onCreate,
    required this.showMenuButton,
  });

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = MediaQuery.sizeOf(context).width < 600 ? 24.0 : 32.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(horizontalPadding, 48, horizontalPadding, 32),
          child: Row(
            children: [
              if (showMenuButton)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: IconButton(
                    onPressed: () => Scaffold.of(context).openDrawer(),
                    icon: const Icon(Icons.menu, size: 24, color: Color(0xFF1A1A1A)),
                    tooltip: 'Open Menu',
                  ),
                ),
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const Spacer(),
              if (title == 'Focus') 
                IconButton(
                  onPressed: onCreate,
                  icon: const Icon(Icons.add, size: 20, color: Color(0xFF1A1A1A)),
                  tooltip: 'New Record',
                ),
              if (applications.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F3F5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${applications.length}',
                    style: const TextStyle(
                      fontSize: 11, 
                      fontWeight: FontWeight.w800, 
                      color: Color(0xFF495057),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: applications.isEmpty
              ? _EmptyStatePlaceholder(
                  message: title == 'Focus' 
                    ? 'No applications currently require attention.' 
                    : 'No historical records found.'
                )
              : ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding / 2),
                  itemCount: applications.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final app = applications[index];
                    final isSelected = app.id == selectedId;
                    return _ApplicationListTile(
                      application: app,
                      isSelected: isSelected,
                      onTap: () => onSelect(app),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _EmptyStatePlaceholder extends StatelessWidget {
  final String message;
  const _EmptyStatePlaceholder({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFFADB5BD),
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'The ledger maintains a factual record of all system interactions.',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFFDEE2E6),
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplicationListTile extends StatelessWidget {
  final Application application;
  final bool isSelected;
  final VoidCallback onTap;

  const _ApplicationListTile({
    required this.application,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? const Color(0xFFE9ECEF) : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: isSelected 
              ? [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 8))]
              : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                application.companyName,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: Color(0xFF1A1A1A),
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                application.role,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF868E96),
                ),
              ),
              const SizedBox(height: 20),
              _TemporalBadge(state: application.temporalState),
            ],
          ),
        ),
      ),
    );
  }
}

class _TemporalBadge extends StatelessWidget {
  final TemporalState state;

  const _TemporalBadge({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        state.name.toUpperCase(),
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: Color(0xFF868E96),
        ),
      ),
    );
  }
}

class _DetailPanelColumn extends StatelessWidget {
  final Application? application;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _DetailPanelColumn({
    this.application,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (application == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.layers_outlined, size: 48, color: Color(0xFFDEE2E6)),
            SizedBox(height: 16),
            Text(
              'SELECT RECORD',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5, color: Color(0xFFADB5BD)),
            ),
            SizedBox(height: 8),
            Text(
              'Select an application to resolve detail context.',
              style: TextStyle(color: Color(0xFFADB5BD), fontSize: 13),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = constraints.maxWidth < 600 ? 24.0 : 64.0;
        final verticalPadding = constraints.maxWidth < 600 ? 32.0 : 64.0;

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: verticalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          application!.companyName,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A1A),
                            letterSpacing: -1.0,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          application!.role,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF495057),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: onEdit, 
                            icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF495057)),
                          ),
                          IconButton(
                            onPressed: onDelete, 
                            icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _StatusIndicator(status: application!.status),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 48),
              const Divider(height: 1, thickness: 1, color: Color(0xFFF1F3F5)),
              const SizedBox(height: 48),
              _DetailField(
                label: 'DATE APPLIED', 
                value: application!.appliedDate.toIso8601String().split('T')[0],
              ),
              const SizedBox(height: 40),
              _DetailField(
                label: 'LOGGED CONTEXT', 
                value: application!.notes ?? 'No context recorded for this record.', 
                isLarge: true,
              ),
              const SizedBox(height: 40),
              _DetailField(
                label: 'TEMPORAL STATE', 
                value: 'This record is currently ${application!.temporalState.name.toUpperCase()}.',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  final String status;

  const _StatusIndicator({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE9ECEF), width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: Color(0xFF212529),
        ),
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  final String label;
  final String value;
  final bool isLarge;

  const _DetailField({required this.label, required this.value, this.isLarge = false});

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
            letterSpacing: 1.5,
            color: Color(0xFFADB5BD),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          value,
          style: TextStyle(
            fontSize: isLarge ? 15 : 16,
            height: 1.6,
            fontWeight: isLarge ? FontWeight.w400 : FontWeight.w500,
            color: const Color(0xFF212529),
          ),
        ),
      ],
    );
  }
}
