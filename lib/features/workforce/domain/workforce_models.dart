import 'dart:convert';

enum WorkforceRole {
  companyOwner,
  companyAdmin,
  branchManager,
  serviceManager,
  supervisor,
  technician,
  supportStaff,
}

enum EmploymentType { fullTime, partTime, contract }

enum WorkforceJobStatus {
  newRequest,
  unassigned,
  assigned,
  accepted,
  onTheWay,
  arrived,
  workStarted,
  inProgress,
  onHold,
  awaitingParts,
  awaitingCustomer,
  completed,
  awaitingApproval,
  closed,
  cancelled,
}

class WorkforceEmployee {
  const WorkforceEmployee({
    required this.id,
    required this.companyId,
    required this.name,
    required this.mobile,
    required this.email,
    required this.employeeId,
    required this.designation,
    required this.department,
    required this.branch,
    required this.serviceCategories,
    required this.skills,
    required this.certifications,
    required this.joiningDate,
    required this.employmentType,
    required this.serviceLocations,
    required this.availability,
    required this.emergencyContact,
    required this.internalNotes,
    required this.role,
    required this.active,
    required this.rating,
    required this.completedJobs,
    required this.pendingJobs,
    this.technicianAccountId,
  });

  final String id;
  final String companyId;
  final String? technicianAccountId;
  final String name;
  final String mobile;
  final String email;
  final String employeeId;
  final String designation;
  final String department;
  final String branch;
  final List<String> serviceCategories;
  final List<String> skills;
  final List<String> certifications;
  final String joiningDate;
  final EmploymentType employmentType;
  final List<String> serviceLocations;
  final String availability;
  final String emergencyContact;
  final String internalNotes;
  final WorkforceRole role;
  final bool active;
  final double rating;
  final int completedJobs;
  final int pendingJobs;

  WorkforceEmployee copyWith({
    String? name,
    String? designation,
    String? department,
    String? branch,
    List<String>? serviceCategories,
    List<String>? skills,
    List<String>? certifications,
    List<String>? serviceLocations,
    String? availability,
    String? emergencyContact,
    String? internalNotes,
    WorkforceRole? role,
    bool? active,
    double? rating,
    int? completedJobs,
    int? pendingJobs,
  }) => WorkforceEmployee(
    id: id,
    companyId: companyId,
    technicianAccountId: technicianAccountId,
    name: name ?? this.name,
    mobile: mobile,
    email: email,
    employeeId: employeeId,
    designation: designation ?? this.designation,
    department: department ?? this.department,
    branch: branch ?? this.branch,
    serviceCategories: serviceCategories ?? this.serviceCategories,
    skills: skills ?? this.skills,
    certifications: certifications ?? this.certifications,
    joiningDate: joiningDate,
    employmentType: employmentType,
    serviceLocations: serviceLocations ?? this.serviceLocations,
    availability: availability ?? this.availability,
    emergencyContact: emergencyContact ?? this.emergencyContact,
    internalNotes: internalNotes ?? this.internalNotes,
    role: role ?? this.role,
    active: active ?? this.active,
    rating: rating ?? this.rating,
    completedJobs: completedJobs ?? this.completedJobs,
    pendingJobs: pendingJobs ?? this.pendingJobs,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'companyId': companyId,
    'technicianAccountId': technicianAccountId,
    'name': name,
    'mobile': mobile,
    'email': email,
    'employeeId': employeeId,
    'designation': designation,
    'department': department,
    'branch': branch,
    'serviceCategories': serviceCategories,
    'skills': skills,
    'certifications': certifications,
    'joiningDate': joiningDate,
    'employmentType': employmentType.name,
    'serviceLocations': serviceLocations,
    'availability': availability,
    'emergencyContact': emergencyContact,
    'internalNotes': internalNotes,
    'role': role.name,
    'active': active,
    'rating': rating,
    'completedJobs': completedJobs,
    'pendingJobs': pendingJobs,
  };

