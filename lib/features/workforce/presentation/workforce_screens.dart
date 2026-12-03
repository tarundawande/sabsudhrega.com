import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/features/workforce/data/workforce_repository.dart';
import 'package:sabsudhrega_frontend/features/workforce/domain/workforce_models.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class CompanyWorkforceScreen extends StatefulWidget {
  const CompanyWorkforceScreen({
    super.key,
    this.initialTab = 0,
    this.companyId = 'demo_business',
  });

  final int initialTab;
  final String companyId;

  @override
  State<CompanyWorkforceScreen> createState() => _CompanyWorkforceScreenState();
}

class _CompanyWorkforceScreenState extends State<CompanyWorkforceScreen>
    with SingleTickerProviderStateMixin {
  late final WorkforceRepository _repository;
  late int _tab;
  late Future<WorkforceSnapshot> _snapshot;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _repository = WorkforceRepository(companyId: widget.companyId);
    _tab = widget.initialTab;
    _tabController = TabController(length: 5, vsync: this, initialIndex: _tab);
    _snapshot = _repository.load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _refresh() => setState(() => _snapshot = _repository.load());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.companyWorkforceTitle),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          onTap: (value) => setState(() => _tab = value),
          tabs: [
            Tab(text: l10n.workforceOverviewTitle),
            Tab(text: l10n.workforceTeamTitle),
            Tab(text: l10n.workforceWorkOrdersTitle),
            Tab(text: l10n.workforceAttendanceTitle),
            Tab(text: l10n.workforcePerformanceTitle),
          ],
        ),
      ),
      body: FutureBuilder<WorkforceSnapshot>(
        future: _snapshot,
        builder: (context, state) {
          if (!state.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = state.data!;
          return IndexedStack(
            index: _tab,
            children: [
              _Overview(snapshot: data),
              _TeamTab(
                repository: _repository,
                snapshot: data,
                onChanged: _refresh,
              ),
              _WorkOrdersTab(
                repository: _repository,
                snapshot: data,
                onChanged: _refresh,
              ),
              _AttendanceTab(
                repository: _repository,
                snapshot: data,
                onChanged: _refresh,
              ),
              _PerformanceTab(snapshot: data),
            ],
          );
        },
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.snapshot});

  final WorkforceSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final activeJobs = snapshot.jobs
        .where((job) => !_terminal(job.status))
        .length;
    final overdue = snapshot.jobs.where((job) => job.priority == 'High').length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _DemoWorkforceNotice(),
        const SizedBox(height: 12),
        _MetricGrid(
          values: [
            (
              '${snapshot.employees.where((item) => item.active).length}',
              _wf(context, 'Active employees', 'सक्रिय कर्मचारी'),
            ),
            ('$activeJobs', _wf(context, 'Active jobs', 'सक्रिय काम')),
            (
              '$overdue',
              _wf(context, 'High-priority jobs', 'उच्च प्राथमिकता वाले काम'),
            ),
            (
              '${snapshot.jobs.where((job) => job.status == WorkforceJobStatus.closed).length}',
              _wf(context, 'Closed jobs', 'बंद काम'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          _wf(context, 'Operations workflow', 'ऑपरेशंस वर्कफ़्लो'),
          style: _sectionStyle,
        ),
        const SizedBox(height: 8),
        ...snapshot.jobs.take(3).map((job) => _JobSummary(job: job)),
      ],
    );
  }
}

class _TeamTab extends StatefulWidget {
  const _TeamTab({
    required this.repository,
    required this.snapshot,
    required this.onChanged,
  });

  final WorkforceRepository repository;
  final WorkforceSnapshot snapshot;
  final VoidCallback onChanged;

  @override
  State<_TeamTab> createState() => _TeamTabState();
}

class _TeamTabState extends State<_TeamTab> {
  String query = '';
  bool activeOnly = false;
  late List<WorkforceEmployee> _employees;

  @override
  void initState() {
    super.initState();
    _employees = [...widget.snapshot.employees];
  }

