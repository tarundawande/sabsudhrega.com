import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/core/theme/app_theme.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/public_profile_models.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/customer_request_models.dart';
import 'package:sabsudhrega_frontend/features/customer/data/public_professional_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/data/customer_discovery_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/data/customer_request_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/data/saved_professionals_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/professional_profile_screen.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/professional_service_screens.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/professional_portfolio_screens.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/professional_reviews_screen.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/public_profile_widgets.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/request_service_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/data/technician_registration_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/technician_registration_data.dart';
import 'package:sabsudhrega_frontend/features/technician/data/technician_repository.dart';
import 'package:sabsudhrega_frontend/features/technician/domain/technician_models.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

const repo = DemoPublicProfessionalRepository();
PublicProfessionalProfile copyProfile(
  PublicProfessionalProfile p, {
  List<PublicService>? services,
  List<PublicProject>? projects,
  List<PublicReview>? reviews,
}) => PublicProfessionalProfile(
  identity: p.identity,
  about: p.about,
  availability: p.availability,
  languages: p.languages,
  credentials: p.credentials,
  services: services ?? p.services,
  projects: projects ?? p.projects,
  reviews: reviews ?? p.reviews,
  teamRoles: p.teamRoles,
  branches: p.branches,
  coverImage: p.coverImage,
);

class _FixtureRepo implements PublicProfessionalRepository {
  _FixtureRepo(this.profile, {this.fail = false});
  final PublicProfessionalProfile? profile;
  bool fail;
  @override
  Future<PublicProfessionalProfile?> find(String id) async {
    if (fail) {
      fail = false;
      throw StateError('local failure');
    }
    return profile;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('all discovery identities resolve coherent public records and review arithmetic', () async {
    final people = await const DemoCustomerDiscoveryRepository()
        .loadRecommendedProfessionals();
    for (final person in people) {
      final p = (await repo.find(person.id))!;
      expect(p.identity.id, person.id);
      expect(p.services.map((s) => s.id).toSet().length, p.services.length);
      expect(p.services.every((s) => s.providerId == person.id), true);
      expect(
        p.projects.every(
          (w) => w.providerId == person.id && p.service(w.serviceId) != null,
        ),
        true,
      );
      expect(
        p.reviews.every(
          (r) => r.providerId == person.id && p.service(r.serviceId) != null,
        ),
        true,
      );
      expect(p.reviewSummary.total, person.reviewCount);
      expect(p.reviewSummary.average, person.rating);
      expect(
        p.reviewSummary.counts.fold<int>(0, (a, b) => a + b),
        p.reviews.length,
      );
      if (p.isCompany) {
        expect(p.teamSize, greaterThan(0));
        expect(p.branches, isNotEmpty);
      } else {
        expect(p.teamRoles, isEmpty);
      }
    }
  });
  test(
    'invalid IDs and cross-owner service/project IDs never substitute a record',
    () async {
      for (final id in ['', 'missing', 'work-1']) {
        expect(await repo.find(id), null);
      }
      final a = (await repo.find('technician-2'))!;
      final b = (await repo.find('company-1'))!;
      expect(a.service(b.services.first.id), null);
      expect(a.project(b.projects.first.id), null);
    },
  );
  test('registered technician services and portfolio sync only for its provider ID', () async {
    final registration = await const TechnicianRegistrationRepository().submit(
      const TechnicianRegistrationData(fullName: 'Local Technician'),
    );
    const technician = DemoTechnicianRepository();
    await technician.saveService(
      const TechnicianService(
        id: 'local-service',
        category: 'Electrical',
        subcategory: 'Local Panel Inspection',
        description: 'Locally registered service',
      ),
    );
    await technician.savePortfolio(
      const TechnicianPortfolioItem(
        id: 'local-portfolio',
        title: 'Local Panel Upgrade',
        category: 'Electrical',
        description: 'Locally registered portfolio work',
      ),
    );

    final profile = await repo.find(registration.providerId);
    expect(profile, isNotNull);
    expect(
      profile!.services.any(
        (service) => service.title.en.contains('Local Panel Inspection'),
      ),
      true,
    );
    final project = profile.projects.singleWhere(
      (item) => item.id == 'local-portfolio',
    );
    expect(project.title.en, 'Local Panel Upgrade');
    expect(project.description.en, contains('illustrative'));
    expect(await repo.find('local-provider-for-another-account'), isNull);
  });
  test(
    'review distribution, sort, filter and empty arithmetic are deterministic',
    () async {
      final summary = ReviewSummary([1, 2, 3, 4, 5, 5]);
      expect(summary.counts, [1, 1, 1, 1, 2]);
      expect(summary.average, 20 / 6);
      expect(ReviewSummary([]).average, null);
      final base = (await repo.find('technician-2'))!;
      final reviews = [
        for (var i = 1; i <= 5; i++)
          PublicReview(
            id: 'r$i',
            providerId: base.identity.id,
            serviceId: base.services.first.id,
            author: 'Demo',
            stars: i,
            date: DateTime(2026, 10, i),
            comment: const PublicCopy('Sample', 'नमूना'),
          ),
      ];
      final p = copyProfile(base, reviews: reviews);
      expect(p.filteredReviews(sort: PublicReviewSort.highest).first.stars, 5);
      expect(p.filteredReviews(sort: PublicReviewSort.lowest).first.stars, 1);
      expect(p.filteredReviews(stars: 3).single.id, 'r3');
      expect(p.reviewSummary.total, 5);
    },
  );
  test('saved selections and report drafts persist without replacing existing data', () async {
    SharedPreferences.setMockInitialValues({
      'customer_demo_requests': 'existing-value',
    });
    const saved = DemoSavedProfessionalsRepository();
    await saved.save('company-1');
    expect((await saved.loadSaved()).map((p) => p.id), contains('company-1'));
    await saved.remove('company-1');
    expect((await saved.loadSaved()).any((p) => p.id == 'company-1'), false);
    const drafts = PublicProfileDraftStore();
    await drafts.save('technician-2', 'Sample issue to clarify');
    expect(await drafts.load('technician-2'), 'Sample issue to clarify');
    expect(await drafts.load('company-1'), null);
    expect(
      (await SharedPreferences.getInstance()).getString(
        'customer_demo_requests',
      ),
      'existing-value',
    );
  });
  test('optional request context survives submit, reload and status copy; old JSON remains readable', () async {
    final old = ServiceRequest.fromJson({'id': 'old'});
    expect(old.enquiryKind, 'service');
    expect(old.professionalId, null);
    const r = ServiceRequest(
      id: 'phase1b-request',
      serviceName: 'AC inspection',
      professionalName: 'Aarav Care India',
      professionalType: 'Service Provider Company',
      date: 'Preference only',
      status: RequestStatus.pending,
      location: 'Kothrud, Pune',
      summary: 'Local quote enquiry',
      professionalId: 'company-1',
      serviceId: 'company-1:service:ac-repair:0',
      enquiryKind: 'quotation',
    );
    await const DemoCustomerRequestRepository().submit(r);
    final loaded = (await const DemoCustomerRequestRepository().findById(
      r.id,
    ))!;
    expect(loaded.professionalId, r.professionalId);
    expect(loaded.serviceId, r.serviceId);
    expect(loaded.enquiryKind, 'quotation');
    expect(
      loaded.copyWith(status: RequestStatus.accepted).serviceId,
      r.serviceId,
    );
  });
  Future<void> show(
    WidgetTester t,
    Widget screen, {
    String language = 'en',
    double width = 390,
    double scale = 1,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: AppTheme.light,
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (c, w) => MediaQuery(
          data: MediaQuery.of(c).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(scale),
          ),
          child: w!,
        ),
        home: screen,
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder target) async {
    if (target.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        target,
        300,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 30,
      );
    }
    await Scrollable.ensureVisible(t.element(target.first), alignment: .3);
    await t.pumpAndSettle();
    await t.tap(target.first);
    await t.pumpAndSettle();
  }