  factory WorkforceEmployee.fromJson(Map<String, dynamic> json) =>
      WorkforceEmployee(
        id: json['id'] as String,
        companyId: json['companyId'] as String,
        technicianAccountId: json['technicianAccountId'] as String?,
        name: json['name'] as String,
        mobile: json['mobile'] as String,
        email: json['email'] as String,
        employeeId: json['employeeId'] as String,
        designation: json['designation'] as String,
        department: json['department'] as String,
        branch: json['branch'] as String,
        serviceCategories: _strings(json['serviceCategories']),
        skills: _strings(json['skills']),
        certifications: _strings(json['certifications']),
        joiningDate: json['joiningDate'] as String,
        employmentType: EmploymentType.values.byName(
          json['employmentType'] as String,
        ),
        serviceLocations: _strings(json['serviceLocations']),
        availability: json['availability'] as String,
        emergencyContact: json['emergencyContact'] as String,
        internalNotes: json['internalNotes'] as String,
        role: WorkforceRole.values.byName(json['role'] as String),
        active: json['active'] as bool,
        rating: (json['rating'] as num).toDouble(),
        completedJobs: json['completedJobs'] as int,
        pendingJobs: json['pendingJobs'] as int,
      );
}

class WorkforceJob {
  const WorkforceJob({
    required this.id,
    required this.companyId,
    required this.serviceRequestId,
    required this.title,
    required this.customerName,
    required this.customerAddress,
    required this.category,
    required this.equipment,
    required this.requiredSkills,
    required this.instructions,
    required this.priority,
    required this.scheduledDate,
    required this.expectedCompletion,
    required this.assignedTechnicianIds,
    required this.leadTechnicianId,
    required this.status,
    required this.statusHistory,
    required this.delayReason,
    required this.technicianNotes,
    required this.diagnosticFindings,
    required this.partsUsed,
    required this.laborMinutes,
    required this.laborCharges,
    required this.customerAcknowledged,
    required this.companyApproved,
    required this.cancellationReason,
    this.progressNotes = '',
  });

  final String id;
  final String companyId;
  final String serviceRequestId;
  final String title;
  final String customerName;
  final String customerAddress;
  final String category;
  final String equipment;
  final List<String> requiredSkills;
  final String instructions;
  final String priority;
  final String scheduledDate;
  final String expectedCompletion;
  final List<String> assignedTechnicianIds;
  final String? leadTechnicianId;
  final WorkforceJobStatus status;
  final List<String> statusHistory;
  final String delayReason;
  final String technicianNotes;
  final String diagnosticFindings;
  final List<String> partsUsed;
  final int laborMinutes;
  final double laborCharges;
  final bool customerAcknowledged;
  final bool companyApproved;
  final String cancellationReason;
  final String progressNotes;

  WorkforceJob copyWith({
    List<String>? assignedTechnicianIds,
    String? leadTechnicianId,
    WorkforceJobStatus? status,
    List<String>? statusHistory,
    String? delayReason,
    String? technicianNotes,
    String? diagnosticFindings,
    List<String>? partsUsed,
    int? laborMinutes,
    double? laborCharges,
    bool? customerAcknowledged,
    bool? companyApproved,
    String? cancellationReason,
    String? progressNotes,
    bool clearLeadTechnicianId = false,
  }) => WorkforceJob(
    id: id,
    companyId: companyId,
    serviceRequestId: serviceRequestId,
    title: title,
    customerName: customerName,
    customerAddress: customerAddress,
    category: category,
    equipment: equipment,
    requiredSkills: requiredSkills,
    instructions: instructions,
    priority: priority,
    scheduledDate: scheduledDate,
    expectedCompletion: expectedCompletion,
    assignedTechnicianIds: assignedTechnicianIds ?? this.assignedTechnicianIds,
    leadTechnicianId: clearLeadTechnicianId
        ? null
        : leadTechnicianId ?? this.leadTechnicianId,
    status: status ?? this.status,
    statusHistory: statusHistory ?? this.statusHistory,
    delayReason: delayReason ?? this.delayReason,
    technicianNotes: technicianNotes ?? this.technicianNotes,
    diagnosticFindings: diagnosticFindings ?? this.diagnosticFindings,
    partsUsed: partsUsed ?? this.partsUsed,
    laborMinutes: laborMinutes ?? this.laborMinutes,
    laborCharges: laborCharges ?? this.laborCharges,
    customerAcknowledged: customerAcknowledged ?? this.customerAcknowledged,
    companyApproved: companyApproved ?? this.companyApproved,
    cancellationReason: cancellationReason ?? this.cancellationReason,
    progressNotes: progressNotes ?? this.progressNotes,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'companyId': companyId,
    'serviceRequestId': serviceRequestId,
    'title': title,
    'customerName': customerName,
    'customerAddress': customerAddress,
    'category': category,
    'equipment': equipment,
    'requiredSkills': requiredSkills,
    'instructions': instructions,
    'priority': priority,
    'scheduledDate': scheduledDate,
    'expectedCompletion': expectedCompletion,
    'assignedTechnicianIds': assignedTechnicianIds,
    'leadTechnicianId': leadTechnicianId,
    'status': status.name,
    'statusHistory': statusHistory,
    'delayReason': delayReason,
    'technicianNotes': technicianNotes,
    'diagnosticFindings': diagnosticFindings,
    'partsUsed': partsUsed,
    'laborMinutes': laborMinutes,
    'laborCharges': laborCharges,
    'customerAcknowledged': customerAcknowledged,
    'companyApproved': companyApproved,
    'cancellationReason': cancellationReason,
    'progressNotes': progressNotes,
  };