  @override
  Widget build(BuildContext context) {
    final employees = _employees.where((employee) {
      final matchesQuery =
          '${employee.name} ${employee.employeeId} ${employee.branch}'
              .toLowerCase()
              .contains(query.toLowerCase());
      return matchesQuery && (!activeOnly || employee.active);
    }).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: _wf(
              context,
              'Search name, employee ID or branch',
              'नाम, कर्मचारी आईडी या शाखा खोजें',
            ),
          ),
          onChanged: (value) => setState(() => query = value),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(
            _wf(context, 'Active employees only', 'केवल सक्रिय कर्मचारी'),
          ),
          value: activeOnly,
          onChanged: (value) => setState(() => activeOnly = value),
        ),
        ...employees.map(
          (employee) => _EmployeeCard(
            employee: employee,
            onTap: () => Navigator.of(context)
                .push(
                  MaterialPageRoute(
                    builder: (_) => WorkforceEmployeeDetailScreen(
                      employee: employee,
                      repository: widget.repository,
                    ),
                  ),
                )
                .then((_) => widget.onChanged()),
          ),
        ),
        if (employees.isEmpty)
          _EmptyWorkforceState(
            message: _wf(
              context,
              'No employees match these filters.',
              'इन फ़िल्टर से कोई कर्मचारी नहीं मिला।',
            ),
          ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.brand,
              foregroundColor: Colors.white,
            ),
            onPressed: () => _addEmployee(context),
            icon: const Icon(Icons.person_add_alt_1),
            label: Text(_wf(context, 'Add employee', 'कर्मचारी जोड़ें')),
          ),
        ),
      ],
    );
  }

  Future<void> _addEmployee(BuildContext context) async {
    final employee = await Navigator.of(context).push<WorkforceEmployee>(
      MaterialPageRoute(
        builder: (_) =>
            AddWorkforceEmployeeScreen(repository: widget.repository),
      ),
    );
    if (employee != null && mounted) {
      setState(() => _employees = [..._employees, employee]);
    }
  }
}

class AddWorkforceEmployeeScreen extends StatefulWidget {
  const AddWorkforceEmployeeScreen({super.key, required this.repository});

  final WorkforceRepository repository;

  @override
  State<AddWorkforceEmployeeScreen> createState() =>
      _AddWorkforceEmployeeScreenState();
}

class _AddWorkforceEmployeeScreenState
    extends State<AddWorkforceEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _designation = TextEditingController(text: 'Technician');

  @override
  void dispose() {
    _name.dispose();
    _designation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_wf(context, 'Add employee', 'कर्मचारी जोड़ें')),
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _DemoWorkforceNotice(),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(
              labelText: _wf(context, 'Full name', 'पूरा नाम'),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? _wf(context, 'Enter a full name', 'पूरा नाम दर्ज करें')
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _designation,
            decoration: InputDecoration(
              labelText: _wf(context, 'Designation', 'पदनाम'),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? _wf(context, 'Enter a designation', 'पदनाम दर्ज करें')
                : null,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: Text(_wf(context, 'Save employee', 'कर्मचारी सेव करें')),
          ),
        ],
      ),
    ),
  );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final employee = WorkforceEmployee(
      id: 'employee-${DateTime.now().millisecondsSinceEpoch}',
      companyId: widget.repository.companyId,
      name: _name.text.trim(),
      mobile: '+919000000000',
      email: 'new.employee@demo.example.com',
      employeeId: 'EMP-${1000 + DateTime.now().second}',
      designation: _designation.text.trim(),
      department: 'Field Service',
      branch: 'Kothrud Branch',
      serviceCategories: const ['General service'],
      skills: const [],
      certifications: const [],
      joiningDate: DateTime.now().toIso8601String().split('T').first,
      employmentType: EmploymentType.fullTime,
      serviceLocations: const ['Pune'],
      availability: 'To be scheduled',
      emergencyContact: 'Not provided',
      internalNotes: 'Added in local demo.',
      role: WorkforceRole.technician,
      active: true,
      rating: 0,
      completedJobs: 0,
      pendingJobs: 0,
    );
    await widget.repository.addEmployee(employee);
    if (mounted) Navigator.of(context).pop(employee);
  }
}

class WorkforceEmployeeDetailScreen extends StatefulWidget {
  const WorkforceEmployeeDetailScreen({
    super.key,
    required this.employee,
    required this.repository,
  });

  final WorkforceEmployee employee;
  final WorkforceRepository repository;

  @override
  State<WorkforceEmployeeDetailScreen> createState() =>
      _WorkforceEmployeeDetailScreenState();
}

class _WorkforceEmployeeDetailScreenState
    extends State<WorkforceEmployeeDetailScreen> {
  late WorkforceEmployee employee;

  @override
  void initState() {
    super.initState();
    employee = widget.employee;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(employee.name),
        actions: [
          IconButton(
            tooltip: 'Edit employee',
            onPressed: () async {
              final updated = await Navigator.of(context)
                  .push<WorkforceEmployee>(
                    MaterialPageRoute(
                      builder: (_) => EditWorkforceEmployeeScreen(
                        repository: widget.repository,
                        employee: employee,
                      ),
                    ),
                  );
              if (updated != null && mounted) {
                setState(() => employee = updated);
              }
            },
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _DemoWorkforceNotice(),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(child: Text(employee.name.substring(0, 1))),
            title: Text(employee.designation),
            subtitle: Text('${employee.employeeId} · ${employee.department}'),
            trailing: Switch.adaptive(
              value: employee.active,
              onChanged: (value) async {
                await widget.repository.setEmployeeActive(employee.id, value);
                setState(() => employee = employee.copyWith(active: value));
              },
            ),
          ),
          _detail('Contact', '${employee.mobile}\n${employee.email}'),
          _detail(
            'Branch and areas',
            '${employee.branch}\n${employee.serviceLocations.join(', ')}',
          ),
          _detail(
            'Skills',
            employee.skills.isEmpty
                ? 'No skills recorded'
                : employee.skills.join(', '),
          ),
          _detail(
            'Certifications',
            employee.certifications.isEmpty
                ? 'No certifications recorded'
                : employee.certifications.join(', '),
          ),
          _detail('Availability', employee.availability),
          _detail(
            'Joining date and employment',
            '${employee.joiningDate} · ${employee.employmentType.name}',
          ),
          _detail(
            'Performance',
            '${employee.completedJobs} completed · ${employee.pendingJobs} pending · ${employee.rating.toStringAsFixed(1)} rating',
          ),
          _detail('Emergency contact', employee.emergencyContact),
          _detail(
            'Role permissions',
            '${employee.role.name}\nDemo permission checks are enforced locally; production enforcement belongs on the backend.',
          ),
        ],
      ),
    );
  }

  Widget _detail(String title, String value) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    ),
  );
}