  Future<void> to(WidgetTester t, Finder target) async {
    await t.scrollUntilVisible(
      target,
      300,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 30,
    );
    await t.pumpAndSettle();
  }

  testWidgets(
    'technician and company have differentiated headers and explicit trust state',
    (t) async {
      for (final id in ['technician-2', 'company-1']) {
        await show(t, TechnicianProfileScreen(technicianId: id));
        expect(find.byKey(ValueKey('profile-name-$id')), findsOneWidget);
        expect(find.text('Demo — not verified'), findsOneWidget);
        expect(
          find.text(
            id == 'company-1' ? 'Company profile' : 'Professional profile',
          ),
          findsOneWidget,
        );
        await tap(t, find.text('Demo — not verified'));
        expect(find.textContaining('Identity, qualifications'), findsOneWidget);
      }
    },
  );
  testWidgets(
    'invalid profile, mismatched repository identity and failed-read retry are safe',
    (t) async {
      await show(
        t,
        const TechnicianProfileScreen(
          technicianId: 'missing',
          name: 'Ananya Iyer 1',
        ),
      );
      expect(find.text('This professional is unavailable.'), findsOneWidget);
      final p = (await repo.find('company-1'))!;
      await show(
        t,
        TechnicianProfileScreen(
          technicianId: 'technician-2',
          repository: _FixtureRepo(p),
        ),
      );
      expect(find.text('Aarav Care India'), findsNothing);
      await show(
        t,
        TechnicianProfileScreen(
          technicianId: 'company-1',
          repository: _FixtureRepo(p, fail: true),
        ),
      );
      expect(
        find.text('Could not load this profile. Try again.'),
        findsOneWidget,
      );
      await tap(t, find.text('Try again'));
      expect(find.text('Aarav Care India'), findsOneWidget);
    },
  );
  for (final id in ['technician-2', 'company-1']) {
    testWidgets(
      '$id service detail request preserves exact provider/service/type/location',
      (t) async {
        final p = (await repo.find(id))!;
        final service = p.services.first;
        await show(
          t,
          TechnicianProfileScreen(technicianId: id, location: 'Kothrud, Pune'),
        );
        await tap(t, find.byKey(ValueKey('public-service-${service.id}')));
        expect(find.byType(ProfessionalServiceDetailScreen), findsOneWidget);
        await tap(t, find.widgetWithText(FilledButton, 'Request Service'));
        final r = t.widget<RequestServiceScreen>(
          find.byType(RequestServiceScreen),
        );
        expect(r.professionalId, id);
        expect(r.serviceId, service.id);
        expect(r.initialAddress, 'Kothrud, Pune');
        expect(
          r.professionalType,
          p.isCompany ? 'Service Provider Company' : 'Individual Technician',
        );
        expect(find.textContaining('local demo requirement'), findsOneWidget);
      },
    );
  }
  testWidgets(
    'company quotation uses existing entry with quotation intent, not a confirmed quote',
    (t) async {
      final p = (await repo.find('company-1'))!;
      await show(
        t,
        const TechnicianProfileScreen(
          technicianId: 'company-1',
          location: 'Pune',
        ),
      );
      await tap(t, find.widgetWithText(FilledButton, 'Request quotation'));
      expect(find.byType(ProfessionalServicesScreen), findsOneWidget);
      await tap(
        t,
        find.byKey(ValueKey('public-service-${p.services.first.id}')),
      );
      await tap(t, find.widgetWithText(FilledButton, 'Request quotation'));
      final r = t.widget<RequestServiceScreen>(
        find.byType(RequestServiceScreen),
      );
      expect(r.enquiryKind, 'quotation');
      expect(r.professionalId, 'company-1');
    },
  );
  testWidgets(
    'gallery owns each detail; multiple photos open correct full-screen index',
    (t) async {
      final p = (await repo.find('company-1'))!;
      final project = p.projects.first;
      await show(t, const ProfessionalPortfolioScreen(providerId: 'company-1'));
      await tap(t, find.byKey(ValueKey('project-${project.id}')));
      expect(
        t
            .widget<ProfessionalProjectScreen>(
              find.byType(ProfessionalProjectScreen),
            )
            .projectId,
        project.id,
      );
      final photos = find.byType(PublicPhoto);
      await tap(t, photos.at(2));
      expect(
        t
            .widget<PublicImageViewer>(find.byType(PublicImageViewer))
            .initialIndex,
        1,
      );
      expect(find.text('2 / 2'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(
        find.byKey(ValueKey('project-title-${project.id}')),
        findsOneWidget,
      );
    },
  );
  testWidgets('cross-owner project/service screens have no conversion action', (
    t,
  ) async {
    final b = (await repo.find('company-1'))!;
    for (final page in [
      ProfessionalProjectScreen(
        providerId: 'technician-2',
        projectId: b.projects.first.id,
      ),
      ProfessionalServiceDetailScreen(
        providerId: 'technician-2',
        serviceId: b.services.first.id,
      ),
    ]) {
      await show(t, page);
      expect(
        find.text(
          'This record is unavailable or does not belong to this professional.',
        ),
        findsOneWidget,
      );
      expect(find.byType(PublicActions), findsNothing);
    }
  });
  testWidgets(
    'explicitly supplied before/after pair opens the selected photo; no pair is invented',
    (t) async {
      final base = (await repo.find('company-1'))!;
      final original = base.projects.first;
      expect(original.hasComparison, false);
      final paired = PublicProject(
        id: original.id,
        providerId: original.providerId,
        serviceId: original.serviceId,
        title: original.title,
        description: original.description,
        category: original.category,
        images: original.images,
        completedOn: original.completedOn,
        locality: original.locality,
        duration: original.duration,
        equipment: original.equipment,
        highlights: original.highlights,
        beforeImage: original.images.first,
        afterImage: original.images.last,
      );
      await show(
        t,
        ProfessionalProjectScreen(
          providerId: base.identity.id,
          projectId: paired.id,
          repository: _FixtureRepo(copyProfile(base, projects: [paired])),
        ),
      );
      await to(t, find.text('Before & after'));
      await tap(t, find.text('After'));
      expect(find.byType(PublicImageViewer), findsOneWidget);
      expect(
        t
            .widget<PublicImageViewer>(find.byType(PublicImageViewer))
            .initialIndex,
        1,
      );
    },
  );
  testWidgets('guest service conversion requires login and writes no request', (
    t,
  ) async {
    final p = (await repo.find('company-1'))!;
    await show(
      t,
      ProfessionalServiceDetailScreen(
        providerId: p.identity.id,
        serviceId: p.services.first.id,
        journey: const ProfileJourney(isGuest: true),
      ),
    );
    await tap(t, find.widgetWithText(FilledButton, 'Request Service'));
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.byType(RequestServiceScreen), findsNothing);
    expect(
      (await SharedPreferences.getInstance()).containsKey(
        'customer_demo_requests',
      ),
      false,
    );
  });
  testWidgets(
    'review filter leaves summary unchanged and clears an empty match',
    (t) async {
      await show(
        t,
        const ProfessionalReviewsScreen(providerId: 'technician-2'),
      );
      final overall = t
          .widget<Text>(find.byKey(const ValueKey('review-overall')))
          .data;
      await tap(t, find.byKey(const ValueKey('review-filter-1')));
      expect(find.byType(PublicReviewCard), findsNothing);
      expect(
        t.widget<Text>(find.byKey(const ValueKey('review-overall'))).data,
        overall,
      );
      await tap(t, find.text('Clear'));
      expect(find.byType(PublicReviewCard), findsWidgets);
      await tap(t, find.byKey(const ValueKey('review-sort-lowest')));
      expect(t.takeException(), isNull);
    },
  );
  testWidgets(
    'share and chat never open unrelated threads or claim external success',
    (t) async {
      String? copied;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await show(t, const TechnicianProfileScreen(technicianId: 'company-1'));
      await tap(t, find.text('Chat'));
      expect(find.textContaining('No message has been sent'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tap(t, find.byTooltip('Share profile'));
      expect(find.textContaining('not a public website'), findsOneWidget);
      await tap(t, find.text('Copy demo reference'));
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pumpAndSettle();
      expect(find.text('Demo reference copied'), findsOneWidget);
      expect(copied, contains('company-1'));
    },
  );
  testWidgets('local report form validates and persists only a named draft', (
    t,
  ) async {
    final p = (await repo.find('technician-2'))!;
    await show(t, PublicProfileReportScreen(provider: p));
    await tap(t, find.text('Save local report draft'));
    expect(find.text('Enter at least 10 characters'), findsOneWidget);
    await t.enterText(
      find.byKey(const ValueKey('public-report-input')),
      'Sample public profile issue',
    );
    await tap(t, find.text('Save local report draft'));
    expect(find.textContaining('No report was submitted'), findsOneWidget);
    expect(
      await const PublicProfileDraftStore().load(p.identity.id),
      'Sample public profile issue',
    );
  });
  testWidgets('missing images and empty records remain usable', (t) async {
    await show(
      t,
      const Scaffold(body: PublicPhoto('assets/no-such-image.jpg')),
    );
    expect(find.text('Photo unavailable'), findsOneWidget);
    expect(t.takeException(), isNull);
    final p = copyProfile(
      (await repo.find('company-1'))!,
      services: [],
      projects: [],
      reviews: [],
    );
    await show(
      t,
      TechnicianProfileScreen(
        technicianId: p.identity.id,
        repository: _FixtureRepo(p),
      ),
    );
    await to(t, find.text('No public services listed yet'));
    expect(t.takeException(), isNull);
    await show(
      t,
      ProfessionalReviewsScreen(
        providerId: p.identity.id,
        repository: _FixtureRepo(p),
      ),
    );
    expect(find.text('No sample reviews yet'), findsOneWidget);
  });
  for (final width in [320.0, 600.0]) {
    testWidgets(
      'Hindi 2x text public pages at $width logical px have no layout exception',
      (t) async {
        final p = (await repo.find('company-1'))!;
        final screens = <Widget>[
          const TechnicianProfileScreen(technicianId: 'technician-2'),
          const TechnicianProfileScreen(technicianId: 'company-1'),
          ProfessionalServiceDetailScreen(
            providerId: p.identity.id,
            serviceId: p.services.first.id,
          ),
          ProfessionalPortfolioScreen(providerId: p.identity.id),
          ProfessionalProjectScreen(
            providerId: p.identity.id,
            projectId: p.projects.first.id,
          ),
          ProfessionalReviewsScreen(providerId: p.identity.id),
        ];
        for (final page in screens) {
          await show(t, page, language: 'hi', width: width, scale: 2);
          await t.drag(find.byType(ListView).first, const Offset(0, -450));
          await t.pumpAndSettle();
          expect(
            t.takeException(),
            isNull,
            reason: page.runtimeType.toString(),
          );
        }
      },
    );
  }
}
