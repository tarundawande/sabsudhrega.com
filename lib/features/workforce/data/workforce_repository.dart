import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/workforce/domain/workforce_models.dart';
import 'package:sabsudhrega_frontend/features/customer/data/marketplace_store.dart';

class WorkforceRepository {
  WorkforceRepository({this.companyId = 'demo_business'});

  static const String storageKey = 'sabsudhrega_workforce_v1';
  final String companyId;
  WorkforceSnapshot? _memory;

  String get _scopedStorageKey => '$storageKey:$companyId';

  Future<WorkforceSnapshot> load() async {
    if (_memory != null) return _memory!;
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_scopedStorageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final stored = WorkforceSnapshot.fromJson(
          Map<String, dynamic>.from(jsonDecode(raw) as Map),
        );
        if (stored.version == 1 &&
            stored.employees.every(
              (employee) => employee.companyId == companyId,
            ) &&
            stored.jobs.every((job) => job.companyId == companyId)) {
          _memory = stored;
          return stored;
        }
      } on Object {
        // Replace invalid local demo data with a deterministic seed.
      }
    }
    final seeded = _seed();
    await _save(seeded);
    return seeded;
  }

  Future<List<WorkforceEmployee>> employees() async => (await load()).employees;

  Future<List<WorkforceJob>> jobs() async => (await load()).jobs;

  Future<List<WorkforceJob>> jobsForTechnician(String technicianId) async =>
      (await load()).jobs
          .where((job) => job.assignedTechnicianIds.contains(technicianId))
          .toList();

  Future<WorkforceEmployee> addEmployee(WorkforceEmployee employee) async {
    final snapshot = await load();
    final updated = WorkforceSnapshot(
      version: 1,
      employees: [...snapshot.employees, employee],
      jobs: snapshot.jobs,
      attendance: snapshot.attendance,
    );
    await _save(updated);
    return employee;
  }

  Future<void> updateEmployee(WorkforceEmployee employee) async {
    final snapshot = await load();
    await _save(
      WorkforceSnapshot(
        version: 1,
        employees: snapshot.employees
            .map((item) => item.id == employee.id ? employee : item)
            .toList(),
        jobs: snapshot.jobs,
        attendance: snapshot.attendance,
      ),
    );
  }

  Future<void> setEmployeeActive(String employeeId, bool active) async {
    final snapshot = await load();
    final employee = snapshot.employees.firstWhere(
      (item) => item.id == employeeId,
    );
    await updateEmployee(employee.copyWith(active: active));
  }

  Future<WorkforceJob> assignJob({
    required String jobId,
    required String technicianId,
    required String actorRole,
  }) async {
    if (!can(actorRole, 'assignWork')) {
      throw StateError('Role $actorRole cannot assign work.');
    }
    final snapshot = await load();
    final job = snapshot.jobs.firstWhere((item) => item.id == jobId);
    final assigned = job.copyWith(
      assignedTechnicianIds: [technicianId],
      leadTechnicianId: technicianId,
      status: WorkforceJobStatus.assigned,
      statusHistory: [...job.statusHistory, 'assigned:$technicianId'],
      cancellationReason: '',
    );
    final employees = snapshot.employees.map((employee) {
      var updatedEmployee = employee;
      if (job.status != WorkforceJobStatus.cancelled &&
          job.assignedTechnicianIds.contains(employee.id) &&
          employee.id != technicianId) {
        updatedEmployee = updatedEmployee.copyWith(
          pendingJobs: updatedEmployee.pendingJobs > 0
              ? updatedEmployee.pendingJobs - 1
              : 0,
        );
      }
      if (employee.id == technicianId &&
          !job.assignedTechnicianIds.contains(technicianId)) {
        updatedEmployee = updatedEmployee.copyWith(
          pendingJobs: updatedEmployee.pendingJobs + 1,
        );
      }
      return updatedEmployee;
    }).toList();
    await _save(
      WorkforceSnapshot(
        version: 1,
        employees: employees,
        jobs: snapshot.jobs
            .map((item) => item.id == assigned.id ? assigned : item)
            .toList(),
        attendance: snapshot.attendance,
      ),
    );
    return assigned;
  }

  Future<WorkforceJob> addMarketplaceJob({
    required String buyerId,
    required Requirement requirement,
    required String providerId,
    required String actorRole,
  }) async {
    if (!can(actorRole, 'assignWork')) {
      throw StateError('Role $actorRole cannot add marketplace work.');
    }
    final snapshot = await load();
    final existing = snapshot.jobs.where(
      (job) => job.serviceRequestId == requirement.id,
    );
    if (existing.isNotEmpty) return existing.first;
    final job = WorkforceJob(
      id: 'marketplace-${requirement.id}',
      companyId: companyId,
      serviceRequestId: requirement.id,
      title: requirement.input.title,
      customerName: buyerId,
      customerAddress: requirement.input.address,
      category: requirement.input.category,
      equipment: requirement.input.subcategory,
      requiredSkills: [requirement.input.subcategory],
      instructions: requirement.input.description,
      priority: requirement.input.urgent ? 'High' : 'Normal',
      scheduledDate: requirement.input.when.toIso8601String(),
      expectedCompletion: '',
      assignedTechnicianIds: const [],
      leadTechnicianId: null,
      status: WorkforceJobStatus.unassigned,
      statusHistory: ['marketplaceAccepted:$providerId'],
      delayReason: '',
      technicianNotes: '',
      diagnosticFindings: '',
      partsUsed: const [],
      laborMinutes: 0,
      laborCharges: 0,
      customerAcknowledged: false,
      companyApproved: false,
      cancellationReason: '',
    );
    await _save(
      WorkforceSnapshot(
        version: 1,
        employees: snapshot.employees,
        jobs: [...snapshot.jobs, job],
        attendance: snapshot.attendance,
      ),
    );
    return job;
  }

  Future<WorkforceJob> updateJobStatus({
    required String jobId,
    required WorkforceJobStatus status,
    required String actorRole,
    String? reason,
  }) async {
    if (!can(actorRole, 'updateWork')) {
      throw StateError('Role $actorRole cannot update work.');
    }
    final snapshot = await load();
    final job = snapshot.jobs.firstWhere((item) => item.id == jobId);
    final updated = job.copyWith(
      status: status,
      delayReason: reason ?? job.delayReason,
      cancellationReason: status == WorkforceJobStatus.cancelled
          ? (reason ?? 'Technician unavailable')
          : job.cancellationReason,
      statusHistory: [...job.statusHistory, status.name],
    );
    if (status == WorkforceJobStatus.cancelled &&
        job.status != WorkforceJobStatus.cancelled) {
      final employees = snapshot.employees.map((employee) {
        if (!job.assignedTechnicianIds.contains(employee.id)) return employee;
        return employee.copyWith(
          pendingJobs: employee.pendingJobs > 0 ? employee.pendingJobs - 1 : 0,
        );
      }).toList();
      await _save(
        WorkforceSnapshot(
          version: 1,
          employees: employees,
          jobs: snapshot.jobs
              .map((item) => item.id == updated.id ? updated : item)
              .toList(),
          attendance: snapshot.attendance,
        ),
      );
    } else {
      await _updateJob(updated, snapshot);
    }
    return updated;
  }

  Future<WorkforceJob> submitReport({
    required String jobId,
    required String notes,
    required String findings,
    required List<String> parts,
    required int laborMinutes,
    required double laborCharges,
    required bool customerAcknowledged,
  }) async {
    final snapshot = await load();
    final job = snapshot.jobs.firstWhere((item) => item.id == jobId);
    final updated = job.copyWith(
      status: WorkforceJobStatus.awaitingApproval,
      statusHistory: [...job.statusHistory, 'awaitingApproval'],
      technicianNotes: notes,
      diagnosticFindings: findings,
      partsUsed: parts,
      laborMinutes: laborMinutes,
      laborCharges: laborCharges,
      customerAcknowledged: customerAcknowledged,
    );
    await _updateJob(updated, snapshot);
    return updated;
  }

  Future<WorkforceJob> updateProgress({
    required String jobId,
    required String notes,
  }) async {
    final snapshot = await load();
    final job = snapshot.jobs.firstWhere((item) => item.id == jobId);
    final updated = job.copyWith(
      status: WorkforceJobStatus.inProgress,
      progressNotes: notes,
      statusHistory: [...job.statusHistory, 'inProgress'],
    );
    await _updateJob(updated, snapshot);
    return updated;
  }

  Future<WorkforceJob> approveJob(String jobId) async {
    final snapshot = await load();
    final job = snapshot.jobs.firstWhere((item) => item.id == jobId);
    final updated = job.copyWith(
      status: WorkforceJobStatus.closed,
      companyApproved: true,
      statusHistory: [...job.statusHistory, 'closed'],
    );
    final employees = snapshot.employees.map((employee) {
      if (!job.assignedTechnicianIds.contains(employee.id) ||
          job.companyApproved) {
        return employee;
      }
      return employee.copyWith(
        pendingJobs: employee.pendingJobs > 0 ? employee.pendingJobs - 1 : 0,
        completedJobs: employee.completedJobs + 1,
      );
    }).toList();
    await _save(
      WorkforceSnapshot(
        version: 1,
        employees: employees,
        jobs: snapshot.jobs
            .map((item) => item.id == updated.id ? updated : item)
            .toList(),
        attendance: snapshot.attendance,
      ),
    );
    return updated;
  }

  Future<WorkforceAttendance> checkIn(String employeeId) async {
    final snapshot = await load();
    final record = WorkforceAttendance(
      id: 'attendance-${DateTime.now().millisecondsSinceEpoch}',
      employeeId: employeeId,
      date: DateTime.now().toIso8601String().split('T').first,
      checkIn: DateTime.now().toIso8601String(),
      checkOut: '',
      status: 'checkedIn',
    );
    await _save(
      WorkforceSnapshot(
        version: 1,
        employees: snapshot.employees,
        jobs: snapshot.jobs,
        attendance: [...snapshot.attendance, record],
      ),
    );
    return record;
  }

  Future<WorkforceSnapshot> reset() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_scopedStorageKey);
    _memory = null;
    return load();
  }

  bool can(String role, String permission) {
    const matrix = <String, Set<String>>{
      'companyOwner': {
        'addEmployees',
        'editEmployees',
        'assignWork',
        'reassignWork',
        'financials',
        'contracts',
        'reports',
        'approveWork',
        'branches',
        'customers',
        'updateWork',
      },
      'companyAdmin': {
        'addEmployees',
        'editEmployees',
        'assignWork',
        'reassignWork',
        'financials',
        'contracts',
        'reports',
        'approveWork',
        'branches',
        'customers',
        'updateWork',
      },
      'serviceManager': {
        'editEmployees',
        'assignWork',
        'reassignWork',
        'reports',
        'approveWork',
        'customers',
        'updateWork',
      },
      'branchManager': {
        'editEmployees',
        'assignWork',
        'reports',
        'customers',
        'updateWork',
      },
      'supervisor': {'assignWork', 'reports', 'approveWork', 'updateWork'},
      'technician': {'updateWork'},
      'supportStaff': {'customers'},
    };
    return matrix[role]?.contains(permission) ?? false;
  }

  Future<void> _updateJob(WorkforceJob job, WorkforceSnapshot snapshot) =>
      _save(
        WorkforceSnapshot(
          version: 1,
          employees: snapshot.employees,
          jobs: snapshot.jobs
              .map((item) => item.id == job.id ? job : item)
              .toList(),
          attendance: snapshot.attendance,
        ),
      );

  Future<void> _save(WorkforceSnapshot snapshot) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_scopedStorageKey, snapshot.encode());
    _memory = snapshot;
  }

  WorkforceSnapshot _seed() {
    const employees = [
      WorkforceEmployee(
        id: 'employee-rahul',
        companyId: 'demo_business',
        technicianAccountId: 'demo_technician',
        name: 'Rahul Sharma',
        mobile: '+919876543210',
        email: 'rahul.sharma@demo.example.com',
        employeeId: 'EMP-1001',
        designation: 'Senior HVAC Technician',
        department: 'Field Service',
        branch: 'Kothrud Branch',
        serviceCategories: ['AC Repair', 'Preventive Maintenance'],
        skills: ['HVAC diagnostics', 'Inverter AC', 'Customer service'],
        certifications: ['ITI Refrigeration', 'Demo Safety Level 2'],
        joiningDate: '2023-04-12',
        employmentType: EmploymentType.fullTime,
        serviceLocations: ['Pune West', 'Pune Central'],
        availability: 'Mon-Sat, 09:00-18:00',
        emergencyContact: '+919800000001',
        internalNotes: 'Lead technician for AMC visits.',
        role: WorkforceRole.technician,
        active: true,
        rating: 4.8,
        completedJobs: 42,
        pendingJobs: 2,
      ),
      WorkforceEmployee(
        id: 'employee-neha',
        companyId: 'demo_business',
        name: 'Neha Kulkarni',
        mobile: '+919876543211',
        email: 'neha.kulkarni@demo.example.com',
        employeeId: 'EMP-1002',
        designation: 'Service Coordinator',
        department: 'Operations',
        branch: 'Baner Branch',
        serviceCategories: ['Dispatch', 'Customer support'],
        skills: ['Scheduling', 'SLA coordination'],
        certifications: ['Demo Operations Certificate'],
        joiningDate: '2024-01-08',
        employmentType: EmploymentType.fullTime,
        serviceLocations: ['Pune'],
        availability: 'Mon-Fri, 09:30-18:30',
        emergencyContact: '+919800000002',
        internalNotes: '',
        role: WorkforceRole.serviceManager,
        active: true,
        rating: 4.6,
        completedJobs: 18,
        pendingJobs: 1,
      ),
      WorkforceEmployee(
        id: 'employee-imran',
        companyId: 'demo_business',
        name: 'Imran Khan',
        mobile: '+919876543212',
        email: 'imran.khan@demo.example.com',
        employeeId: 'EMP-1003',
        designation: 'Electrical Technician',
        department: 'Field Service',
        branch: 'Wakad Branch',
        serviceCategories: ['Electrical', 'Appliance Repair'],
        skills: ['Wiring', 'Control panels'],
        certifications: ['ITI Electrical'],
        joiningDate: '2022-09-20',
        employmentType: EmploymentType.contract,
        serviceLocations: ['Pune North', 'Pimpri-Chinchwad'],
        availability: 'Tue-Sun, 10:00-19:00',
        emergencyContact: '+919800000003',
        internalNotes: 'Contract renewal review in December.',
        role: WorkforceRole.technician,
        active: false,
        rating: 4.2,
        completedJobs: 31,
        pendingJobs: 0,
      ),
    ];
    final jobs = [
      WorkforceJob(
        id: 'wf-job-1001',
        companyId: 'demo_business',
        serviceRequestId: 'request-1001',
        title: 'AMC preventive maintenance visit',
        customerName: 'Northstar Manufacturing',
        customerAddress: 'MIDC Bhosari, Pune',
        category: 'AC Repair',
        equipment: 'Daikin Split AC 2T · DEMO-AC-21',
        requiredSkills: ['HVAC diagnostics'],
        instructions: 'Inspect filters, electrical connections and refrigerant indicators.',
        priority: 'High',
        scheduledDate: '2026-11-25 10:00',
        expectedCompletion: '2026-11-25 13:00',
        assignedTechnicianIds: ['employee-rahul'],
        leadTechnicianId: 'employee-rahul',
        status: WorkforceJobStatus.assigned,
        statusHistory: ['newRequest', 'assigned:employee-rahul'],
        delayReason: '',
        technicianNotes: '',
        diagnosticFindings: '',
        partsUsed: const [],
        laborMinutes: 0,
        laborCharges: 0,
        customerAcknowledged: false,
        companyApproved: false,
        cancellationReason: '',
      ),
      WorkforceJob(
        id: 'wf-job-1002',
        companyId: 'demo_business',
        serviceRequestId: 'request-1002',
        title: 'Electrical panel inspection',
        customerName: 'BluePeak Retail',
        customerAddress: 'Baner Road, Pune',
        category: 'Electrical',
        equipment: 'Main distribution panel · DEMO-PANEL-2',
        requiredSkills: ['Control panels'],
        instructions: 'Check load balance and document any unsafe connection.',
        priority: 'Normal',
        scheduledDate: '2026-11-26 14:00',
        expectedCompletion: '2026-11-26 16:00',
        assignedTechnicianIds: [],
        leadTechnicianId: null,
        status: WorkforceJobStatus.unassigned,
        statusHistory: ['newRequest', 'unassigned'],
        delayReason: '',
        technicianNotes: '',
        diagnosticFindings: '',
        partsUsed: const [],
        laborMinutes: 0,
        laborCharges: 0,
        customerAcknowledged: false,
        companyApproved: false,
        cancellationReason: '',
      ),
    ];
    final snapshot = WorkforceSnapshot(
      version: 1,
      employees: employees,
      jobs: jobs,
      attendance: [],
    );
    if (companyId == 'demo_business') return snapshot;
    return WorkforceSnapshot(
      version: snapshot.version,
      employees: snapshot.employees
          .map(
            (employee) => WorkforceEmployee(
              id: employee.id,
              companyId: companyId,
              technicianAccountId: employee.technicianAccountId,
              name: employee.name,
              mobile: employee.mobile,
              email: employee.email,
              employeeId: employee.employeeId,
              designation: employee.designation,
              department: employee.department,
              branch: employee.branch,
              serviceCategories: employee.serviceCategories,
              skills: employee.skills,
              certifications: employee.certifications,
              joiningDate: employee.joiningDate,
              employmentType: employee.employmentType,
              serviceLocations: employee.serviceLocations,
              availability: employee.availability,
              emergencyContact: employee.emergencyContact,
              internalNotes: employee.internalNotes,
              role: employee.role,
              active: employee.active,
              rating: employee.rating,
              completedJobs: employee.completedJobs,
              pendingJobs: employee.pendingJobs,
            ),
          )
          .toList(),
      jobs: snapshot.jobs
          .map(
            (job) => WorkforceJob(
              id: job.id,
              companyId: companyId,
              serviceRequestId: job.serviceRequestId,
              title: job.title,
              customerName: job.customerName,
              customerAddress: job.customerAddress,
              category: job.category,
              equipment: job.equipment,
              requiredSkills: job.requiredSkills,
              instructions: job.instructions,
              priority: job.priority,
              scheduledDate: job.scheduledDate,
              expectedCompletion: job.expectedCompletion,
              assignedTechnicianIds: job.assignedTechnicianIds,
              leadTechnicianId: job.leadTechnicianId,
              status: job.status,
              statusHistory: job.statusHistory,
              delayReason: job.delayReason,
              technicianNotes: job.technicianNotes,
              diagnosticFindings: job.diagnosticFindings,
              partsUsed: job.partsUsed,
              laborMinutes: job.laborMinutes,
              laborCharges: job.laborCharges,
              customerAcknowledged: job.customerAcknowledged,
              companyApproved: job.companyApproved,
              cancellationReason: job.cancellationReason,
              progressNotes: job.progressNotes,
            ),
          )
          .toList(),
      attendance: snapshot.attendance,
    );
  }
}