class EditWorkforceEmployeeScreen extends StatefulWidget {
  const EditWorkforceEmployeeScreen({
    super.key,
    required this.repository,
    required this.employee,
  });

  final WorkforceRepository repository;
  final WorkforceEmployee employee;

  @override
  State<EditWorkforceEmployeeScreen> createState() =>
      _EditWorkforceEmployeeScreenState();
}

class _EditWorkforceEmployeeScreenState
    extends State<EditWorkforceEmployeeScreen> {
  late final TextEditingController _name;
  late final TextEditingController _designation;
  late final TextEditingController _branch;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.employee.name);
    _designation = TextEditingController(text: widget.employee.designation);
    _branch = TextEditingController(text: widget.employee.branch);
  }

  @override
  void dispose() {
    _name.dispose();
    _designation.dispose();
    _branch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_wf(context, 'Edit employee', 'कर्मचारी संपादित करें')),
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextFormField(
          controller: _name,
          decoration: InputDecoration(
            labelText: _wf(context, 'Full name', 'पूरा नाम'),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _designation,
          decoration: InputDecoration(
            labelText: _wf(context, 'Designation', 'पदनाम'),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _branch,
          decoration: InputDecoration(
            labelText: _wf(context, 'Branch', 'शाखा'),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save_outlined),
          label: Text(_wf(context, 'Save changes', 'बदलाव सेव करें')),
        ),
      ],
    ),
  );

  Future<void> _save() async {
    final updated = widget.employee.copyWith(
      name: _name.text.trim().isEmpty
          ? widget.employee.name
          : _name.text.trim(),
      designation: _designation.text.trim().isEmpty
          ? widget.employee.designation
          : _designation.text.trim(),
      branch: _branch.text.trim().isEmpty
          ? widget.employee.branch
          : _branch.text.trim(),
    );
    await widget.repository.updateEmployee(updated);
    if (mounted) Navigator.of(context).pop(updated);
  }
}

class _WorkOrdersTab extends StatelessWidget {
  const _WorkOrdersTab({
    required this.repository,
    required this.snapshot,
    required this.onChanged,
  });

  final WorkforceRepository repository;
  final WorkforceSnapshot snapshot;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _DemoWorkforceNotice(),
        const SizedBox(height: 12),
        ...snapshot.jobs.map(
          (job) => _JobSummary(
            job: job,
            onTap: () => Navigator.of(context)
                .push(
                  MaterialPageRoute(
                    builder: (_) => WorkforceJobDetailScreen(
                      repository: repository,
                      job: job,
                    ),
                  ),
                )
                .then((_) => onChanged()),
          ),
        ),
      ],
    );
  }
}

class WorkforceJobDetailScreen extends StatefulWidget {
  const WorkforceJobDetailScreen({
    super.key,
    required this.repository,
    required this.job,
  });

  final WorkforceRepository repository;
  final WorkforceJob job;

  @override
  State<WorkforceJobDetailScreen> createState() =>
      _WorkforceJobDetailScreenState();
}

class _WorkforceJobDetailScreenState extends State<WorkforceJobDetailScreen> {
  late WorkforceJob job;

  @override
  void initState() {
    super.initState();
    job = widget.job;
  }

