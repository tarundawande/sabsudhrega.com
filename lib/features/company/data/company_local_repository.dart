import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/company_local_models.dart';

class CompanyLocalRepository {
  CompanyLocalRepository({required this.companyId});
  final String companyId;
  static const _portfolioPrefix = 'sabsudhrega_company_portfolio_v1:';
  static const _supportPrefix = 'sabsudhrega_company_support_v1:';
  static const _settingsPrefix = 'sabsudhrega_company_settings_v1:';
  String get _portfolioKey => '$_portfolioPrefix$companyId';
  String get _supportKey => '$_supportPrefix$companyId';
  String get _settingsKey => '$_settingsPrefix$companyId';

  Future<List<CompanyPortfolioProject>> loadPortfolio() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_portfolioKey);
    if (raw != null) {
      try {
        final value = jsonDecode(raw) as List<dynamic>;
        return value
            .map(
              (item) => CompanyPortfolioProject.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .where((item) => item.companyId == companyId)
            .toList();
      } on Object {
        /* replace malformed local demo state with seed */
      }
    }
    final seed = [
      _project(
        'portfolio-1',
        'MIDC HVAC retrofit',
        CompanyPortfolioStatus.published,
      ),
      _project(
        'portfolio-2',
        'Baner electrical upgrade',
        CompanyPortfolioStatus.pendingReview,
      ),
      _project(
        'portfolio-3',
        'Retail cooling draft',
        CompanyPortfolioStatus.draft,
      ),
      _project(
        'portfolio-4',
        'Warehouse lighting project',
        CompanyPortfolioStatus.rejected,
        note: 'Add clearer completion evidence before resubmitting.',
      ),
    ];
    await _savePortfolio(seed);
    return seed;
  }

  Future<CompanyPortfolioProject> savePortfolio(
    CompanyPortfolioProject project,
  ) async {
    final all = await loadPortfolio();
    final index = all.indexWhere((item) => item.id == project.id);
    if (index < 0) {
      all.add(project);
    } else {
      all[index] = project;
    }
    await _savePortfolio(all);
    return project;
  }

  Future<void> deletePortfolio(String id) async {
    final all = await loadPortfolio()
      ..removeWhere((item) => item.id == id);
    await _savePortfolio(all);
  }

  Future<CompanyPortfolioProject> submitPortfolio(String id) async {
    final project = (await loadPortfolio()).firstWhere((item) => item.id == id);
    return savePortfolio(
      project.copyWith(status: CompanyPortfolioStatus.pendingReview),
    );
  }

  Future<List<CompanySupportTicket>> loadTickets() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_supportKey);
    if (raw != null) {
      try {
        return (jsonDecode(raw) as List<dynamic>)
            .map(
              (item) => CompanySupportTicket.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .where((item) => item.companyId == companyId)
            .toList();
      } on Object {
        /* malformed local demo state */
      }
    }
    return const [];
  }

  Future<CompanySupportTicket> createTicket({
    required String subject,
    required String details,
    required String category,
    List<CompanySupportAttachment> attachments = const [],
  }) async {
    final tickets = await loadTickets();
    final ticket = CompanySupportTicket(
      id: 'ticket-${DateTime.now().microsecondsSinceEpoch}',
      companyId: companyId,
      subject: subject,
      details: details,
      category: category,
      status: CompanyTicketStatus.open,
      createdAt: DateTime.now().toUtc().toIso8601String(),
      attachments: attachments,
    );
    await _saveTickets([...tickets, ticket]);
    return ticket;
  }

  Future<CompanySupportTicket> updateTicketStatus(
    String id,
    CompanyTicketStatus status,
  ) async {
    final tickets = await loadTickets();
    final current = tickets.firstWhere((item) => item.id == id);
    final updated = current.copyWith(status: status);
    await _saveTickets(
      tickets.map((item) => item.id == id ? updated : item).toList(),
    );
    return updated;
  }

  Future<CompanySupportTicket> addTicketMessage(
    String id,
    String text, {
    bool fromCompany = true,
  }) async {
    final tickets = await loadTickets();
    final current = tickets.firstWhere((item) => item.id == id);
    final updated = current.copyWith(
      messages: [
        ...current.messages,
        CompanySupportMessage(
          id: 'message-${DateTime.now().microsecondsSinceEpoch}',
          text: text.trim(),
          createdAt: DateTime.now().toUtc().toIso8601String(),
          fromCompany: fromCompany,
        ),
      ],
    );
    await _saveTickets(
      tickets.map((item) => item.id == id ? updated : item).toList(),
    );
    return updated;
  }

  Future<CompanyLocalSettings> loadSettings() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_settingsKey);
    if (raw == null) return const CompanyLocalSettings();
    try {
      return CompanyLocalSettings.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } on Object {
      return const CompanyLocalSettings();
    }
  }

  Future<void> saveSettings(CompanyLocalSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_settingsKey, settings.encode());
  }

  CompanyPortfolioProject _project(
    String id,
    String title,
    CompanyPortfolioStatus status, {
    String note = '',
  }) => CompanyPortfolioProject(
    id: id,
    companyId: companyId,
    title: title,
    category: 'Service project',
    description: 'Local illustrative project record. Public publication requires review.',
    location: 'Pune',
    status: status,
    reviewerNote: note,
    media: const [
      CompanyMediaMetadata(
        id: 'media-1',
        name: 'site-photo.jpg',
        kind: 'image',
        before: true,
      ),
      CompanyMediaMetadata(
        id: 'media-2',
        name: 'completion-photo.jpg',
        kind: 'image',
        after: true,
      ),
    ],
  );
  Future<void> _savePortfolio(List<CompanyPortfolioProject> values) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _portfolioKey,
      jsonEncode(values.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> _saveTickets(List<CompanySupportTicket> values) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _supportKey,
      jsonEncode(values.map((item) => item.toJson()).toList()),
    );
  }
}
