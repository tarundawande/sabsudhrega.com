import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/features/company/data/company_local_repository.dart';
import 'package:sabsudhrega_frontend/features/company/domain/company_local_models.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('portfolio lifecycle persists and is isolated by company', () async {
    final first = CompanyLocalRepository(companyId: 'company-a');
    final second = CompanyLocalRepository(companyId: 'company-b');
    final seed = await first.loadPortfolio();
    final draft = seed.firstWhere(
      (item) => item.status == CompanyPortfolioStatus.draft,
    );

    await first.submitPortfolio(draft.id);
    final edited = (await first.loadPortfolio()).firstWhere(
      (item) => item.id == draft.id,
    );
    await first.savePortfolio(edited.copyWith(title: 'Updated project'));
    await first.deletePortfolio(seed.first.id);

    final reloaded = await first.loadPortfolio();
    expect(
      reloaded.firstWhere((item) => item.id == draft.id).status,
      CompanyPortfolioStatus.pendingReview,
    );
    expect(
      reloaded.firstWhere((item) => item.id == draft.id).title,
      'Updated project',
    );
    expect(reloaded.any((item) => item.id == seed.first.id), isFalse);
    expect(
      (await second.loadPortfolio()).any((item) => item.id == seed.first.id),
      isTrue,
    );
  });

  test('support tickets persist attachments and advance status', () async {
    final repository = CompanyLocalRepository(companyId: 'company-a');
    final ticket = await repository.createTicket(
      subject: 'Portfolio review question',
      details: 'Please explain the rejection note.',
      category: 'Complaint',
      attachments: const [
        CompanySupportAttachment(name: 'note.pdf', kind: 'pdf'),
      ],
    );
    await repository.updateTicketStatus(
      ticket.id,
      CompanyTicketStatus.inProgress,
    );
    final saved = (await CompanyLocalRepository(
      companyId: 'company-a',
    ).loadTickets()).single;
    expect(saved.status, CompanyTicketStatus.inProgress);
    expect(saved.attachments.single.name, 'note.pdf');
    await repository.addTicketMessage(ticket.id, 'Local follow-up');
    expect(
      (await repository.loadTickets()).single.messages.single.text,
      'Local follow-up',
    );
  });

  test('notification settings are account scoped', () async {
    final first = CompanyLocalRepository(companyId: 'company-a');
    final second = CompanyLocalRepository(companyId: 'company-b');
    await first.saveSettings(
      const CompanyLocalSettings(email: false, push: true, sms: true),
    );
    expect((await first.loadSettings()).email, isFalse);
    expect((await second.loadSettings()).email, isTrue);
  });
}