  @override
  Widget build(BuildContext context) {
    final employees = <WorkforceEmployee>[];
    return Scaffold(
      appBar: AppBar(title: Text(job.id)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _detail(
            _wf(context, 'Customer and location', 'ग्राहक और स्थान'),
            '${job.customerName}\n${job.customerAddress}',
          ),
          _detail(
            _wf(context, 'Service and equipment', 'सेवा और उपकरण'),
            '${job.category}\n${job.equipment}',
          ),
          _detail(
            _wf(context, 'Schedule and priority', 'शेड्यूल और प्राथमिकता'),
            '${job.scheduledDate} - ${job.expectedCompletion}\n${job.priority} ${_wf(context, 'priority', 'प्राथमिकता')}',
          ),
          _detail(
            _wf(context, 'Required skills', 'आवश्यक कौशल'),
            job.requiredSkills.join(', '),
          ),
          _detail(_wf(context, 'Instructions', 'निर्देश'), job.instructions),
          if (job.progressNotes.isNotEmpty)
            _detail(
              _wf(context, 'Progress update', 'प्रगति अपडेट'),
              job.progressNotes,
            ),
          _detail(
            _wf(context, 'Assigned technicians', 'सौंपे गए तकनीशियन'),
            job.assignedTechnicianIds.isEmpty
                ? _wf(context, 'Unassigned', 'असाइन नहीं किया गया')
                : job.assignedTechnicianIds.join(', '),
          ),
          _detail(
            _wf(context, 'Status timeline', 'स्थिति समयरेखा'),
            job.statusHistory.join(' → '),
          ),
          if (job.status == WorkforceJobStatus.awaitingApproval)
            FilledButton.icon(
              onPressed: () async {
                final approved = await widget.repository.approveJob(job.id);
                if (mounted) setState(() => job = approved);
              },
              icon: const Icon(Icons.verified_outlined),
              label: Text(
                _wf(
                  context,
                  'Approve and close job',
                  'अनुमोदित करके काम बंद करें',
                ),
              ),
            ),
          if (job.status == WorkforceJobStatus.unassigned ||
              job.status == WorkforceJobStatus.cancelled)
            FilledButton.icon(
              onPressed: () => _assign(context),
              icon: const Icon(Icons.assignment_ind_outlined),
              label: Text(
                job.status == WorkforceJobStatus.cancelled
                    ? _wf(context, 'Reassign technician', 'तकनीशियन फिर सौंपें')
                    : _wf(context, 'Assign technician', 'तकनीशियन सौंपें'),
              ),
            ),
          if (employees.isNotEmpty) const SizedBox.shrink(),
        ],
      ),
    );
  }

  Future<void> _assign(BuildContext context) async {
    final employees = await widget.repository.employees();
    final technicians = employees
        .where((item) => item.active && item.role == WorkforceRole.technician)
        .toList();
    if (!context.mounted) return;
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: technicians
            .map(
              (item) => ListTile(
                title: Text(item.name),
                subtitle: Text(item.branch),
                onTap: () => Navigator.pop(context, item.id),
              ),
            )
            .toList(),
      ),
    );
    if (selected == null) return;
    final assigned = await widget.repository.assignJob(
      jobId: job.id,
      technicianId: selected,
      actorRole: 'companyAdmin',
    );
    if (mounted) setState(() => job = assigned);
  }

  Widget _detail(String title, String value) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    ),
  );
}

class _AttendanceTab extends StatefulWidget {
  const _AttendanceTab({
    required this.repository,
    required this.snapshot,
    required this.onChanged,
  });

  final WorkforceRepository repository;
  final WorkforceSnapshot snapshot;
  final VoidCallback onChanged;

