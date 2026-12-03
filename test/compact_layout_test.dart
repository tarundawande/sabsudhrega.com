import 'package:flutter/material.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/account_type.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/verified_identity.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/customer_registration_data.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/demo_dashboard_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/account_type_registration_placeholder_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/otp_verification_screen.dart';
import 'package:sabsudhrega_frontend/features/legal/presentation/legal_page.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/customer_chat_models.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/customer_discovery_models.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/core/theme/app_theme.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/account_type_selection_screen.dart'
    as s0;
import 'package:sabsudhrega_frontend/features/auth/presentation/corporate_customer_registration_screen.dart'
    as s1;
import 'package:sabsudhrega_frontend/features/auth/presentation/email_login_view.dart'
    as s2;
import 'package:sabsudhrega_frontend/features/auth/presentation/individual_customer_registration_screen.dart'
    as s3;
import 'package:sabsudhrega_frontend/features/auth/presentation/individual_technician_registration_screen.dart'
    as s4;
import 'package:sabsudhrega_frontend/features/auth/presentation/mobile_login_view.dart'
    as s5;
import 'package:sabsudhrega_frontend/features/auth/presentation/service_professional_account_selection_screen.dart'
    as s6;
import 'package:sabsudhrega_frontend/features/auth/presentation/service_provider_company_registration_screen.dart'
    as s7;
import 'package:sabsudhrega_frontend/features/auth/presentation/signup_view.dart'
    as s8;
import 'package:sabsudhrega_frontend/features/company/presentation/company_dashboard.dart'
    as s9;
import 'package:sabsudhrega_frontend/features/company/presentation/company_portfolio_screen.dart'
    as s26;
import 'package:sabsudhrega_frontend/features/company/presentation/company_support_screen.dart'
    as s27;
import 'package:sabsudhrega_frontend/features/company/presentation/company_settings_screen.dart'
    as s28;
import 'package:sabsudhrega_frontend/features/corporate/presentation/corporate_dashboard.dart'
    as s10;
import 'package:sabsudhrega_frontend/features/corporate/presentation/screens/corporate_inner_screens.dart'
    as s11;
import 'package:sabsudhrega_frontend/features/customer/presentation/customer_chat_screen.dart'
    as s12;
import 'package:sabsudhrega_frontend/features/customer/presentation/customer_explore_screen.dart'
    as s13;
import 'package:sabsudhrega_frontend/features/customer/presentation/customer_requests_screen.dart'
    as s14;
import 'package:sabsudhrega_frontend/features/customer/presentation/individual_customer_dashboard.dart'
    as s15;
import 'package:sabsudhrega_frontend/features/customer/presentation/individual_customer_profile_screen.dart'
    as s16;
import 'package:sabsudhrega_frontend/features/customer/presentation/request_service_screen.dart'
    as s17;
import 'package:sabsudhrega_frontend/features/customer/presentation/screens/customer_screen_shells.dart'
    as s18;
import 'package:sabsudhrega_frontend/features/home/presentation/customer_home_view.dart'
    as s19;
import 'package:sabsudhrega_frontend/features/language/presentation/language_selector_screen.dart'
    as s20;
import 'package:sabsudhrega_frontend/features/legal/presentation/faq_screen.dart'
    as s21;
import 'package:sabsudhrega_frontend/features/legal/presentation/grievance_screen.dart'
    as s22;
import 'package:sabsudhrega_frontend/features/legal/presentation/legal_hub_screen.dart'
    as s23;
import 'package:sabsudhrega_frontend/features/technician/presentation/individual_technician_dashboard.dart'
    as s24;
import 'package:sabsudhrega_frontend/features/technician/presentation/screens/technician_inner_screens.dart'
    as s25;

