import 'dart:convert';

enum CompanyPortfolioStatus { draft, pendingReview, published, rejected }

enum CompanyTicketStatus { open, inProgress, resolved, closed }

class CompanyMediaMetadata {
  const CompanyMediaMetadata({
    required this.id,
    required this.name,
    required this.kind,
    this.before = false,
    this.after = false,
  });

  final String id;
  final String name;
  final String kind;
  final bool before;
  final bool after;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'kind': kind,
    'before': before,
    'after': after,
  };

  factory CompanyMediaMetadata.fromJson(Map<String, dynamic> json) =>
      CompanyMediaMetadata(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        kind: json['kind'] as String? ?? 'image',
        before: json['before'] as bool? ?? false,
        after: json['after'] as bool? ?? false,
      );
}

class CompanyPortfolioProject {
  const CompanyPortfolioProject({
    required this.id,
    required this.companyId,
    required this.title,
    required this.category,
    required this.description,
    required this.location,
    required this.status,
    required this.media,
    this.reviewerNote = '',
  });

  final String id;
  final String companyId;
  final String title;
  final String category;
  final String description;
  final String location;
  final CompanyPortfolioStatus status;
  final List<CompanyMediaMetadata> media;
  final String reviewerNote;

  CompanyPortfolioProject copyWith({
    String? title,
    String? category,
    String? description,
    String? location,
    CompanyPortfolioStatus? status,
    List<CompanyMediaMetadata>? media,
    String? reviewerNote,
  }) => CompanyPortfolioProject(
    id: id,
    companyId: companyId,
    title: title ?? this.title,
    category: category ?? this.category,
    description: description ?? this.description,
    location: location ?? this.location,
    status: status ?? this.status,
    media: media ?? this.media,
    reviewerNote: reviewerNote ?? this.reviewerNote,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'companyId': companyId,
    'title': title,
    'category': category,
    'description': description,
    'location': location,
    'status': status.name,
    'media': media.map((item) => item.toJson()).toList(),
    'reviewerNote': reviewerNote,
  };

  factory CompanyPortfolioProject.fromJson(Map<String, dynamic> json) =>
      CompanyPortfolioProject(
        id: json['id'] as String? ?? '',
        companyId: json['companyId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        category: json['category'] as String? ?? '',
        description: json['description'] as String? ?? '',
        location: json['location'] as String? ?? '',
        status: CompanyPortfolioStatus.values.byName(
          json['status'] as String? ?? 'draft',
        ),
        media: (json['media'] as List<dynamic>? ?? const [])
            .map(
              (item) => CompanyMediaMetadata.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList(),
        reviewerNote: json['reviewerNote'] as String? ?? '',
      );
}

class CompanySupportAttachment {
  const CompanySupportAttachment({required this.name, required this.kind});
  final String name;
  final String kind;
  Map<String, dynamic> toJson() => {'name': name, 'kind': kind};
  factory CompanySupportAttachment.fromJson(Map<String, dynamic> json) =>
      CompanySupportAttachment(
        name: json['name'] as String? ?? '',
        kind: json['kind'] as String? ?? 'file',
      );
}

class CompanySupportMessage {
  const CompanySupportMessage({
    required this.id,
    required this.text,
    required this.createdAt,
    this.fromCompany = true,
  });

  final String id;
  final String text;
  final String createdAt;
  final bool fromCompany;

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'createdAt': createdAt,
    'fromCompany': fromCompany,
  };

  factory CompanySupportMessage.fromJson(Map<String, dynamic> json) =>
      CompanySupportMessage(
        id: json['id'] as String? ?? '',
        text: json['text'] as String? ?? '',
        createdAt: json['createdAt'] as String? ?? '',
        fromCompany: json['fromCompany'] as bool? ?? true,
      );
}

class CompanySupportTicket {
  const CompanySupportTicket({
    required this.id,
    required this.companyId,
    required this.subject,
    required this.details,
    required this.category,
    required this.status,
    required this.createdAt,
    required this.attachments,
    this.messages = const [],
  });
  final String id;
  final String companyId;
  final String subject;
  final String details;
  final String category;
  final CompanyTicketStatus status;
  final String createdAt;
  final List<CompanySupportAttachment> attachments;
  final List<CompanySupportMessage> messages;

  CompanySupportTicket copyWith({
    CompanyTicketStatus? status,
    List<CompanySupportMessage>? messages,
  }) => CompanySupportTicket(
    id: id,
    companyId: companyId,
    subject: subject,
    details: details,
    category: category,
    status: status ?? this.status,
    createdAt: createdAt,
    attachments: attachments,
    messages: messages ?? this.messages,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'companyId': companyId,
    'subject': subject,
    'details': details,
    'category': category,
    'status': status.name,
    'createdAt': createdAt,
    'attachments': attachments.map((item) => item.toJson()).toList(),
    'messages': messages.map((item) => item.toJson()).toList(),
  };

  factory CompanySupportTicket.fromJson(Map<String, dynamic> json) =>
      CompanySupportTicket(
        id: json['id'] as String? ?? '',
        companyId: json['companyId'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        details: json['details'] as String? ?? '',
        category: json['category'] as String? ?? 'General',
        status: CompanyTicketStatus.values.byName(
          json['status'] as String? ?? 'open',
        ),
        createdAt: json['createdAt'] as String? ?? '',
        attachments: (json['attachments'] as List<dynamic>? ?? const [])
            .map(
              (item) => CompanySupportAttachment.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList(),
        messages: (json['messages'] as List<dynamic>? ?? const [])
            .map(
              (item) => CompanySupportMessage.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList(),
      );
}

class CompanyLocalSettings {
  const CompanyLocalSettings({
    this.email = true,
    this.push = true,
    this.sms = false,
  });
  final bool email;
  final bool push;
  final bool sms;
  CompanyLocalSettings copyWith({bool? email, bool? push, bool? sms}) =>
      CompanyLocalSettings(
        email: email ?? this.email,
        push: push ?? this.push,
        sms: sms ?? this.sms,
      );
  String encode() => jsonEncode({'email': email, 'push': push, 'sms': sms});
  factory CompanyLocalSettings.fromJson(Map<String, dynamic> json) =>
      CompanyLocalSettings(
        email: json['email'] as bool? ?? true,
        push: json['push'] as bool? ?? true,
        sms: json['sms'] as bool? ?? false,
      );
}