  @override
  State<_AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<_AttendanceTab> {
  late List<WorkforceAttendance> _attendance;

  @override
  void initState() {
    super.initState();
    _attendance = [...widget.snapshot.attendance];
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _DemoWorkforceNotice(),
        const SizedBox(height: 12),
        ...widget.snapshot.employees.map(
          (employee) => Card(
            child: ListTile(
              title: Text(employee.name),
              subtitle: Text('${employee.branch} · ${employee.availability}'),
              trailing: OutlinedButton(
                onPressed: () async {
                  final record = await widget.repository.checkIn(employee.id);
                  if (mounted) {
                    setState(() => _attendance = [..._attendance, record]);
                  }
                },
                child: Text(_wf(context, 'Check in', 'चेक इन')),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '${_wf(context, 'Attendance records', 'उपस्थिति रिकॉर्ड')}: ${_attendance.length}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _PerformanceTab extends StatelessWidget {
  const _PerformanceTab({required this.snapshot});

  final WorkforceSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final completed = snapshot.jobs
        .where(
          (job) =>
              job.status == WorkforceJobStatus.completed ||
              job.status == WorkforceJobStatus.closed,
        )
        .length;
    final total = snapshot.jobs.length;
    final onTime = total == 0 ? 0 : ((completed / total) * 100).round();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _DemoWorkforceNotice(),
        const SizedBox(height: 12),
        _MetricGrid(
          values: [
            ('$total', _wf(context, 'Tracked jobs', 'ट्रैक किए गए काम')),
            ('$completed', _wf(context, 'Completed jobs', 'पूरे किए गए काम')),
            ('$onTime%', _wf(context, 'Completion rate', 'पूरा होने की दर')),
            (
              '${snapshot.employees.fold<int>(0, (sum, item) => sum + item.pendingJobs)}',
              _wf(context, 'Pending workload', 'लंबित कार्यभार'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          _wf(context, 'Technician workload', 'तकनीशियन कार्यभार'),
          style: _sectionStyle,
        ),
        ...snapshot.employees.map(
          (employee) => ListTile(
            title: Text(employee.name),
            subtitle: Text(
              '${employee.completedJobs} ${_wf(context, 'completed', 'पूरे')} · ${employee.pendingJobs} ${_wf(context, 'pending', 'लंबित')}',
            ),
            trailing: Text(employee.rating.toStringAsFixed(1)),
          ),
        ),
      ],
    );
  }
}

class TechnicianWorkforceJobsScreen extends StatefulWidget {
  const TechnicianWorkforceJobsScreen({super.key, this.technicianId = ''});

  final String technicianId;

  @override
  State<TechnicianWorkforceJobsScreen> createState() =>
      _TechnicianWorkforceJobsScreenState();
}

class _TechnicianWorkforceJobsScreenState
    extends State<TechnicianWorkforceJobsScreen> {
  final WorkforceRepository repository = WorkforceRepository();
  late Future<List<WorkforceJob>> jobs;
  List<WorkforceJob>? _visibleJobs;

  @override
  void initState() {
    super.initState();
    jobs = repository.jobsForTechnician(widget.technicianId);
  }

  Future<void> refresh() async {
    final updated = await repository.jobsForTechnician(widget.technicianId);
    if (mounted) {
      setState(() {
        _visibleJobs = updated;
        jobs = Future<List<WorkforceJob>>.value(updated);
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_wf(context, 'Assigned workforce jobs', 'सौंपे गए कार्य')),
    ),
    body: FutureBuilder<List<WorkforceJob>>(
      future: jobs,
      builder: (context, state) {
        if (!state.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final visibleJobs = _visibleJobs ?? state.data!;
        if (visibleJobs.isEmpty) {
          return _EmptyWorkforceState(
            message: _wf(
              context,
              'No jobs are assigned to you.',
              'आपको कोई कार्य नहीं सौंपा गया है।',
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: visibleJobs
              .map(
                (job) => _TechnicianJobCard(
                  job: job,
                  repository: repository,
                  onChanged: refresh,
                ),
              )
              .toList(),
        );
      },
    ),
  );
}

class _TechnicianJobCard extends StatelessWidget {
  const _TechnicianJobCard({
    required this.job,
    required this.repository,
    required this.onChanged,
  });

  final WorkforceJob job;
  final WorkforceRepository repository;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              job.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text('${job.customerName} · ${job.customerAddress}'),
            Text(
              '${job.scheduledDate} · ${job.priority} ${_wf(context, 'priority', 'प्राथमिकता')}',
            ),
            const SizedBox(height: 8),
            Text(
              _statusLabel(context, job.status),
              style: const TextStyle(color: AppColors.brand),
            ),
            if (job.progressNotes.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '${_wf(context, 'Progress', 'प्रगति')}: ${job.progressNotes}',
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (job.status == WorkforceJobStatus.assigned)
                  OutlinedButton(
                    onPressed: () async {
                      await repository.updateJobStatus(
                        jobId: job.id,
                        status: WorkforceJobStatus.accepted,
                        actorRole: 'technician',
                      );
                      onChanged();
                    },
                    child: Text(_wf(context, 'Accept', 'स्वीकार करें')),
                  ),
                if (job.status == WorkforceJobStatus.assigned)
                  TextButton(
                    onPressed: () => _reject(context),
                    child: Text(_wf(context, 'Reject', 'अस्वीकार करें')),
                  ),
                if (job.status == WorkforceJobStatus.accepted)
                  FilledButton(
                    onPressed: () async {
                      await repository.updateJobStatus(
                        jobId: job.id,
                        status: WorkforceJobStatus.workStarted,
                        actorRole: 'technician',
                      );
                      onChanged();
                    },
                    child: Text(_wf(context, 'Start work', 'काम शुरू करें')),
                  ),
                if (job.status == WorkforceJobStatus.workStarted)
                  FilledButton(
                    onPressed: () => _progress(context),
                    child: Text(
                      _wf(context, 'Update progress', 'प्रगति अपडेट करें'),
                    ),
                  ),
                if (job.status == WorkforceJobStatus.workStarted ||
                    job.status == WorkforceJobStatus.inProgress)
                  FilledButton(
                    onPressed: () => _report(context),
                    child: Text(
                      _wf(context, 'Submit report', 'रिपोर्ट जमा करें'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _report(BuildContext context) async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            WorkforceReportScreen(repository: repository, jobId: job.id),
      ),
    );
    if (submitted == true) onChanged();
  }

  Future<void> _progress(BuildContext context) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            WorkforceProgressScreen(repository: repository, jobId: job.id),
      ),
    );
    if (saved == true) onChanged();
  }

  Future<void> _reject(BuildContext context) async {
    final reason = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_wf(dialogContext, 'Reject job', 'कार्य अस्वीकार करें')),
        content: TextField(
          controller: reason,
          autofocus: true,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: _wf(
              dialogContext,
              'Rejection reason',
              'अस्वीकृति का कारण',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_wf(dialogContext, 'Cancel', 'रद्द करें')),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, reason.text.trim().isNotEmpty),
            child: Text(
              _wf(
                dialogContext,
                'Confirm rejection',
                'अस्वीकृति की पुष्टि करें',
              ),
            ),
          ),
        ],
      ),
    );
    final value = reason.text.trim();
    if (confirmed != true || value.isEmpty) return;
    await repository.updateJobStatus(
      jobId: job.id,
      status: WorkforceJobStatus.cancelled,
      actorRole: 'technician',
      reason: value,
    );
    onChanged();
  }
}

class WorkforceProgressScreen extends StatefulWidget {
  const WorkforceProgressScreen({
    super.key,
    required this.repository,
    required this.jobId,
  });

  final WorkforceRepository repository;
  final String jobId;

  @override
  State<WorkforceProgressScreen> createState() =>
      _WorkforceProgressScreenState();
}

class _WorkforceProgressScreenState extends State<WorkforceProgressScreen> {
  final _notes = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_wf(context, 'Update progress', 'प्रगति अपडेट करें')),
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _DemoWorkforceNotice(),
        const SizedBox(height: 16),
        TextField(
          controller: _notes,
          maxLines: 5,
          autofocus: true,
          decoration: InputDecoration(
            labelText: _wf(context, 'Progress details', 'प्रगति का विवरण'),
            hintText: _wf(
              context,
              'Describe work completed so far',
              'अब तक पूरे हुए काम का विवरण दें',
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save_outlined),
          label: Text(_wf(context, 'Save progress', 'प्रगति सेव करें')),
        ),
      ],
    ),
  );