  factory WorkforceJob.fromJson(Map<String, dynamic> json) => WorkforceJob(
    id: json['id'] as String,
    companyId: json['companyId'] as String,
    serviceRequestId: json['serviceRequestId'] as String,
    title: json['title'] as String,
    customerName: json['customerName'] as String,
    customerAddress: json['customerAddress'] as String,
    category: json['category'] as String,
    equipment: json['equipment'] as String,
    requiredSkills: _strings(json['requiredSkills']),
    instructions: json['instructions'] as String,
    priority: json['priority'] as String,
    scheduledDate: json['scheduledDate'] as String,
    expectedCompletion: json['expectedCompletion'] as String,
    assignedTechnicianIds: _strings(json['assignedTechnicianIds']),
    leadTechnicianId: json['leadTechnicianId'] as String?,
    status: WorkforceJobStatus.values.byName(json['status'] as String),
    statusHistory: _strings(json['statusHistory']),
    delayReason: json['delayReason'] as String,
    technicianNotes: json['technicianNotes'] as String,
    diagnosticFindings: json['diagnosticFindings'] as String,
    partsUsed: _strings(json['partsUsed']),
    laborMinutes: json['laborMinutes'] as int,
    laborCharges: (json['laborCharges'] as num).toDouble(),
    customerAcknowledged: json['customerAcknowledged'] as bool,
    companyApproved: json['companyApproved'] as bool,
    cancellationReason: json['cancellationReason'] as String,
    progressNotes: json['progressNotes'] as String? ?? '',
  );
}

class WorkforceAttendance {
  const WorkforceAttendance({
    required this.id,
    required this.employeeId,
    required this.date,
    required this.checkIn,
    required this.checkOut,
    required this.status,
  });

  final String id;
  final String employeeId;
  final String date;
  final String checkIn;
  final String checkOut;
  final String status;

  Map<String, dynamic> toJson() => {
    'id': id,
    'employeeId': employeeId,
    'date': date,
    'checkIn': checkIn,
    'checkOut': checkOut,
    'status': status,
  };

  factory WorkforceAttendance.fromJson(Map<String, dynamic> json) =>
      WorkforceAttendance(
        id: json['id'] as String,
        employeeId: json['employeeId'] as String,
        date: json['date'] as String,
        checkIn: json['checkIn'] as String,
        checkOut: json['checkOut'] as String,
        status: json['status'] as String,
      );
}

class WorkforceSnapshot {
  const WorkforceSnapshot({
    required this.version,
    required this.employees,
    required this.jobs,
    required this.attendance,
  });

  final int version;
  final List<WorkforceEmployee> employees;
  final List<WorkforceJob> jobs;
  final List<WorkforceAttendance> attendance;

  Map<String, dynamic> toJson() => {
    'version': version,
    'employees': employees.map((item) => item.toJson()).toList(),
    'jobs': jobs.map((item) => item.toJson()).toList(),
    'attendance': attendance.map((item) => item.toJson()).toList(),
  };

  String encode() => jsonEncode(toJson());

  factory WorkforceSnapshot.fromJson(Map<String, dynamic> json) =>
      WorkforceSnapshot(
        version: json['version'] as int? ?? 1,
        employees: (json['employees'] as List<dynamic>? ?? const [])
            .map(
              (item) => WorkforceEmployee.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList(),
        jobs: (json['jobs'] as List<dynamic>? ?? const [])
            .map(
              (item) =>
                  WorkforceJob.fromJson(Map<String, dynamic>.from(item as Map)),
            )
            .toList(),
        attendance: (json['attendance'] as List<dynamic>? ?? const [])
            .map(
              (item) => WorkforceAttendance.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList(),
      );
}

List<String> _strings(Object? value) =>
    (value as List<dynamic>? ?? const []).whereType<String>().toList();
