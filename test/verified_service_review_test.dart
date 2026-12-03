import 'package:flutter/material.dart';
import 'package:sabsudhrega_frontend/features/customer/data/customer_discovery_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_account_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/customer/data/marketplace_store.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/service_review.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/public_profile_models.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/service_review_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MarketplaceStore store;
  final buyer = DemoAccountRepository.accounts.first;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DemoSessionStore.save(buyer);
    store = (await MarketplaceStore.current())!;
  });
  Future<Requirement> submit(String id) => store.submit(
    RequirementInput(
      title: 'Fan service',
      description: 'Inspect and repair rattling fan.',
      category: 'Electrical',
      subcategory: 'Repair',
      area: 'Pune',
      address: 'Private home address',
      when: DateTime.now().add(const Duration(days: 1)),
      type: id.startsWith('company')
          ? ProviderChoice.company
          : ProviderChoice.individual,
      channels: {Channel.message},
      consent: true,
      directId: id,
    ),
  );
  Future<Requirement> finish(String id) async {
    var r = await submit(id);
    r = await store.respond(r.id, id, r.deadline!, LeadAction.accept);
    for (final a in [
      JobAction.issueQuote,
      JobAction.acceptQuote,
      JobAction.confirmBooking,
      JobAction.proposeSlot,
      JobAction.agreeSlot,
      JobAction.startWork,
      JobAction.workReport,
      JobAction.completeWork,
    ]) {
      await expectLater(
        store.submitReview(r.id, ReviewDraft(3)),
        throwsStateError,
      );
      r = await store.perform(
        r,
        a,
        slot: DateTime.now().add(const Duration(days: 1)),
        text: 'Service completed as agreed.',
      );
    }
    return r;
  }

  test(
    'Account, completion, publication, duplicate and restart boundaries',
    () async {
      var r = await submit('technician-2');
      await store.cancel(r.id);
      await expectLater(
        store.submitReview(r.id, ReviewDraft(5)),
        throwsStateError,
      );
      r = await submit('company-2');
      await store.respond(r.id, r.offered!, r.deadline!, LeadAction.decline);
      await expectLater(
        store.submitReview(r.id, ReviewDraft(1)),
        throwsStateError,
      );
      final job = await finish('technician-2');
      expect(job.receiptId, isNull);
      expect(job.pendingReview, isTrue);
      await DemoSessionStore.save(DemoAccountRepository.accounts.last);
      await expectLater(
        store.submitReview(job.id, ReviewDraft(5)),
        throwsStateError,
      );
      final other = (await MarketplaceStore.current())!;
      await expectLater(
        other.submitReview(job.id, ReviewDraft(5)),
        throwsStateError,
      );
      await DemoSessionStore.save(DemoAccountRepository.accounts[1]);
      await expectLater(
        store.submitReview(job.id, ReviewDraft(1)),
        throwsStateError,
      );
      await DemoSessionStore.save(buyer);
      final draft = ReviewDraft(
        4,
        text: 'buyer@example.invalid at Private home address',
        tags: [QualityTag.tidy],
        photos: [sampleWorkPhoto],
      );
      final successes = await Future.wait([
        for (int i = 0; i < 2; i++)
          store
              .submitReview(job.id, draft)
              .then((_) => true, onError: (Object _) => false),
      ]);
      expect(successes, [true, false]);
      store = (await MarketplaceStore.current())!;
      final reloaded = (await store.list()).firstWhere((r) => r.id == job.id);
      expect(reloaded.pendingReview, isFalse);
      expect(reloaded.latest(JobAction.review)!['photos'], [sampleWorkPhoto]);
      expect(reloaded.latest(JobAction.review)!['owner'], buyer.id);
      await expectLater(
        store.perform(reloaded, JobAction.review, text: 'replace', stars: 5),
        throwsStateError,
      );
      final repeat = await finish('technician-2');
      await store.submitReview(
        repeat.id,
        ReviewDraft(2, text: 'Careful work.'),
      );
      final public = await MarketplaceStore.publishedFor('technician-2');
      expect(public.length, 2);
      expect(
        public.any((r) => r.text.contains('Private') || r.text.contains('@')),
        isFalse,
      );
      expect(public.any((r) => r.text == 'Careful work.'), isTrue);
      final summary = ReviewSummary(public.map((r) => r.stars));
      expect(summary.average, 3);
      expect(summary.counts, [0, 1, 0, 1, 0]);
      expect(await MarketplaceStore.publishedFor('company-2'), isEmpty);
      final company = await finish('company-2');
      await store.submitReview(company.id, ReviewDraft(5));
      final cards = await MarketplaceStore.discoveryRatings(
        await const DemoCustomerDiscoveryRepository()
            .loadRecommendedProfessionals(),
      );
      expect(cards.singleWhere((p) => p.id == 'company-2').rating, 5);
      expect(cards.singleWhere((p) => p.id == 'technician-2').rating, 3);
      expect(cards.singleWhere((p) => p.id == 'technician-2').reviewCount, 2);
      expect(
        (await MarketplaceStore.publishedFor('company-2')).single.stars,
        5,
      );
    },
  );
  testWidgets(
    'English and Hindi compact forms preserve drafts on back and become read-only on confirmation',
    (t) async {
      t.view.physicalSize = const Size(320, 680);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      for (final lang in ['en', 'hi']) {
        final job = await finish('company-2');
        await t.pumpWidget(
          MaterialApp(
            key: ValueKey(lang),
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ServiceReviewScreen(job.id),
          ),
        );
        await t.pumpAndSettle();
        await t.tap(find.byTooltip('4 / 5'));
        await t.pumpAndSettle();
        final action = find.text(
          lang == 'en' ? 'Review and submit' : 'जाँचें और जमा करें',
        );
        Future<void> confirm() async {
          await t.scrollUntilVisible(
            action,
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await t.pumpAndSettle();
          await t.tap(action);
          await t.pumpAndSettle();
        }

        await confirm();
        await t.tap(find.text(lang == 'en' ? 'Back to edit' : 'सुधार करें'));
        await t.pumpAndSettle();
        expect((await store.list()).first.pendingReview, isTrue);
        await confirm();
        await t.tap(
          find.text(
            lang == 'en' ? 'Submit permanently' : 'स्थायी रूप से जमा करें',
          ),
        );
        await t.pumpAndSettle();
        expect(find.byType(TextField), findsNothing);
        expect(action, findsNothing);
        expect(
          (await store.list()).first.latest(JobAction.review)!['stars'],
          4,
        );
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
      }
    },
  );
}