  Future<void> _save() async {
    final notes = _notes.text.trim();
    if (notes.isEmpty) return;
    await widget.repository.updateProgress(jobId: widget.jobId, notes: notes);
    if (mounted) Navigator.of(context).pop(true);
  }
}

class WorkforceReportScreen extends StatefulWidget {
  const WorkforceReportScreen({
    super.key,
    required this.repository,
    required this.jobId,
  });

  final WorkforceRepository repository;
  final String jobId;

  @override
  State<WorkforceReportScreen> createState() => _WorkforceReportScreenState();
}

class _WorkforceReportScreenState extends State<WorkforceReportScreen> {
  final _findings = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    _findings.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        _wf(context, 'Submit completion report', 'पूर्णता रिपोर्ट जमा करें'),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _DemoWorkforceNotice(),
        const SizedBox(height: 16),
        TextField(
          controller: _findings,
          decoration: InputDecoration(
            labelText: _wf(context, 'Diagnostic findings', 'निदान निष्कर्ष'),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _notes,
          decoration: InputDecoration(
            labelText: _wf(context, 'Service notes', 'सेवा नोट्स'),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.send_outlined),
          label: Text(_wf(context, 'Submit report', 'रिपोर्ट जमा करें')),
        ),
      ],
    ),
  );

  Future<void> _submit() async {
    await widget.repository.submitReport(
      jobId: widget.jobId,
      notes: _notes.text.trim(),
      findings: _findings.text.trim(),
      parts: const ['Demo filter'],
      laborMinutes: 90,
      laborCharges: 750,
      customerAcknowledged: true,
    );
    if (mounted) Navigator.of(context).pop(true);
  }
}

class _EmployeeCard extends StatelessWidget {
  const _EmployeeCard({required this.employee, required this.onTap});
  final WorkforceEmployee employee;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      onTap: onTap,
      leading: CircleAvatar(child: Text(employee.name.substring(0, 1))),
      title: Text(employee.name),
      subtitle: Text(
        '${employee.designation} · ${employee.branch}\n${employee.employeeId} · ${employee.pendingJobs} ${_wf(context, 'pending', 'लंबित')} ${_wf(context, 'jobs', 'काम')}',
      ),
      isThreeLine: true,
      trailing: Icon(
        employee.active ? Icons.check_circle : Icons.pause_circle,
        color: employee.active ? AppColors.success : AppColors.textSecondary,
      ),
    ),
  );
}

class _JobSummary extends StatelessWidget {
  const _JobSummary({required this.job, this.onTap});
  final WorkforceJob job;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      onTap: onTap,
      leading: const Icon(
        Icons.assignment_turned_in_outlined,
        color: AppColors.brand,
      ),
      title: Text(job.title),
      subtitle: Text(
        '${job.customerName} · ${job.scheduledDate}\n${_statusLabel(context, job.status)}',
      ),
      isThreeLine: true,
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
    ),
  );
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.values});
  final List<(String, String)> values;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    childAspectRatio: 0.8,
    crossAxisSpacing: 12,
    mainAxisSpacing: 12,
    children: values
        .map(
          (item) => Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.$1,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(item.$2),
                ],
              ),
            ),
          ),
        )
        .toList(),
  );
}

class _DemoWorkforceNotice extends StatelessWidget {
  const _DemoWorkforceNotice();