void main() {
  for (final screen in const <Widget>[
    OtpVerificationScreen(
      identityType: AuthIdentityType.mobile,
      identifier: '9876543210',
    ),
    DemoDashboardScreen(
      account: DemoAccount(
        id: 'demo',
        accountType: AccountType.individualCustomer,
        mobileNumber: '',
        email: '',
        displayName: 'Demo Customer',
      ),
    ),
    AccountTypeRegistrationPlaceholderScreen(
      accountType: AccountType.individualCustomer,
    ),
    s0.AccountTypeNextStepView(type: AccountType.individualCustomer),
    s6.ServiceProfessionalRegistrationPlaceholderView(
      accountType: AccountType.individualTechnician,
    ),
    s3.RegistrationReviewScreen(
      data: CustomerRegistrationData(
        fullName: 'Demo Customer',
        savedAddresses: [
          CustomerAddress(
            label: 'home',
            state: 'Maharashtra',
            city: 'Pune',
            area: 'Kothrud',
            pincode: '411038',
            isDefault: true,
          ),
        ],
      ),
    ),
    LegalPageScreen(
      title: 'Terms of Service',
      body: '1. Terms\nService agreement and support information',
    ),
    s12.ChatDetailScreen(
      conversation: ChatConversation(
        id: '1',
        name: 'Rahul Sharma',
        type: 'Individual Technician',
        lastMessage: 'Service confirmed',
        time: '10:30',
        messages: [
          ChatMessage(text: 'Service confirmed', isMe: false, time: '10:30'),
        ],
      ),
    ),
    s18.WorkDetailScreen(
      item: WorkShowcaseItem(
        id: 'demo-work-1',
        title: 'Split AC deep cleaning',
        category: 'AC & Cooling',
        description: 'Complete indoor and outdoor unit cleaning.',
        professionalName: 'Rahul Sharma',
      ),
    ),
    s11.CorporateContractDetailScreen(
      contract: AmcContract(
        id: 'AMC-2026-001',
        provider: 'CoolCare Services Pvt Ltd',
        type: 'Comprehensive AMC',
        startDate: '01 Jan 2026',
        endDate: '31 Dec 2026',
        status: 'Active',
      ),
    ),
    s11.CorporateTicketDetailScreen(
      ticket: CorporateTicket(
        id: 'TKT-1001',
        title: 'AC not cooling',
        equipment: 'Split AC 1.5 Ton',
        provider: 'CoolCare Services Pvt Ltd',
        createdDate: '10 Nov 2026',
        status: 'Open',
      ),
    ),
    s0.AccountTypeSelectionScreen(),
    s1.CorporateCustomerRegistrationScreen(),
    s2.EmailLoginView(),
    s3.IndividualCustomerRegistrationScreen(),
    s4.IndividualTechnicianRegistrationScreen(),
    s5.MobileLoginView(),
    s6.ServiceProfessionalAccountSelectionScreen(),
    s7.ServiceProviderCompanyRegistrationScreen(),
    s8.SignupView(),
    s9.ServiceProviderCompanyDashboard(),
    s9.CompanyProfileScreen(),
    s26.CompanyPortfolioScreen(companyId: 'compact-company'),
    s27.CompanySupportScreen(companyId: 'compact-company'),
    s28.CompanySettingsScreen(companyId: 'compact-company'),
    s10.CorporateCustomerDashboard(),
    s10.CorporateProfileScreen(),
    s11.CorporateContractsScreen(),
    s11.CorporateEquipmentScreen(),
    s11.CorporateTicketsScreen(),
    s11.CorporateServiceHistoryScreen(),
    s11.CorporateBillingScreen(),
    s11.CorporateProvidersScreen(),
    s11.CorporateBranchesScreen(),
    s11.RaiseMaintenanceRequestScreen(),
    s11.CorporateInvitationsScreen(),
    s12.CustomerChatScreen(),
    s13.CustomerExploreScreen(),
    s14.CustomerRequestsScreen(),
    s15.IndividualCustomerDashboard(),
    s16.IndividualCustomerProfileScreen(),
    s17.RequestServiceScreen(),
    s18.ServiceCategoryDetailScreen(
      categoryId: 'ac-cooling',
      categoryName: 'AC & Cooling',
    ),
    s18.TechnicianProfileScreen(
      technicianId: 'demo-tech-1',
      name: 'Rahul Sharma',
    ),
    s18.RequirementDetailScreen(requirementId: 'REQ-1001'),
    s18.TechnicianSearchResultsScreen(),
    s18.SavedProfessionalsScreen(),
    s18.CustomerNotificationsScreen(),
    s18.PostRequirementScreen(),
    s19.CustomerHomeView(),
    s20.LanguageSelectorScreen(),
    s21.FaqScreen(),
    s22.GrievanceScreen(),
    s22.ReportUserScreen(),
    s23.LegalSupportHubScreen(),
    s24.IndividualTechnicianDashboard(),
    s25.TechnicianRequirementsScreen(),
    s25.TechnicianJobsScreen(),
    s25.TechnicianServicesScreen(),
    s25.TechnicianLocationsScreen(),
    s25.TechnicianPortfolioScreen(),
    s25.TechnicianProfileScreen(),
  ]) {
    testWidgets('Compact Hindi layout: ${screen.runtimeType}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('hi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: screen,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(screen.runtimeType), findsOneWidget);
    });
  }
}
