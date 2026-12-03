enum RequestStatus { pending, accepted, inProgress, completed, cancelled }

class RequestTimelineStep {
  const RequestTimelineStep({
    required this.title,
    this.timestamp,
    this.done = false,
  });

  final String title;
  final String? timestamp;
  final bool done;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'title': title,
    'timestamp': timestamp,
    'done': done,
  };

  factory RequestTimelineStep.fromJson(Map<String, dynamic> json) {
    return RequestTimelineStep(
      title: json['title'] as String? ?? '',
      timestamp: json['timestamp'] as String?,
      done: json['done'] as bool? ?? false,
    );
  }
}

class ServiceRequest {
  const ServiceRequest({
    required this.id,
    required this.serviceName,
    required this.professionalName,
    required this.professionalType,
    required this.date,
    required this.status,
    required this.location,
    required this.summary,
    this.scheduledDate,
    this.attachments = 0,
    this.timeline = const <RequestTimelineStep>[],
    this.isDemo = true,
    this.professionalId,
    this.serviceId,
    this.enquiryKind = 'service',
  });

  final String id;
  final String serviceName;
  final String professionalName;
  final String professionalType;
  final String date;
  final RequestStatus status;
  final String location;
  final String summary;
  final String? scheduledDate;
  final int attachments;
  final List<RequestTimelineStep> timeline;
  final bool isDemo;
  final String? professionalId, serviceId;
  final String enquiryKind;

  ServiceRequest copyWith({
    RequestStatus? status,
    String? date,
    String? location,
    String? summary,
    int? attachments,
    List<RequestTimelineStep>? timeline,
  }) {
    return ServiceRequest(
      id: id,
      serviceName: serviceName,
      professionalName: professionalName,
      professionalType: professionalType,
      date: date ?? this.date,
      status: status ?? this.status,
      location: location ?? this.location,
      summary: summary ?? this.summary,
      scheduledDate: scheduledDate,
      attachments: attachments ?? this.attachments,
      timeline: timeline ?? this.timeline,
      isDemo: isDemo,
      professionalId: professionalId,
      serviceId: serviceId,
      enquiryKind: enquiryKind,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'serviceName': serviceName,
    'professionalName': professionalName,
    'professionalType': professionalType,
    'date': date,
    'status': status.name,
    'location': location,
    'summary': summary,
    'scheduledDate': scheduledDate,
    'attachments': attachments,
    'timeline': timeline.map((step) => step.toJson()).toList(),
    'isDemo': isDemo,
    if (professionalId != null) 'professionalId': professionalId,
    if (serviceId != null) 'serviceId': serviceId,
    'enquiryKind': enquiryKind,
  };

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    final rawTimeline = json['timeline'];
    return ServiceRequest(
      id: json['id'] as String? ?? '',
      serviceName: json['serviceName'] as String? ?? '',
      professionalName: json['professionalName'] as String? ?? '',
      professionalType: json['professionalType'] as String? ?? '',
      date: json['date'] as String? ?? '',
      status: RequestStatus.values.firstWhere(
        (value) => value.name == json['status'],
        orElse: () => RequestStatus.pending,
      ),
      location: json['location'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      scheduledDate: json['scheduledDate'] as String?,
      attachments: json['attachments'] as int? ?? 0,
      timeline: rawTimeline is List
          ? rawTimeline
                .whereType<Map<String, dynamic>>()
                .map(RequestTimelineStep.fromJson)
                .toList()
          : const <RequestTimelineStep>[],
      isDemo: json['isDemo'] as bool? ?? false,
      professionalId: json['professionalId'] as String?,
      serviceId: json['serviceId'] as String?,
      enquiryKind: json['enquiryKind'] as String? ?? 'service',
    );
  }
}