  @override
  Widget build(BuildContext context) => Card(
    color: AppColors.accentSurface,
    child: Padding(
      padding: EdgeInsets.all(14),
      child: Text(
        _wf(
          context,
          'Local demo workforce data. Assignment, attendance and approval actions are not connected to a backend.',
          'स्थानीय डेमो वर्कफोर्स डेटा। असाइनमेंट, उपस्थिति और अनुमोदन की कार्रवाइयां बैकएंड से जुड़ी नहीं हैं।',
        ),
      ),
    ),
  );
}

class _EmptyWorkforceState extends StatelessWidget {
  const _EmptyWorkforceState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Center(child: Text(message, textAlign: TextAlign.center)),
  );
}

const _sectionStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.w700);

bool _terminal(WorkforceJobStatus status) => const {
  WorkforceJobStatus.closed,
  WorkforceJobStatus.cancelled,
}.contains(status);

String _statusLabel(BuildContext context, WorkforceJobStatus status) => _wf(
  context,
  switch (status) {
    WorkforceJobStatus.newRequest => 'New request',
    WorkforceJobStatus.unassigned => 'Unassigned',
    WorkforceJobStatus.assigned => 'Assigned',
    WorkforceJobStatus.accepted => 'Accepted',
    WorkforceJobStatus.onTheWay => 'On the way',
    WorkforceJobStatus.arrived => 'Arrived',
    WorkforceJobStatus.workStarted => 'Work started',
    WorkforceJobStatus.inProgress => 'In progress',
    WorkforceJobStatus.onHold => 'On hold',
    WorkforceJobStatus.awaitingParts => 'Awaiting parts',
    WorkforceJobStatus.awaitingCustomer => 'Awaiting customer',
    WorkforceJobStatus.completed => 'Completed',
    WorkforceJobStatus.awaitingApproval => 'Awaiting approval',
    WorkforceJobStatus.closed => 'Closed',
    WorkforceJobStatus.cancelled => 'Cancelled',
  },
  switch (status) {
    WorkforceJobStatus.newRequest => 'नया अनुरोध',
    WorkforceJobStatus.unassigned => 'असाइन नहीं किया गया',
    WorkforceJobStatus.assigned => 'असाइन किया गया',
    WorkforceJobStatus.accepted => 'स्वीकार किया गया',
    WorkforceJobStatus.onTheWay => 'रास्ते में',
    WorkforceJobStatus.arrived => 'पहुंच गया',
    WorkforceJobStatus.workStarted => 'काम शुरू',
    WorkforceJobStatus.inProgress => 'काम जारी',
    WorkforceJobStatus.onHold => 'रुका हुआ',
    WorkforceJobStatus.awaitingParts => 'पुर्जों की प्रतीक्षा',
    WorkforceJobStatus.awaitingCustomer => 'ग्राहक की प्रतीक्षा',
    WorkforceJobStatus.completed => 'पूरा हुआ',
    WorkforceJobStatus.awaitingApproval => 'अनुमोदन की प्रतीक्षा',
    WorkforceJobStatus.closed => 'बंद',
    WorkforceJobStatus.cancelled => 'रद्द',
  },
);

String _wf(
  BuildContext context,
  String english,
  String hindi,
) => switch (english) {
  'Active employees' => AppLocalizations.of(context)!.workforceActiveEmployees,
  'Active jobs' => AppLocalizations.of(context)!.workforceActiveJobs,
  'High-priority jobs' => AppLocalizations.of(
    context,
  )!.workforceHighPriorityJobs,
  'Closed jobs' => AppLocalizations.of(context)!.workforceClosedJobs,
  'Operations workflow' => AppLocalizations.of(
    context,
  )!.workforceOperationsWorkflow,
  'Search name, employee ID or branch' => AppLocalizations.of(
    context,
  )!.workforceSearchHint,
  'Active employees only' => AppLocalizations.of(context)!.workforceActiveOnly,
  'No employees match these filters.' => AppLocalizations.of(
    context,
  )!.workforceNoEmployees,
  'Add employee' => AppLocalizations.of(context)!.workforceAddEmployee,
  'Full name' => AppLocalizations.of(context)!.workforceFullName,
  'Enter a full name' => AppLocalizations.of(
    context,
  )!.workforceFullNameRequired,
  'Designation' => AppLocalizations.of(context)!.workforceDesignation,
  'Enter a designation' => AppLocalizations.of(
    context,
  )!.workforceDesignationRequired,
  'Save employee' => AppLocalizations.of(context)!.workforceSaveEmployee,
  'Edit employee' => AppLocalizations.of(context)!.workforceEditEmployee,
  'Branch' => AppLocalizations.of(context)!.workforceBranch,
  'Save changes' => AppLocalizations.of(context)!.workforceSaveChanges,
  'Approve and close job' => AppLocalizations.of(
    context,
  )!.workforceApproveClose,
  'Reassign technician' => AppLocalizations.of(
    context,
  )!.workforceReassignTechnician,
  'Assign technician' => AppLocalizations.of(
    context,
  )!.workforceAssignTechnician,
  'Tracked jobs' => AppLocalizations.of(context)!.workforceTrackedJobs,
  'Completed jobs' => AppLocalizations.of(context)!.workforceCompletedJobs,
  'Completion rate' => AppLocalizations.of(context)!.workforceCompletionRate,
  'Pending workload' => AppLocalizations.of(context)!.workforcePendingWorkload,
  'Technician workload' => AppLocalizations.of(
    context,
  )!.workforceTechnicianWorkload,
  'completed' => AppLocalizations.of(context)!.workforceCompleted,
  'pending' => AppLocalizations.of(context)!.workforcePending,
  'jobs' => AppLocalizations.of(context)!.workforceJobs,
  'priority' => AppLocalizations.of(context)!.workforcePriority,
  'Assigned workforce jobs' => AppLocalizations.of(
    context,
  )!.workforceAssignedJobs,
  'No jobs are assigned to you.' => AppLocalizations.of(
    context,
  )!.workforceNoAssignedJobs,
  'Progress' => AppLocalizations.of(context)!.workforceProgress,
  'Accept' => AppLocalizations.of(context)!.workforceAccept,
  'Reject' => AppLocalizations.of(context)!.workforceReject,
  'Start work' => AppLocalizations.of(context)!.workforceStartWork,
  'Update progress' => AppLocalizations.of(context)!.workforceUpdateProgress,
  'Submit report' => AppLocalizations.of(context)!.workforceSubmitReport,
  'Reject job' => AppLocalizations.of(context)!.workforceRejectJob,
  'Rejection reason' => AppLocalizations.of(context)!.workforceRejectionReason,
  'Confirm rejection' => AppLocalizations.of(
    context,
  )!.workforceConfirmRejection,
  'Cancel' => AppLocalizations.of(context)!.companyCancel,
  'Progress details' => AppLocalizations.of(context)!.workforceProgressDetails,
  'Describe work completed so far' => AppLocalizations.of(
    context,
  )!.workforceDescribeProgress,
  'Save progress' => AppLocalizations.of(context)!.workforceSaveProgress,
  'Customer and location' => AppLocalizations.of(
    context,
  )!.workforceCustomerLocation,
  'Service and equipment' => AppLocalizations.of(
    context,
  )!.workforceServiceEquipment,
  'Schedule and priority' => AppLocalizations.of(
    context,
  )!.workforceSchedulePriority,
  'Required skills' => AppLocalizations.of(context)!.workforceRequiredSkills,
  'Instructions' => AppLocalizations.of(context)!.workforceInstructions,
  'Progress update' => AppLocalizations.of(context)!.workforceProgressUpdate,
  'Assigned technicians' => AppLocalizations.of(
    context,
  )!.workforceAssignedTechnicians,
  'Unassigned' => AppLocalizations.of(context)!.workforceUnassigned,
  'Status timeline' => AppLocalizations.of(context)!.workforceStatusTimeline,
  'Check in' => AppLocalizations.of(context)!.workforceCheckIn,
  'Attendance records' => AppLocalizations.of(
    context,
  )!.workforceAttendanceRecords,
  'Submit completion report' => AppLocalizations.of(
    context,
  )!.workforceCompletionReport,
  'Diagnostic findings' => AppLocalizations.of(
    context,
  )!.workforceDiagnosticFindings,
  'Service notes' => AppLocalizations.of(context)!.workforceServiceNotes,
  'Local demo workforce data. Assignment, attendance and approval actions are not connected to a backend.' =>
    AppLocalizations.of(context)!.workforceDemoNotice,
  'New request' => AppLocalizations.of(context)!.workforceNewRequest,
  'Assigned' => AppLocalizations.of(context)!.workforceAssigned,
  'Accepted' => AppLocalizations.of(context)!.workforceAccepted,
  'On the way' => AppLocalizations.of(context)!.workforceOnTheWay,
  'Arrived' => AppLocalizations.of(context)!.workforceArrived,
  'Work started' => AppLocalizations.of(context)!.workforceWorkStarted,
  'In progress' => AppLocalizations.of(context)!.workforceInProgress,
  'On hold' => AppLocalizations.of(context)!.workforceOnHold,
  'Awaiting parts' => AppLocalizations.of(context)!.workforceAwaitingParts,
  'Awaiting customer' => AppLocalizations.of(
    context,
  )!.workforceAwaitingCustomer,
  'Completed' => AppLocalizations.of(context)!.workforceCompletedStatus,
  'Awaiting approval' => AppLocalizations.of(
    context,
  )!.workforceAwaitingApproval,
  'Closed' => AppLocalizations.of(context)!.workforceClosed,
  'Cancelled' => AppLocalizations.of(context)!.workforceCancelled,
  _ => Localizations.localeOf(context).languageCode == 'hi' ? hindi : english,
};
