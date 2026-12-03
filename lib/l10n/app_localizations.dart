import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @p1bProfile.
  ///
  /// In en, this message translates to:
  /// **'Professional profile'**
  String get p1bProfile;

  /// No description provided for @p1bCompany.
  ///
  /// In en, this message translates to:
  /// **'Company profile'**
  String get p1bCompany;

  /// No description provided for @p1bDemo.
  ///
  /// In en, this message translates to:
  /// **'Fictional demo · Illustrative photos, work and reviews'**
  String get p1bDemo;

  /// No description provided for @p1bNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Demo — not verified'**
  String get p1bNotVerified;

  /// No description provided for @p1bVerification.
  ///
  /// In en, this message translates to:
  /// **'Verification explained'**
  String get p1bVerification;

  /// No description provided for @p1bVerificationBody.
  ///
  /// In en, this message translates to:
  /// **'This is a fictional demo profile. Identity, qualifications, business status and GST have not been verified. Illustrative stock photos do not identify real providers. Public credential examples below are not genuine certificates.'**
  String get p1bVerificationBody;

  /// No description provided for @p1bExperience.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get p1bExperience;

  /// No description provided for @p1bBusinessYears.
  ///
  /// In en, this message translates to:
  /// **'Years in business'**
  String get p1bBusinessYears;

  /// No description provided for @p1bCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed work'**
  String get p1bCompleted;

  /// No description provided for @p1bTeam.
  ///
  /// In en, this message translates to:
  /// **'Team capacity'**
  String get p1bTeam;

  /// No description provided for @p1bServices.
  ///
  /// In en, this message translates to:
  /// **'Services & pricing'**
  String get p1bServices;

  /// No description provided for @p1bPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Work portfolio'**
  String get p1bPortfolio;

  /// No description provided for @p1bReviews.
  ///
  /// In en, this message translates to:
  /// **'Ratings & reviews'**
  String get p1bReviews;

  /// No description provided for @p1bAbout.
  ///
  /// In en, this message translates to:
  /// **'About & expertise'**
  String get p1bAbout;

  /// No description provided for @p1bAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability & coverage'**
  String get p1bAvailability;

  /// No description provided for @p1bLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages spoken'**
  String get p1bLanguages;

  /// No description provided for @p1bCredentials.
  ///
  /// In en, this message translates to:
  /// **'Qualifications & public credentials'**
  String get p1bCredentials;

  /// No description provided for @p1bBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business information'**
  String get p1bBusiness;

  /// No description provided for @p1bBranches.
  ///
  /// In en, this message translates to:
  /// **'Service branches'**
  String get p1bBranches;

  /// No description provided for @p1bCapabilities.
  ///
  /// In en, this message translates to:
  /// **'Residential & commercial service capability'**
  String get p1bCapabilities;

  /// No description provided for @p1bGst.
  ///
  /// In en, this message translates to:
  /// **'GST status: not verified in this demo. Confirm tax treatment in the quotation.'**
  String get p1bGst;

  /// No description provided for @p1bAmc.
  ///
  /// In en, this message translates to:
  /// **'AMC & maintenance'**
  String get p1bAmc;

  /// No description provided for @p1bAmcBody.
  ///
  /// In en, this message translates to:
  /// **'Sample maintenance plans are available for eligible services. Equipment, visit frequency, exclusions and price require an agreed quotation. No contract is created here.'**
  String get p1bAmcBody;

  /// No description provided for @p1bWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty & service terms'**
  String get p1bWarranty;

  /// No description provided for @p1bQuote.
  ///
  /// In en, this message translates to:
  /// **'Request quotation'**
  String get p1bQuote;

  /// No description provided for @p1bAllWork.
  ///
  /// In en, this message translates to:
  /// **'View all work'**
  String get p1bAllWork;

  /// No description provided for @p1bAllServices.
  ///
  /// In en, this message translates to:
  /// **'View all services'**
  String get p1bAllServices;

  /// No description provided for @p1bService.
  ///
  /// In en, this message translates to:
  /// **'Service details'**
  String get p1bService;

  /// No description provided for @p1bScope.
  ///
  /// In en, this message translates to:
  /// **'Scope of work'**
  String get p1bScope;

  /// No description provided for @p1bIncluded.
  ///
  /// In en, this message translates to:
  /// **'What\'s included'**
  String get p1bIncluded;

  /// No description provided for @p1bExcluded.
  ///
  /// In en, this message translates to:
  /// **'Not included'**
  String get p1bExcluded;

  /// No description provided for @p1bDuration.
  ///
  /// In en, this message translates to:
  /// **'Estimated duration'**
  String get p1bDuration;

  /// No description provided for @p1bPriceNote.
  ///
  /// In en, this message translates to:
  /// **'Illustrative INR prices · Not a final quotation'**
  String get p1bPriceNote;

  /// No description provided for @p1bFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed sample price'**
  String get p1bFixed;

  /// No description provided for @p1bStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting price'**
  String get p1bStarting;

  /// No description provided for @p1bInspection.
  ///
  /// In en, this message translates to:
  /// **'Inspection charge'**
  String get p1bInspection;

  /// No description provided for @p1bQuotation.
  ///
  /// In en, this message translates to:
  /// **'Quotation required'**
  String get p1bQuotation;

  /// No description provided for @p1bVisitFee.
  ///
  /// In en, this message translates to:
  /// **'Visit charge'**
  String get p1bVisitFee;

  /// No description provided for @p1bNoExtraVisit.
  ///
  /// In en, this message translates to:
  /// **'No additional visit fee in this sample'**
  String get p1bNoExtraVisit;

  /// No description provided for @p1bConfirmFee.
  ///
  /// In en, this message translates to:
  /// **'Confirm visit charges before accepting a quote'**
  String get p1bConfirmFee;

  /// No description provided for @p1bApplies.
  ///
  /// In en, this message translates to:
  /// **'Suitable for'**
  String get p1bApplies;

  /// No description provided for @p1bEligible.
  ///
  /// In en, this message translates to:
  /// **'AMC eligible · Ask for a maintenance quote'**
  String get p1bEligible;

  /// No description provided for @p1bChooseService.
  ///
  /// In en, this message translates to:
  /// **'Choose the service you need'**
  String get p1bChooseService;

  /// No description provided for @p1bContinueSelected.
  ///
  /// In en, this message translates to:
  /// **'Continue with your selected service'**
  String get p1bContinueSelected;

  /// No description provided for @p1bRequestNotice.
  ///
  /// In en, this message translates to:
  /// **'This entry saves a local demo requirement only. No professional is contacted and no booking, slot, quote or payment is confirmed.'**
  String get p1bRequestNotice;

  /// No description provided for @p1bChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get p1bChat;

  /// No description provided for @p1bChatBody.
  ///
  /// In en, this message translates to:
  /// **'A secure conversation for this professional requires a connected messaging service. No message has been sent. Your selected profile is preserved; an unrelated inbox will not be opened.'**
  String get p1bChatBody;

  /// No description provided for @p1bShare.
  ///
  /// In en, this message translates to:
  /// **'Share profile'**
  String get p1bShare;

  /// No description provided for @p1bShareBody.
  ///
  /// In en, this message translates to:
  /// **'Public profile links require backend integration. You can copy this local demo reference; it is not a public website or a delivered message.'**
  String get p1bShareBody;

  /// No description provided for @p1bCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy demo reference'**
  String get p1bCopy;

  /// No description provided for @p1bCopied.
  ///
  /// In en, this message translates to:
  /// **'Demo reference copied'**
  String get p1bCopied;

  /// No description provided for @p1bReport.
  ///
  /// In en, this message translates to:
  /// **'Report profile'**
  String get p1bReport;

  /// No description provided for @p1bReportHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the profile issue. This is a local draft, not a submitted complaint.'**
  String get p1bReportHint;

  /// No description provided for @p1bSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save local report draft'**
  String get p1bSaveDraft;

  /// No description provided for @p1bDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved on this device. No report was submitted.'**
  String get p1bDraftSaved;

  /// No description provided for @p1bEnterReport.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 10 characters'**
  String get p1bEnterReport;

  /// No description provided for @p1bProject.
  ///
  /// In en, this message translates to:
  /// **'Project details'**
  String get p1bProject;

  /// No description provided for @p1bCompletion.
  ///
  /// In en, this message translates to:
  /// **'Sample completion date'**
  String get p1bCompletion;

  /// No description provided for @p1bLocation.
  ///
  /// In en, this message translates to:
  /// **'General project location'**
  String get p1bLocation;

  /// No description provided for @p1bEquipment.
  ///
  /// In en, this message translates to:
  /// **'Materials & equipment'**
  String get p1bEquipment;

  /// No description provided for @p1bHighlights.
  ///
  /// In en, this message translates to:
  /// **'Project highlights'**
  String get p1bHighlights;

  /// No description provided for @p1bRelated.
  ///
  /// In en, this message translates to:
  /// **'Related service'**
  String get p1bRelated;

  /// No description provided for @p1bFeedback.
  ///
  /// In en, this message translates to:
  /// **'Sample customer feedback'**
  String get p1bFeedback;

  /// No description provided for @p1bBeforeAfter.
  ///
  /// In en, this message translates to:
  /// **'Before & after'**
  String get p1bBeforeAfter;

  /// No description provided for @p1bBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get p1bBefore;

  /// No description provided for @p1bAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get p1bAfter;

  /// No description provided for @p1bNoPair.
  ///
  /// In en, this message translates to:
  /// **'No before/after photo pair provided for this sample project.'**
  String get p1bNoPair;

  /// No description provided for @p1bPhotoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo unavailable'**
  String get p1bPhotoUnavailable;

  /// No description provided for @p1bPhotos.
  ///
  /// In en, this message translates to:
  /// **'Project photos'**
  String get p1bPhotos;

  /// No description provided for @p1bNoReviews.
  ///
  /// In en, this message translates to:
  /// **'No sample reviews yet'**
  String get p1bNoReviews;

  /// No description provided for @p1bNoReviewHint.
  ///
  /// In en, this message translates to:
  /// **'No reviews match this selection. Clear the rating filter or explore another sample profile.'**
  String get p1bNoReviewHint;

  /// No description provided for @p1bNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get p1bNewest;

  /// No description provided for @p1bHighest.
  ///
  /// In en, this message translates to:
  /// **'Highest rating'**
  String get p1bHighest;

  /// No description provided for @p1bLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest rating'**
  String get p1bLowest;

  /// No description provided for @p1bAllRatings.
  ///
  /// In en, this message translates to:
  /// **'All ratings'**
  String get p1bAllRatings;

  /// No description provided for @p1bResponse.
  ///
  /// In en, this message translates to:
  /// **'Sample professional response'**
  String get p1bResponse;

  /// No description provided for @p1bUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This record is unavailable or does not belong to this professional.'**
  String get p1bUnavailable;

  /// No description provided for @p1bRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not load this profile. Try again.'**
  String get p1bRetry;

  /// No description provided for @p1bEmptyServices.
  ///
  /// In en, this message translates to:
  /// **'No public services listed yet'**
  String get p1bEmptyServices;

  /// No description provided for @p1bEmptyPortfolio.
  ///
  /// In en, this message translates to:
  /// **'No public projects listed yet'**
  String get p1bEmptyPortfolio;

  /// No description provided for @p1bPublicOnly.
  ///
  /// In en, this message translates to:
  /// **'Public demo information only · No private employee, identity or financial documents'**
  String get p1bPublicOnly;

  /// No description provided for @discoverDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo marketplace · Illustrative photos and ratings'**
  String get discoverDemo;

  /// No description provided for @discoverWork.
  ///
  /// In en, this message translates to:
  /// **'Top Professionals & Their Work'**
  String get discoverWork;

  /// No description provided for @discoverWorkHint.
  ///
  /// In en, this message translates to:
  /// **'Meet the people and teams behind sample projects.'**
  String get discoverWorkHint;

  /// No description provided for @discoverViewWork.
  ///
  /// In en, this message translates to:
  /// **'View work'**
  String get discoverViewWork;

  /// No description provided for @discoverViewAll.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get discoverViewAll;

  /// No description provided for @discoverResults.
  ///
  /// In en, this message translates to:
  /// **'Matching professionals'**
  String get discoverResults;

  /// No description provided for @discoverRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get discoverRecent;

  /// No description provided for @discoverSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get discoverSuggestions;

  /// No description provided for @discoverClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get discoverClear;

  /// No description provided for @discoverLocal.
  ///
  /// In en, this message translates to:
  /// **'Selected city only'**
  String get discoverLocal;

  /// No description provided for @discoverAnyCity.
  ///
  /// In en, this message translates to:
  /// **'All demo cities'**
  String get discoverAnyCity;

  /// No description provided for @discoverSort.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get discoverSort;

  /// No description provided for @discoverRelevant.
  ///
  /// In en, this message translates to:
  /// **'Local first'**
  String get discoverRelevant;

  /// No description provided for @discoverRating.
  ///
  /// In en, this message translates to:
  /// **'Highest rating'**
  String get discoverRating;

  /// No description provided for @discoverExperience.
  ///
  /// In en, this message translates to:
  /// **'Most experienced'**
  String get discoverExperience;

  /// No description provided for @discoverEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching demo professionals. Try another city, search or filter.'**
  String get discoverEmpty;

  /// No description provided for @discoverUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This professional is unavailable.'**
  String get discoverUnavailable;

  /// No description provided for @discoverRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get discoverRetry;

  /// No description provided for @discoverLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load local discovery data.'**
  String get discoverLoadError;

  /// No description provided for @discoverSave.
  ///
  /// In en, this message translates to:
  /// **'Save professional'**
  String get discoverSave;

  /// No description provided for @discoverSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved professional'**
  String get discoverSaved;

  /// No description provided for @discoverDemoSettings.
  ///
  /// In en, this message translates to:
  /// **'Demo data settings'**
  String get discoverDemoSettings;

  /// No description provided for @discoverSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected service'**
  String get discoverSelected;

  /// No description provided for @discoverBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse services'**
  String get discoverBrowse;

  /// No description provided for @discoverSearchAll.
  ///
  /// In en, this message translates to:
  /// **'Search all results'**
  String get discoverSearchAll;

  /// No description provided for @discoverQuote.
  ///
  /// In en, this message translates to:
  /// **'Quote on request'**
  String get discoverQuote;

  /// No description provided for @discoverNoWork.
  ///
  /// In en, this message translates to:
  /// **'No sample projects available.'**
  String get discoverNoWork;

  /// No description provided for @discoverCityHint.
  ///
  /// In en, this message translates to:
  /// **'Demo location'**
  String get discoverCityHint;

  /// No description provided for @discoverReviews.
  ///
  /// In en, this message translates to:
  /// **'sample reviews'**
  String get discoverReviews;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Sabsudhrega'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Har Kaam Ka, Sahi Technician.'**
  String get tagline;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Sabsudhrega'**
  String get welcomeTitle;

  /// No description provided for @serviceProfessionalRegistration.
  ///
  /// In en, this message translates to:
  /// **'Service professional registration'**
  String get serviceProfessionalRegistration;

  /// No description provided for @mobileOrEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number or email'**
  String get mobileOrEmailLabel;

  /// No description provided for @mobileOrEmailHint.
  ///
  /// In en, this message translates to:
  /// **'9876543210 or you@example.com'**
  String get mobileOrEmailHint;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @validationEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number or email address.'**
  String get validationEmpty;

  /// No description provided for @validationEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get validationEmail;

  /// No description provided for @validationMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number.'**
  String get validationMobile;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orDivider;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithFacebook.
  ///
  /// In en, this message translates to:
  /// **'Continue with Facebook'**
  String get continueWithFacebook;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// No description provided for @providerCtaTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you a Service Professional?'**
  String get providerCtaTitle;

  /// No description provided for @providerCtaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join as an Individual Technician or Business'**
  String get providerCtaSubtitle;

  /// No description provided for @footerCopyright.
  ///
  /// In en, this message translates to:
  /// **'© TEETASK. All rights reserved.'**
  String get footerCopyright;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAndConditions;

  /// No description provided for @termsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions coming soon.'**
  String get termsComingSoon;

  /// No description provided for @verificationContinue.
  ///
  /// In en, this message translates to:
  /// **'Verification will continue in the next step.'**
  String get verificationContinue;

  /// No description provided for @providerRegistrationContinue.
  ///
  /// In en, this message translates to:
  /// **'Service professional registration will continue after authentication.'**
  String get providerRegistrationContinue;

  /// No description provided for @googleComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in coming soon.'**
  String get googleComingSoon;

  /// No description provided for @appleComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Apple sign-in coming soon.'**
  String get appleComingSoon;

  /// No description provided for @facebookComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Facebook sign-in coming soon.'**
  String get facebookComingSoon;

  /// No description provided for @customerHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer Home'**
  String get customerHomeTitle;

  /// No description provided for @browseAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Browse services as a guest.'**
  String get browseAsGuest;

  /// No description provided for @languageSelectorTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get languageSelectorTitle;

  /// No description provided for @searchLanguages.
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get searchLanguages;

  /// No description provided for @popularLanguages.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get popularLanguages;

  /// No description provided for @indianLanguages.
  ///
  /// In en, this message translates to:
  /// **'Indian Languages'**
  String get indianLanguages;

  /// No description provided for @internationalLanguages.
  ///
  /// In en, this message translates to:
  /// **'International Languages'**
  String get internationalLanguages;

  /// No description provided for @selectedLanguage.
  ///
  /// In en, this message translates to:
  /// **'Selected language'**
  String get selectedLanguage;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @languageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Language updated.'**
  String get languageUpdated;

  /// No description provided for @continueWithMobile.
  ///
  /// In en, this message translates to:
  /// **'Continue with Mobile Number'**
  String get continueWithMobile;

  /// No description provided for @continueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with Email'**
  String get continueWithEmail;

  /// No description provided for @mobileLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Mobile Number'**
  String get mobileLoginTitle;

  /// No description provided for @countryCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Country code'**
  String get countryCodeLabel;

  /// No description provided for @mobileNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumberLabel;

  /// No description provided for @emailLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Email'**
  String get emailLoginTitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @accountTypeSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get accountTypeSelectionTitle;

  /// No description provided for @accountTypeSelectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How would you like to join Sabsudhrega?'**
  String get accountTypeSelectionSubtitle;

  /// No description provided for @individualCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'I Need a Service'**
  String get individualCustomerTitle;

  /// No description provided for @individualCustomerDescription.
  ///
  /// In en, this message translates to:
  /// **'Find trusted technicians for home or personal work.'**
  String get individualCustomerDescription;

  /// No description provided for @individualTechnicianTitle.
  ///
  /// In en, this message translates to:
  /// **'I Am a Technician'**
  String get individualTechnicianTitle;

  /// No description provided for @individualTechnicianDescription.
  ///
  /// In en, this message translates to:
  /// **'Get work through your skills and services.'**
  String get individualTechnicianDescription;

  /// No description provided for @serviceProviderCompanyTitle.
  ///
  /// In en, this message translates to:
  /// **'My Service Company'**
  String get serviceProviderCompanyTitle;

  /// No description provided for @serviceProviderCompanyDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage your company, team and services.'**
  String get serviceProviderCompanyDescription;

  /// No description provided for @corporateCustomerCompanyTitle.
  ///
  /// In en, this message translates to:
  /// **'My Company Needs Maintenance'**
  String get corporateCustomerCompanyTitle;

  /// No description provided for @corporateCustomerCompanyDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage AMC, equipment and maintenance requests.'**
  String get corporateCustomerCompanyDescription;

  /// No description provided for @accountTypeNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next steps for this account type will be available soon.'**
  String get accountTypeNextStep;

  /// No description provided for @accountTypeSelectionHeading.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Account Type'**
  String get accountTypeSelectionHeading;

  /// No description provided for @accountTypeIndividualCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Individual Customer'**
  String get accountTypeIndividualCustomerTitle;

  /// No description provided for @accountTypeIndividualCustomerDescription.
  ///
  /// In en, this message translates to:
  /// **'Book services for your home or personal work.'**
  String get accountTypeIndividualCustomerDescription;

  /// No description provided for @accountTypeIndividualTechnicianTitle.
  ///
  /// In en, this message translates to:
  /// **'Individual Technician'**
  String get accountTypeIndividualTechnicianTitle;

  /// No description provided for @accountTypeIndividualTechnicianDescription.
  ///
  /// In en, this message translates to:
  /// **'I do repair or service work and want to get jobs.'**
  String get accountTypeIndividualTechnicianDescription;

  /// No description provided for @accountTypeServiceProviderTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Provider Company / Business'**
  String get accountTypeServiceProviderTitle;

  /// No description provided for @accountTypeServiceProviderDescription.
  ///
  /// In en, this message translates to:
  /// **'My company or business provides services to customers.'**
  String get accountTypeServiceProviderDescription;

  /// No description provided for @accountTypeCorporateCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Corporate Customer Company (AMC Customer)'**
  String get accountTypeCorporateCustomerTitle;

  /// No description provided for @accountTypeCorporateCustomerDescription.
  ///
  /// In en, this message translates to:
  /// **'My company needs AMC and maintenance for its equipment.'**
  String get accountTypeCorporateCustomerDescription;

  /// No description provided for @accountTypePlaceholderBadge.
  ///
  /// In en, this message translates to:
  /// **'Registration coming soon'**
  String get accountTypePlaceholderBadge;

  /// No description provided for @accountTypePlaceholderNote.
  ///
  /// In en, this message translates to:
  /// **'This registration form is not ready yet. No account has been created - your account will be created only after this form is completed.'**
  String get accountTypePlaceholderNote;

  /// No description provided for @individualCustomerRegistrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Individual Customer Registration'**
  String get individualCustomerRegistrationTitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get fullNameHint;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required.'**
  String get fullNameRequired;

  /// No description provided for @verifiedMobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified Mobile Number'**
  String get verifiedMobileLabel;

  /// No description provided for @verifiedEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified Email'**
  String get verifiedEmailLabel;

  /// No description provided for @verifiedIndicator.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedIndicator;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @savedAddressSection.
  ///
  /// In en, this message translates to:
  /// **'Registered Address'**
  String get savedAddressSection;

  /// No description provided for @addAddress.
  ///
  /// In en, this message translates to:
  /// **'Add Address'**
  String get addAddress;

  /// No description provided for @saveAddress.
  ///
  /// In en, this message translates to:
  /// **'Save Address'**
  String get saveAddress;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address Label'**
  String get addressLabel;

  /// No description provided for @homeLabel.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeLabel;

  /// No description provided for @officeLabel.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get officeLabel;

  /// No description provided for @otherLabel.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherLabel;

  /// No description provided for @stateLabel.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get stateLabel;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @areaLabel.
  ///
  /// In en, this message translates to:
  /// **'Area / Locality'**
  String get areaLabel;

  /// No description provided for @pincodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pincode'**
  String get pincodeLabel;

  /// No description provided for @fullAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Address (optional)'**
  String get fullAddressLabel;

  /// No description provided for @defaultAddress.
  ///
  /// In en, this message translates to:
  /// **'Default address'**
  String get defaultAddress;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get requiredField;

  /// No description provided for @pincodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 6-digit pincode.'**
  String get pincodeInvalid;

  /// No description provided for @atLeastOneAddress.
  ///
  /// In en, this message translates to:
  /// **'Add at least one saved address.'**
  String get atLeastOneAddress;

  /// No description provided for @currentServiceLocationSection.
  ///
  /// In en, this message translates to:
  /// **'Current Service Location'**
  String get currentServiceLocationSection;

  /// No description provided for @useCurrentGpsLocation.
  ///
  /// In en, this message translates to:
  /// **'Use Current GPS Location'**
  String get useCurrentGpsLocation;

  /// No description provided for @gpsPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Location permission is requested only after you choose this option.'**
  String get gpsPermissionMessage;

  /// No description provided for @chooseSavedAddress.
  ///
  /// In en, this message translates to:
  /// **'Choose Saved Address'**
  String get chooseSavedAddress;

  /// No description provided for @searchAnotherLocation.
  ///
  /// In en, this message translates to:
  /// **'Search Another Location'**
  String get searchAnotherLocation;

  /// No description provided for @selectedServiceLocation.
  ///
  /// In en, this message translates to:
  /// **'Selected service location'**
  String get selectedServiceLocation;

  /// No description provided for @changeLocation.
  ///
  /// In en, this message translates to:
  /// **'Change Location'**
  String get changeLocation;

  /// No description provided for @noServiceLocationSelected.
  ///
  /// In en, this message translates to:
  /// **'No service location selected.'**
  String get noServiceLocationSelected;

  /// No description provided for @reviewRegistration.
  ///
  /// In en, this message translates to:
  /// **'Review Registration'**
  String get reviewRegistration;

  /// No description provided for @temporaryReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration Review'**
  String get temporaryReviewTitle;

  /// No description provided for @temporaryReviewMessage.
  ///
  /// In en, this message translates to:
  /// **'This is a temporary review screen. No account has been created.'**
  String get temporaryReviewMessage;

  /// No description provided for @editRegistration.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editRegistration;

  /// No description provided for @verifiedMobileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Verified mobile number will appear here.'**
  String get verifiedMobileUnavailable;

  /// No description provided for @verifiedEmailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Verified email will appear here if available.'**
  String get verifiedEmailUnavailable;

  /// No description provided for @otpVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'OTP Verification'**
  String get otpVerificationTitle;

  /// No description provided for @verifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyButton;

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// No description provided for @incorrectOtp.
  ///
  /// In en, this message translates to:
  /// **'Incorrect OTP. Use 123456 for the demo.'**
  String get incorrectOtp;

  /// No description provided for @demoAuthDisabled.
  ///
  /// In en, this message translates to:
  /// **'Demo authentication is disabled in this build.'**
  String get demoAuthDisabled;

  /// No description provided for @serviceProfessionalSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Join as a Service Professional'**
  String get serviceProfessionalSelectionTitle;

  /// No description provided for @serviceProfessionalSelectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to register on Sabsudhrega.'**
  String get serviceProfessionalSelectionSubtitle;

  /// No description provided for @addressSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Address'**
  String get addressSectionTitle;

  /// No description provided for @addressSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN code to find your location automatically.'**
  String get addressSectionSubtitle;

  /// No description provided for @pincodeInputLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN Code'**
  String get pincodeInputLabel;

  /// No description provided for @pincodeLookupLoading.
  ///
  /// In en, this message translates to:
  /// **'Finding your location...'**
  String get pincodeLookupLoading;

  /// No description provided for @pincodeInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 6-digit PIN code.'**
  String get pincodeInvalidError;

  /// No description provided for @pincodeNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'No post office found for this PIN code. Check the PIN code and try again.'**
  String get pincodeNotFoundError;

  /// No description provided for @pincodeNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error. Check your internet connection and try again.'**
  String get pincodeNetworkError;

  /// No description provided for @pincodeApiError.
  ///
  /// In en, this message translates to:
  /// **'Could not fetch location details. Please try again.'**
  String get pincodeApiError;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// No description provided for @districtLabel.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get districtLabel;

  /// No description provided for @postOfficeLabel.
  ///
  /// In en, this message translates to:
  /// **'Post Office / Area'**
  String get postOfficeLabel;

  /// No description provided for @selectPostOfficeHint.
  ///
  /// In en, this message translates to:
  /// **'Select Post Office / Area'**
  String get selectPostOfficeHint;

  /// No description provided for @postOfficeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Select your Post Office / Area.'**
  String get postOfficeRequiredError;

  /// No description provided for @houseNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'House / Flat / Door Number'**
  String get houseNumberLabel;

  /// No description provided for @buildingLabel.
  ///
  /// In en, this message translates to:
  /// **'Building / Apartment / Society'**
  String get buildingLabel;

  /// No description provided for @streetLabel.
  ///
  /// In en, this message translates to:
  /// **'Street / Road / Locality'**
  String get streetLabel;

  /// No description provided for @landmarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get landmarkLabel;

  /// No description provided for @optionalField.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optionalField;

  /// No description provided for @houseNumberRequiredError.
  ///
  /// In en, this message translates to:
  /// **'House / Flat / Door Number is required.'**
  String get houseNumberRequiredError;

  /// No description provided for @streetRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Street / Road / Locality is required.'**
  String get streetRequiredError;

  /// No description provided for @autoFilledFromPincode.
  ///
  /// In en, this message translates to:
  /// **'Filled automatically from your PIN code'**
  String get autoFilledFromPincode;

  /// No description provided for @addressSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Address saved.'**
  String get addressSavedMessage;

  /// No description provided for @fullNameInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name (at least 2 characters).'**
  String get fullNameInvalidError;

  /// No description provided for @registrationPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Registration will be completed once the Sabsudhrega backend is connected. Your details are saved in this review only.'**
  String get registrationPendingMessage;

  /// No description provided for @locationDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Location Details (from PIN code)'**
  String get locationDetailsLabel;

  /// No description provided for @personalDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Personal Details'**
  String get personalDetailsLabel;

  /// No description provided for @aadhaarHelp.
  ///
  /// In en, this message translates to:
  /// **'Your Aadhaar number is used only to verify your identity.'**
  String get aadhaarHelp;

  /// No description provided for @aadhaarHint.
  ///
  /// In en, this message translates to:
  /// **'12-digit Aadhaar number'**
  String get aadhaarHint;

  /// No description provided for @aadhaarInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 12-digit Aadhaar number.'**
  String get aadhaarInvalidError;

  /// No description provided for @aadhaarLabel.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Number'**
  String get aadhaarLabel;

  /// No description provided for @addAnotherCoverage.
  ///
  /// In en, this message translates to:
  /// **'Add another coverage area'**
  String get addAnotherCoverage;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// No description provided for @addCoverageArea.
  ///
  /// In en, this message translates to:
  /// **'Add coverage area'**
  String get addCoverageArea;

  /// No description provided for @addWorkLocationAsCoverage.
  ///
  /// In en, this message translates to:
  /// **'Add work location as a coverage area'**
  String get addWorkLocationAsCoverage;

  /// No description provided for @addressAndCoverageLabel.
  ///
  /// In en, this message translates to:
  /// **'Address & Coverage'**
  String get addressAndCoverageLabel;

  /// No description provided for @addressProofLabel.
  ///
  /// In en, this message translates to:
  /// **'Address Proof'**
  String get addressProofLabel;

  /// No description provided for @addressProofRequired.
  ///
  /// In en, this message translates to:
  /// **'Address proof document is required.'**
  String get addressProofRequired;

  /// No description provided for @backButton.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backButton;

  /// No description provided for @cameraOption.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraOption;

  /// No description provided for @cancelOption.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelOption;

  /// No description provided for @catalogLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load services. Please try again.'**
  String get catalogLoadError;

  /// No description provided for @categoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesLabel;

  /// No description provided for @changeButton.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeButton;

  /// No description provided for @changePhotoButton.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhotoButton;

  /// No description provided for @chooseDocumentSource.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get chooseDocumentSource;

  /// No description provided for @choosePhotoButton.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get choosePhotoButton;

  /// No description provided for @choosePhotoSource.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get choosePhotoSource;

  /// No description provided for @chooseSubcategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Choose one or more sub-services'**
  String get chooseSubcategoriesHint;

  /// No description provided for @completeAllSectionsMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete the highlighted sections before continuing.'**
  String get completeAllSectionsMessage;

  /// No description provided for @continueLater.
  ///
  /// In en, this message translates to:
  /// **'Continue later'**
  String get continueLater;

  /// No description provided for @coverageAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'This coverage area is already added.'**
  String get coverageAlreadyAdded;

  /// No description provided for @coverageAreasSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Areas where you can take jobs'**
  String get coverageAreasSubtitle;

  /// No description provided for @coverageAreasTitle.
  ///
  /// In en, this message translates to:
  /// **'Coverage Areas'**
  String get coverageAreasTitle;

  /// No description provided for @coverageEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No coverage areas added yet.'**
  String get coverageEmptyHint;

  /// No description provided for @coverageFormHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter a PIN code for an area you serve.'**
  String get coverageFormHelper;

  /// No description provided for @coverageFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a coverage area'**
  String get coverageFormTitle;

  /// No description provided for @coverageRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Add at least one coverage area.'**
  String get coverageRequiredError;

  /// No description provided for @dashboardRestrictedNote.
  ///
  /// In en, this message translates to:
  /// **'You can browse the app, but taking jobs starts after your profile is approved.'**
  String get dashboardRestrictedNote;

  /// No description provided for @documentUploadHint.
  ///
  /// In en, this message translates to:
  /// **'Upload a clear photo or PDF of your document.'**
  String get documentUploadHint;

  /// No description provided for @doneButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneButton;

  /// No description provided for @amcDraftSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'AMC enquiry draft saved locally.'**
  String get amcDraftSavedMessage;

  /// No description provided for @amcBranchLabel.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get amcBranchLabel;

  /// No description provided for @amcFrequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Visit frequency'**
  String get amcFrequencyLabel;

  /// No description provided for @reviewAmcButton.
  ///
  /// In en, this message translates to:
  /// **'Review enquiry'**
  String get reviewAmcButton;

  /// No description provided for @saveAmcDraftButton.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get saveAmcDraftButton;

  /// No description provided for @reviewAmcTitle.
  ///
  /// In en, this message translates to:
  /// **'Review AMC enquiry'**
  String get reviewAmcTitle;

  /// No description provided for @providerLabel.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get providerLabel;

  /// No description provided for @notProvidedLabel.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvidedLabel;

  /// No description provided for @editAmcButton.
  ///
  /// In en, this message translates to:
  /// **'Edit enquiry'**
  String get editAmcButton;

  /// No description provided for @enquiryIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Enquiry ID'**
  String get enquiryIdLabel;

  /// No description provided for @myAmcEnquiriesTitle.
  ///
  /// In en, this message translates to:
  /// **'My AMC enquiries'**
  String get myAmcEnquiriesTitle;

  /// No description provided for @noAmcEnquiriesMessage.
  ///
  /// In en, this message translates to:
  /// **'No AMC enquiries yet.'**
  String get noAmcEnquiriesMessage;

  /// No description provided for @enquiryDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Enquiry details'**
  String get enquiryDetailsTitle;

  /// No description provided for @amcStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get amcStatusLabel;

  /// No description provided for @amcStatusTrackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Status tracking'**
  String get amcStatusTrackingTitle;

  /// No description provided for @simulateNextStatusButton.
  ///
  /// In en, this message translates to:
  /// **'Simulate next status'**
  String get simulateNextStatusButton;

  /// No description provided for @amcStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get amcStatusDraft;

  /// No description provided for @amcStatusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get amcStatusSubmitted;

  /// No description provided for @amcStatusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get amcStatusUnderReview;

  /// No description provided for @amcStatusQuoted.
  ///
  /// In en, this message translates to:
  /// **'Quote received'**
  String get amcStatusQuoted;

  /// No description provided for @amcStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get amcStatusAccepted;

  /// No description provided for @draftRestoredMessage.
  ///
  /// In en, this message translates to:
  /// **'Draft restored. Finish the remaining steps.'**
  String get draftRestoredMessage;

  /// No description provided for @draftSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Draft saved. You can continue later.'**
  String get draftSavedMessage;

  /// No description provided for @fileOption.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get fileOption;

  /// No description provided for @galleryOption.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get galleryOption;

  /// No description provided for @identityProofLabel.
  ///
  /// In en, this message translates to:
  /// **'Identity Proof'**
  String get identityProofLabel;

  /// No description provided for @identityProofRequired.
  ///
  /// In en, this message translates to:
  /// **'Identity proof document is required.'**
  String get identityProofRequired;

  /// No description provided for @individualTechnicianRegistrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Individual Technician Registration'**
  String get individualTechnicianRegistrationTitle;

  /// No description provided for @kycDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'KYC Details'**
  String get kycDetailsLabel;

  /// No description provided for @kycPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Your KYC is reviewed by the Sabsudhrega team after you submit.'**
  String get kycPendingNote;

  /// No description provided for @kycStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'KYC Status'**
  String get kycStatusLabel;

  /// No description provided for @kycStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get kycStatusPending;

  /// No description provided for @kycStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get kycStatusRejected;

  /// No description provided for @kycStatusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get kycStatusVerified;

  /// No description provided for @kycVerificationPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Your KYC documents are being verified.'**
  String get kycVerificationPendingNote;

  /// No description provided for @kycVerificationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your identity details and upload the required documents'**
  String get kycVerificationSubtitle;

  /// No description provided for @kycVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'KYC Verification'**
  String get kycVerificationTitle;

  /// No description provided for @legalNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Legal Name (as on ID)'**
  String get legalNameLabel;

  /// No description provided for @noServicesFound.
  ///
  /// In en, this message translates to:
  /// **'No services match your search.'**
  String get noServicesFound;

  /// No description provided for @notAddedLabel.
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get notAddedLabel;

  /// No description provided for @notApplicableLabel.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notApplicableLabel;

  /// No description provided for @panHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. ABCDE1234F'**
  String get panHint;

  /// No description provided for @panInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid PAN (e.g. ABCDE1234F).'**
  String get panInvalidError;

  /// No description provided for @panLabel.
  ///
  /// In en, this message translates to:
  /// **'PAN Number'**
  String get panLabel;

  /// No description provided for @personalDetailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your basic details, as customers will see them'**
  String get personalDetailsSubtitle;

  /// No description provided for @photoNotAdded.
  ///
  /// In en, this message translates to:
  /// **'No photo added'**
  String get photoNotAdded;

  /// No description provided for @profilePhotoHelp.
  ///
  /// In en, this message translates to:
  /// **'Use a clear photo of your face. Customers see this on your profile.'**
  String get profilePhotoHelp;

  /// No description provided for @profilePhotoRequired.
  ///
  /// In en, this message translates to:
  /// **'Profile photo is required.'**
  String get profilePhotoRequired;

  /// No description provided for @profilePhotoStepSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a clear photo so customers recognize you'**
  String get profilePhotoStepSubtitle;

  /// No description provided for @profilePhotoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A clear photo helps customers trust you'**
  String get profilePhotoSubtitle;

  /// No description provided for @profilePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile Photo'**
  String get profilePhotoTitle;

  /// No description provided for @registrationReviewIntro.
  ///
  /// In en, this message translates to:
  /// **'Check your details before submitting. Tap Edit to change anything.'**
  String get registrationReviewIntro;

  /// No description provided for @registrationSubmittedNote.
  ///
  /// In en, this message translates to:
  /// **'Your registration has been submitted.'**
  String get registrationSubmittedNote;

  /// No description provided for @registrationSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration Submitted!'**
  String get registrationSuccessTitle;

  /// No description provided for @removeButton.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeButton;

  /// No description provided for @removePhotoButton.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhotoButton;

  /// No description provided for @reviewIncompleteHint.
  ///
  /// In en, this message translates to:
  /// **'Some sections are incomplete. Tap Edit to finish them.'**
  String get reviewIncompleteHint;

  /// No description provided for @reviewRegistrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Registration'**
  String get reviewRegistrationTitle;

  /// No description provided for @searchServicesHint.
  ///
  /// In en, this message translates to:
  /// **'Search services'**
  String get searchServicesHint;

  /// No description provided for @selectServicesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick the services you want to offer'**
  String get selectServicesSubtitle;

  /// No description provided for @selectServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Services'**
  String get selectServicesTitle;

  ///
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCountLabel(int count);

  /// No description provided for @selectedServicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected Services'**
  String get selectedServicesLabel;

  /// No description provided for @servicesRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Select at least one service and one sub-service.'**
  String get servicesRequiredError;

  ///
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepProgress(int current, int total);

  /// No description provided for @subcategoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Sub-services'**
  String get subcategoriesLabel;

  ///
  ///
  /// In en, this message translates to:
  /// **'{count} sub-services'**
  String subcategoryCountLabel(int count);

  /// No description provided for @submitRegistration.
  ///
  /// In en, this message translates to:
  /// **'Submit Registration'**
  String get submitRegistration;

  /// No description provided for @takePhotoButton.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhotoButton;

  /// No description provided for @workAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Work Address'**
  String get workAddressLabel;

  /// No description provided for @workLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where you work and the areas you serve'**
  String get workLocationSubtitle;

  /// No description provided for @workLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Work Location'**
  String get workLocationTitle;

  /// No description provided for @addBranchButton.
  ///
  /// In en, this message translates to:
  /// **'Add branch'**
  String get addBranchButton;

  /// No description provided for @addLogoButton.
  ///
  /// In en, this message translates to:
  /// **'Add company logo'**
  String get addLogoButton;

  /// No description provided for @addTeamButton.
  ///
  /// In en, this message translates to:
  /// **'Add team'**
  String get addTeamButton;

  /// No description provided for @alternateContactHint.
  ///
  /// In en, this message translates to:
  /// **'Alternate phone or email'**
  String get alternateContactHint;

  /// No description provided for @alternateContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Alternate Contact'**
  String get alternateContactLabel;

  /// No description provided for @atLeastOneBranchError.
  ///
  /// In en, this message translates to:
  /// **'Add at least one branch.'**
  String get atLeastOneBranchError;

  /// No description provided for @authorizedPersonFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Full name of the authorized person'**
  String get authorizedPersonFullNameHint;

  /// No description provided for @authorizedPersonFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authorizedPersonFullNameLabel;

  /// No description provided for @authorizedPersonIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Authorized Person ID Proof'**
  String get authorizedPersonIdLabel;

  /// No description provided for @authorizedPersonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who is registering this company'**
  String get authorizedPersonSubtitle;

  /// No description provided for @authorizedPersonTitle.
  ///
  /// In en, this message translates to:
  /// **'Authorized Person Details'**
  String get authorizedPersonTitle;

  /// No description provided for @branchContactPersonHint.
  ///
  /// In en, this message translates to:
  /// **'Contact person at this branch'**
  String get branchContactPersonHint;

  /// No description provided for @branchContactPersonLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact Person'**
  String get branchContactPersonLabel;

  /// No description provided for @branchEmailHint.
  ///
  /// In en, this message translates to:
  /// **'branch@example.com'**
  String get branchEmailHint;

  /// No description provided for @branchEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Branch Email'**
  String get branchEmailLabel;

  /// No description provided for @branchNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Head Office, Pune Branch'**
  String get branchNameHint;

  /// No description provided for @branchNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Branch Name'**
  String get branchNameLabel;

  /// No description provided for @branchPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Branch phone number'**
  String get branchPhoneHint;

  /// No description provided for @branchPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Branch Phone'**
  String get branchPhoneLabel;

  /// No description provided for @branchesAndLocationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your offices and the areas you serve'**
  String get branchesAndLocationsSubtitle;

  /// No description provided for @branchesAndLocationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Branches & Work Locations'**
  String get branchesAndLocationsTitle;

  /// No description provided for @branchesEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No branches added yet.'**
  String get branchesEmptyHint;

  /// No description provided for @buildingHint.
  ///
  /// In en, this message translates to:
  /// **'Building / apartment / society'**
  String get buildingHint;

  /// No description provided for @businessAddressProofLabel.
  ///
  /// In en, this message translates to:
  /// **'Business Address Proof'**
  String get businessAddressProofLabel;

  /// No description provided for @businessDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What your company does'**
  String get businessDescriptionHint;

  /// No description provided for @businessDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Business Description'**
  String get businessDescriptionLabel;

  /// No description provided for @businessDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name shown to customers'**
  String get businessDisplayNameHint;

  /// No description provided for @businessDisplayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business Display Name'**
  String get businessDisplayNameLabel;

  /// No description provided for @businessTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Business Type'**
  String get businessTypeLabel;

  /// No description provided for @businessTypeLlp.
  ///
  /// In en, this message translates to:
  /// **'LLP'**
  String get businessTypeLlp;

  /// No description provided for @businessTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get businessTypeOther;

  /// No description provided for @businessTypePartnership.
  ///
  /// In en, this message translates to:
  /// **'Partnership'**
  String get businessTypePartnership;

  /// No description provided for @businessTypePrivateLimited.
  ///
  /// In en, this message translates to:
  /// **'Private Limited'**
  String get businessTypePrivateLimited;

  /// No description provided for @businessTypeProprietorship.
  ///
  /// In en, this message translates to:
  /// **'Proprietorship'**
  String get businessTypeProprietorship;

  /// No description provided for @businessTypePublicLimited.
  ///
  /// In en, this message translates to:
  /// **'Public Limited'**
  String get businessTypePublicLimited;

  /// No description provided for @companyBasicDetailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your company\'s basic information'**
  String get companyBasicDetailsSubtitle;

  /// No description provided for @companyBasicDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Company Basic Details'**
  String get companyBasicDetailsTitle;

  /// No description provided for @companyKycSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Company verification documents'**
  String get companyKycSubtitle;

  /// No description provided for @companyKycTitle.
  ///
  /// In en, this message translates to:
  /// **'Company KYC & Documents'**
  String get companyKycTitle;

  /// No description provided for @companyLogoLabel.
  ///
  /// In en, this message translates to:
  /// **'Company Logo'**
  String get companyLogoLabel;

  /// No description provided for @companyPanHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. ABCDE1234F'**
  String get companyPanHint;

  /// No description provided for @companyPanInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid company PAN.'**
  String get companyPanInvalid;

  /// No description provided for @companyPanLabel.
  ///
  /// In en, this message translates to:
  /// **'Company PAN'**
  String get companyPanLabel;

  /// No description provided for @companyRegistrationCertLabel.
  ///
  /// In en, this message translates to:
  /// **'Business Registration Certificate'**
  String get companyRegistrationCertLabel;

  /// No description provided for @designationAuthorizedRepresentative.
  ///
  /// In en, this message translates to:
  /// **'Authorized Representative'**
  String get designationAuthorizedRepresentative;

  /// No description provided for @designationDirector.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get designationDirector;

  /// No description provided for @designationLabel.
  ///
  /// In en, this message translates to:
  /// **'Designation'**
  String get designationLabel;

  /// No description provided for @designationOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get designationOther;

  /// No description provided for @designationOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get designationOwner;

  /// No description provided for @designationPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get designationPartner;

  /// No description provided for @editBranchButton.
  ///
  /// In en, this message translates to:
  /// **'Edit branch'**
  String get editBranchButton;

  /// No description provided for @editTeamButton.
  ///
  /// In en, this message translates to:
  /// **'Edit team'**
  String get editTeamButton;

  /// No description provided for @gstCertificateLabel.
  ///
  /// In en, this message translates to:
  /// **'GST Certificate'**
  String get gstCertificateLabel;

  /// No description provided for @gstinHint.
  ///
  /// In en, this message translates to:
  /// **'15-character GSTIN'**
  String get gstinHint;

  /// No description provided for @gstinInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 15-character GSTIN.'**
  String get gstinInvalid;

  /// No description provided for @gstinLabel.
  ///
  /// In en, this message translates to:
  /// **'GSTIN'**
  String get gstinLabel;

  /// No description provided for @houseNumberHint.
  ///
  /// In en, this message translates to:
  /// **'House / flat / door number'**
  String get houseNumberHint;

  /// No description provided for @landmarkHint.
  ///
  /// In en, this message translates to:
  /// **'Nearby landmark'**
  String get landmarkHint;

  /// No description provided for @otherDocumentLabel.
  ///
  /// In en, this message translates to:
  /// **'Other Document'**
  String get otherDocumentLabel;

  /// No description provided for @primaryBranchLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary Branch'**
  String get primaryBranchLabel;

  /// No description provided for @primaryBranchRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Mark one branch as primary.'**
  String get primaryBranchRequiredError;

  /// No description provided for @registeredCompanyNameHint.
  ///
  /// In en, this message translates to:
  /// **'Registered company name'**
  String get registeredCompanyNameHint;

  /// No description provided for @registeredCompanyNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Registered Company / Business Name'**
  String get registeredCompanyNameLabel;

  /// No description provided for @registeredCompanyNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Company name is required.'**
  String get registeredCompanyNameRequired;

  /// No description provided for @requiredDocumentsMissingError.
  ///
  /// In en, this message translates to:
  /// **'Upload all required documents.'**
  String get requiredDocumentsMissingError;

  /// No description provided for @serviceProviderCompanyRegistrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Provider Company Registration'**
  String get serviceProviderCompanyRegistrationTitle;

  /// No description provided for @streetHint.
  ///
  /// In en, this message translates to:
  /// **'Street / road / locality'**
  String get streetHint;

  /// No description provided for @teamBranchLabel.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get teamBranchLabel;

  /// No description provided for @teamLeaderEmailHint.
  ///
  /// In en, this message translates to:
  /// **'leader@example.com'**
  String get teamLeaderEmailHint;

  /// No description provided for @teamLeaderEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Team Leader Email'**
  String get teamLeaderEmailLabel;

  /// No description provided for @teamLeaderNameHint.
  ///
  /// In en, this message translates to:
  /// **'Team leader name'**
  String get teamLeaderNameHint;

  /// No description provided for @teamLeaderNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Team Leader Name'**
  String get teamLeaderNameLabel;

  /// No description provided for @teamLeaderPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Team leader phone'**
  String get teamLeaderPhoneHint;

  /// No description provided for @teamLeaderPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Team Leader Phone'**
  String get teamLeaderPhoneLabel;

  /// No description provided for @teamNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. AC Installation Team'**
  String get teamNameHint;

  /// No description provided for @teamNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Team Name'**
  String get teamNameLabel;

  /// No description provided for @teamSpecializationsHint.
  ///
  /// In en, this message translates to:
  /// **'Select services this team handles'**
  String get teamSpecializationsHint;

  /// No description provided for @teamSpecializationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Specializations'**
  String get teamSpecializationsLabel;

  /// No description provided for @teamsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No teams added yet.'**
  String get teamsEmptyHint;

  /// No description provided for @teamsOptionalNote.
  ///
  /// In en, this message translates to:
  /// **'Team setup is optional. You can add teams later.'**
  String get teamsOptionalNote;

  /// No description provided for @teamsSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organize your workforce into teams'**
  String get teamsSetupSubtitle;

  /// No description provided for @teamsSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Teams & Workforce Setup'**
  String get teamsSetupTitle;

  /// No description provided for @websiteHint.
  ///
  /// In en, this message translates to:
  /// **'https://example.com'**
  String get websiteHint;

  /// No description provided for @websiteInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid website URL.'**
  String get websiteInvalid;

  /// No description provided for @websiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get websiteLabel;

  /// No description provided for @yearOfEstablishmentHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2015'**
  String get yearOfEstablishmentHint;

  /// No description provided for @yearOfEstablishmentInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid year.'**
  String get yearOfEstablishmentInvalid;

  /// No description provided for @yearOfEstablishmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Year of Establishment'**
  String get yearOfEstablishmentLabel;

  /// No description provided for @addEquipmentButton.
  ///
  /// In en, this message translates to:
  /// **'Add equipment'**
  String get addEquipmentButton;

  /// No description provided for @addRequirementButton.
  ///
  /// In en, this message translates to:
  /// **'Add requirement'**
  String get addRequirementButton;

  /// No description provided for @addServiceLocationButton.
  ///
  /// In en, this message translates to:
  /// **'Add service location'**
  String get addServiceLocationButton;

  /// No description provided for @companyTypeGovernment.
  ///
  /// In en, this message translates to:
  /// **'Government'**
  String get companyTypeGovernment;

  /// No description provided for @companyTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Company Type'**
  String get companyTypeLabel;

  /// No description provided for @companyTypeSocietyTrust.
  ///
  /// In en, this message translates to:
  /// **'Society / Trust'**
  String get companyTypeSocietyTrust;

  /// No description provided for @corporateCompanyDetailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your organization\'s basic information'**
  String get corporateCompanyDetailsSubtitle;

  /// No description provided for @corporateCompanyDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Corporate Company Details'**
  String get corporateCompanyDetailsTitle;

  /// No description provided for @corporateCustomerRegistrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Corporate Customer Registration'**
  String get corporateCustomerRegistrationTitle;

  /// No description provided for @corporateKycSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Company verification documents'**
  String get corporateKycSubtitle;

  /// No description provided for @corporateKycTitle.
  ///
  /// In en, this message translates to:
  /// **'Corporate KYC & Documents'**
  String get corporateKycTitle;

  /// No description provided for @designationAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get designationAdmin;

  /// No description provided for @designationFacilityManager.
  ///
  /// In en, this message translates to:
  /// **'Facility Manager'**
  String get designationFacilityManager;

  /// No description provided for @designationPurchaseManager.
  ///
  /// In en, this message translates to:
  /// **'Purchase Manager'**
  String get designationPurchaseManager;

  /// No description provided for @editEquipmentButton.
  ///
  /// In en, this message translates to:
  /// **'Edit equipment'**
  String get editEquipmentButton;

  /// No description provided for @editRequirementButton.
  ///
  /// In en, this message translates to:
  /// **'Edit requirement'**
  String get editRequirementButton;

  /// No description provided for @equipmentAssetsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Equipment that needs maintenance'**
  String get equipmentAssetsSubtitle;

  /// No description provided for @equipmentAssetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Equipment & Assets'**
  String get equipmentAssetsTitle;

  /// No description provided for @equipmentBranchLabel.
  ///
  /// In en, this message translates to:
  /// **'Installed At Branch'**
  String get equipmentBranchLabel;

  /// No description provided for @equipmentBrandHint.
  ///
  /// In en, this message translates to:
  /// **'Brand name'**
  String get equipmentBrandHint;

  /// No description provided for @equipmentBrandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get equipmentBrandLabel;

  /// No description provided for @equipmentCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Air Conditioner'**
  String get equipmentCategoryHint;

  /// No description provided for @equipmentCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Equipment Category'**
  String get equipmentCategoryLabel;

  /// No description provided for @equipmentEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No equipment added yet.'**
  String get equipmentEmptyHint;

  /// No description provided for @equipmentModelHint.
  ///
  /// In en, this message translates to:
  /// **'Model number'**
  String get equipmentModelHint;

  /// No description provided for @equipmentModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get equipmentModelLabel;

  /// No description provided for @equipmentNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Split AC 1.5 Ton'**
  String get equipmentNameHint;

  /// No description provided for @equipmentNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Equipment Name / Type'**
  String get equipmentNameLabel;

  /// No description provided for @equipmentNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Additional notes'**
  String get equipmentNotesHint;

  /// No description provided for @equipmentNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get equipmentNotesLabel;

  /// No description provided for @equipmentOptionalNote.
  ///
  /// In en, this message translates to:
  /// **'Equipment inventory is optional. You can add it later.'**
  String get equipmentOptionalNote;

  /// No description provided for @equipmentQuantityHint.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get equipmentQuantityHint;

  /// No description provided for @equipmentQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get equipmentQuantityLabel;

  /// No description provided for @frequencyAsNeeded.
  ///
  /// In en, this message translates to:
  /// **'As Needed'**
  String get frequencyAsNeeded;

  /// No description provided for @frequencyHalfYearly.
  ///
  /// In en, this message translates to:
  /// **'Half-yearly'**
  String get frequencyHalfYearly;

  /// No description provided for @frequencyMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get frequencyMonthly;

  /// No description provided for @frequencyQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get frequencyQuarterly;

  /// No description provided for @frequencyYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get frequencyYearly;

  /// No description provided for @industryHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Healthcare, Manufacturing'**
  String get industryHint;

  /// No description provided for @industryLabel.
  ///
  /// In en, this message translates to:
  /// **'Industry / Business Sector'**
  String get industryLabel;

  /// No description provided for @installationYearHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2022'**
  String get installationYearHint;

  /// No description provided for @installationYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Installation Year'**
  String get installationYearLabel;

  /// No description provided for @maintenanceRequirementsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No maintenance requirements added yet.'**
  String get maintenanceRequirementsEmptyHint;

  /// No description provided for @maintenanceRequirementsNote.
  ///
  /// In en, this message translates to:
  /// **'Initial requirement profile only, not a confirmed contract.'**
  String get maintenanceRequirementsNote;

  /// No description provided for @maintenanceRequirementsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Services your company needs'**
  String get maintenanceRequirementsSubtitle;

  /// No description provided for @maintenanceRequirementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance Requirements'**
  String get maintenanceRequirementsTitle;

  /// No description provided for @quantityInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity (1 or more).'**
  String get quantityInvalidError;

  /// No description provided for @requirementDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your maintenance needs'**
  String get requirementDescriptionHint;

  /// No description provided for @requirementDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Requirement Description'**
  String get requirementDescriptionLabel;

  /// No description provided for @requirementTypeAmc.
  ///
  /// In en, this message translates to:
  /// **'AMC'**
  String get requirementTypeAmc;

  /// No description provided for @requirementTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Requirement Type'**
  String get requirementTypeLabel;

  /// No description provided for @requirementTypeOnDemand.
  ///
  /// In en, this message translates to:
  /// **'On-demand Service'**
  String get requirementTypeOnDemand;

  /// No description provided for @requirementTypeRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular Maintenance'**
  String get requirementTypeRegular;

  /// No description provided for @serviceFrequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred Frequency'**
  String get serviceFrequencyLabel;

  /// No description provided for @serviceLocationsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No service locations added yet.'**
  String get serviceLocationsEmptyHint;

  /// No description provided for @serviceLocationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where services are needed'**
  String get serviceLocationsSubtitle;

  /// No description provided for @serviceLocationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Locations'**
  String get serviceLocationsTitle;

  /// No description provided for @emailRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get emailRequiredError;

  /// No description provided for @emailInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalidError;

  /// No description provided for @mobileRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Mobile number is required.'**
  String get mobileRequiredError;

  /// No description provided for @mobileInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid mobile number.'**
  String get mobileInvalidError;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navRequestsShort.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get navRequestsShort;

  /// No description provided for @navWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get navWork;

  /// No description provided for @navJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get navJobs;

  /// No description provided for @navContracts.
  ///
  /// In en, this message translates to:
  /// **'Contracts'**
  String get navContracts;

  /// No description provided for @navTickets.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get navTickets;

  /// No description provided for @profileVisibility.
  ///
  /// In en, this message translates to:
  /// **'Profile visibility'**
  String get profileVisibility;

  /// No description provided for @listedProducts.
  ///
  /// In en, this message translates to:
  /// **'Listed products'**
  String get listedProducts;

  /// No description provided for @noListedProducts.
  ///
  /// In en, this message translates to:
  /// **'No products listed yet.'**
  String get noListedProducts;

  /// No description provided for @equipmentUpdates.
  ///
  /// In en, this message translates to:
  /// **'Equipment & company updates'**
  String get equipmentUpdates;

  /// No description provided for @noEquipmentUpdates.
  ///
  /// In en, this message translates to:
  /// **'No new updates.'**
  String get noEquipmentUpdates;

  /// No description provided for @maintenanceSchedule.
  ///
  /// In en, this message translates to:
  /// **'Upcoming maintenance'**
  String get maintenanceSchedule;

  /// No description provided for @noScheduledMaintenance.
  ///
  /// In en, this message translates to:
  /// **'No upcoming visits scheduled.'**
  String get noScheduledMaintenance;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navMyRequests.
  ///
  /// In en, this message translates to:
  /// **'My Requests'**
  String get navMyRequests;

  /// No description provided for @navChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @customerGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String customerGreeting(String name);

  /// No description provided for @customerFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerFallbackName;

  /// No description provided for @technicianFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get technicianFallbackName;

  /// No description provided for @companyFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get companyFallbackName;

  /// No description provided for @corporateFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Corporate'**
  String get corporateFallbackName;

  /// No description provided for @locationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Set your service location'**
  String get locationNotSet;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search services, technicians...'**
  String get searchHint;

  /// No description provided for @serviceCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Categories'**
  String get serviceCategoriesTitle;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @needTechnicianTitle.
  ///
  /// In en, this message translates to:
  /// **'Need a technician?'**
  String get needTechnicianTitle;

  /// No description provided for @needTechnicianDescription.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you need and find the right professional for your work.'**
  String get needTechnicianDescription;

  /// No description provided for @findTechnicianButton.
  ///
  /// In en, this message translates to:
  /// **'Find a Technician'**
  String get findTechnicianButton;

  /// No description provided for @postRequirementButton.
  ///
  /// In en, this message translates to:
  /// **'Post a Requirement'**
  String get postRequirementButton;

  /// No description provided for @yourServiceRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Service Requests'**
  String get yourServiceRequestsTitle;

  /// No description provided for @activeRequests.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeRequests;

  /// No description provided for @pendingResponses.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingResponses;

  /// No description provided for @acceptedRequests.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get acceptedRequests;

  /// No description provided for @completedRequests.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedRequests;

  /// No description provided for @professionalsNearYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Professionals Near You'**
  String get professionalsNearYouTitle;

  /// No description provided for @emptyNoProfessionalsTitle.
  ///
  /// In en, this message translates to:
  /// **'No professionals nearby yet'**
  String get emptyNoProfessionalsTitle;

  /// No description provided for @emptyNoProfessionalsHint.
  ///
  /// In en, this message translates to:
  /// **'Professionals in your area will appear here.'**
  String get emptyNoProfessionalsHint;

  /// No description provided for @quickActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActionsTitle;

  /// No description provided for @myRequirementsQuick.
  ///
  /// In en, this message translates to:
  /// **'My Requirements'**
  String get myRequirementsQuick;

  /// No description provided for @findServicesQuick.
  ///
  /// In en, this message translates to:
  /// **'Find Services'**
  String get findServicesQuick;

  /// No description provided for @savedProfessionalsQuick.
  ///
  /// In en, this message translates to:
  /// **'Saved Professionals'**
  String get savedProfessionalsQuick;

  /// No description provided for @chatMessagesQuick.
  ///
  /// In en, this message translates to:
  /// **'Chat & Messages'**
  String get chatMessagesQuick;

  /// No description provided for @emptyNoRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'No service requests yet'**
  String get emptyNoRequestsTitle;

  /// No description provided for @emptyNoRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Your service requests will appear here once you create one.'**
  String get emptyNoRequestsHint;

  /// No description provided for @emptyNoChatsTitle.
  ///
  /// In en, this message translates to:
  /// **'No chats yet'**
  String get emptyNoChatsTitle;

  /// No description provided for @emptyNoChatsHint.
  ///
  /// In en, this message translates to:
  /// **'Conversations with professionals will appear here.'**
  String get emptyNoChatsHint;

  /// No description provided for @emptyNoSavedProfessionalsTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved professionals'**
  String get emptyNoSavedProfessionalsTitle;

  /// No description provided for @emptyNoSavedProfessionalsHint.
  ///
  /// In en, this message translates to:
  /// **'Professionals you save will appear here.'**
  String get emptyNoSavedProfessionalsHint;

  /// No description provided for @emptyNoNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get emptyNoNotificationsTitle;

  /// No description provided for @emptyNoNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'You will see updates and alerts here.'**
  String get emptyNoNotificationsHint;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// No description provided for @myRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Requests'**
  String get myRequestsTitle;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @savedProfessionalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Professionals'**
  String get savedProfessionalsTitle;

  /// No description provided for @postRequirementTitle.
  ///
  /// In en, this message translates to:
  /// **'Post a Requirement'**
  String get postRequirementTitle;

  /// No description provided for @serviceCategoryDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Category'**
  String get serviceCategoryDetailsTitle;

  /// No description provided for @serviceCategoryDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Services in this category will appear here.'**
  String get serviceCategoryDetailsHint;

  /// No description provided for @technicianSearchResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a Technician'**
  String get technicianSearchResultsTitle;

  /// No description provided for @technicianSearchResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Technician results will appear here.'**
  String get technicianSearchResultsHint;

  /// No description provided for @technicianProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Professional Profile'**
  String get technicianProfileTitle;

  /// No description provided for @technicianProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Professional details will appear here.'**
  String get technicianProfileHint;

  /// No description provided for @requirementDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Requirement Details'**
  String get requirementDetailsTitle;

  /// No description provided for @requirementDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Requirement details will appear here.'**
  String get requirementDetailsHint;

  /// No description provided for @postRequirementHint.
  ///
  /// In en, this message translates to:
  /// **'Requirement posting will be available soon.'**
  String get postRequirementHint;

  /// No description provided for @noServicesAvailableHint.
  ///
  /// In en, this message translates to:
  /// **'No services available right now.'**
  String get noServicesAvailableHint;

  /// No description provided for @servicesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} services'**
  String servicesCount(int count);

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutButton;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'What service do you need today?'**
  String get homeSearchHint;

  /// No description provided for @promoTrustedTitle.
  ///
  /// In en, this message translates to:
  /// **'Find trusted professionals'**
  String get promoTrustedTitle;

  /// No description provided for @promoTrustedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verified experts for every home need'**
  String get promoTrustedSubtitle;

  /// No description provided for @promoAmcTitle.
  ///
  /// In en, this message translates to:
  /// **'Annual Maintenance Plans'**
  String get promoAmcTitle;

  /// No description provided for @promoAmcSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save more with yearly service plans'**
  String get promoAmcSubtitle;

  /// No description provided for @promoEmergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency Services'**
  String get promoEmergencyTitle;

  /// No description provided for @promoEmergencySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quick help when you need it most'**
  String get promoEmergencySubtitle;

  /// No description provided for @promoTopRatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Top-rated near you'**
  String get promoTopRatedTitle;

  /// No description provided for @promoTopRatedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Highly rated professionals in your area'**
  String get promoTopRatedSubtitle;

  /// No description provided for @recommendedForYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended Professionals'**
  String get recommendedForYouTitle;

  /// No description provided for @recommendedForYouSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Professionals matched to your services and location'**
  String get recommendedForYouSubtitle;

  /// No description provided for @workShowcaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Top Professionals – Work Showcase'**
  String get workShowcaseTitle;

  /// No description provided for @workShowcaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See real completed work before you decide'**
  String get workShowcaseSubtitle;

  /// No description provided for @individualTechnicianLabel.
  ///
  /// In en, this message translates to:
  /// **'Individual Technician'**
  String get individualTechnicianLabel;

  /// No description provided for @serviceProviderCompanyLabel.
  ///
  /// In en, this message translates to:
  /// **'Service Provider Company'**
  String get serviceProviderCompanyLabel;

  /// No description provided for @verifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedLabel;

  /// No description provided for @ratingLabel.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get ratingLabel;

  /// No description provided for @reviewsLabel.
  ///
  /// In en, this message translates to:
  /// **'reviews'**
  String get reviewsLabel;

  /// No description provided for @experienceLabel.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experienceLabel;

  /// No description provided for @servicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get servicesLabel;

  /// No description provided for @distanceLabel.
  ///
  /// In en, this message translates to:
  /// **'away'**
  String get distanceLabel;

  /// No description provided for @completedJobsLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed Jobs'**
  String get completedJobsLabel;

  /// No description provided for @viewProfileButton.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewProfileButton;

  /// No description provided for @requestServiceButton.
  ///
  /// In en, this message translates to:
  /// **'Request Service'**
  String get requestServiceButton;

  /// No description provided for @viewWorkButton.
  ///
  /// In en, this message translates to:
  /// **'View Work'**
  String get viewWorkButton;

  /// No description provided for @likesLabel.
  ///
  /// In en, this message translates to:
  /// **'likes'**
  String get likesLabel;

  /// No description provided for @beforeLabel.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get beforeLabel;

  /// No description provided for @afterLabel.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get afterLabel;

  /// No description provided for @sampleDemoLabel.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get sampleDemoLabel;

  /// No description provided for @loginRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Login required'**
  String get loginRequiredTitle;

  /// No description provided for @loginRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Please log in to continue with this action.'**
  String get loginRequiredMessage;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @guestBrowseHint.
  ///
  /// In en, this message translates to:
  /// **'Browsing as guest'**
  String get guestBrowseHint;

  /// No description provided for @exploreServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore Services'**
  String get exploreServicesTitle;

  /// No description provided for @exploreServicesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find services, technicians and companies'**
  String get exploreServicesSubtitle;

  /// No description provided for @exploreSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search services, technicians or companies'**
  String get exploreSearchHint;

  /// No description provided for @popularCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Popular Categories'**
  String get popularCategoriesTitle;

  /// No description provided for @popularServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Popular Services'**
  String get popularServicesTitle;

  /// No description provided for @professionalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Professionals'**
  String get professionalsTitle;

  /// No description provided for @filtersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterIndividual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get filterIndividual;

  /// No description provided for @filterCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get filterCompany;

  /// No description provided for @filterVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get filterVerified;

  /// No description provided for @filterRating.
  ///
  /// In en, this message translates to:
  /// **'Rating 4+'**
  String get filterRating;

  /// No description provided for @filterExperience.
  ///
  /// In en, this message translates to:
  /// **'3+ yrs'**
  String get filterExperience;

  /// No description provided for @emptyProfessionalsTitle.
  ///
  /// In en, this message translates to:
  /// **'No professionals found'**
  String get emptyProfessionalsTitle;

  /// No description provided for @emptyProfessionalsHint.
  ///
  /// In en, this message translates to:
  /// **'Try changing filters or search.'**
  String get emptyProfessionalsHint;

  /// No description provided for @emptyServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'No services found'**
  String get emptyServicesTitle;

  /// No description provided for @emptyServicesHint.
  ///
  /// In en, this message translates to:
  /// **'Try a different search.'**
  String get emptyServicesHint;

  /// No description provided for @serviceOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Options'**
  String get serviceOptionsTitle;

  /// No description provided for @whatsIncludedTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s Included'**
  String get whatsIncludedTitle;

  /// No description provided for @availableProfessionalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Available Professionals'**
  String get availableProfessionalsTitle;

  /// No description provided for @relatedServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Related Services'**
  String get relatedServicesTitle;

  /// No description provided for @viewProfessionalsButton.
  ///
  /// In en, this message translates to:
  /// **'View Professionals'**
  String get viewProfessionalsButton;

  /// No description provided for @serviceIntroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Professional service by trusted experts'**
  String get serviceIntroSubtitle;

  /// No description provided for @serviceDescriptionFallback.
  ///
  /// In en, this message translates to:
  /// **'Choose a service option and connect with a suitable professional.'**
  String get serviceDescriptionFallback;

  /// No description provided for @noCategoryFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Service not found'**
  String get noCategoryFoundTitle;

  /// No description provided for @noCategoryFoundHint.
  ///
  /// In en, this message translates to:
  /// **'This service is not available right now.'**
  String get noCategoryFoundHint;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @servicesOfferedTitle.
  ///
  /// In en, this message translates to:
  /// **'Services Offered'**
  String get servicesOfferedTitle;

  /// No description provided for @serviceAreasTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Areas'**
  String get serviceAreasTitle;

  /// No description provided for @skillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Skills & Qualifications'**
  String get skillsTitle;

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTitle;

  /// No description provided for @ratingSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Rating Summary'**
  String get ratingSummaryTitle;

  /// No description provided for @contactButton.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactButton;

  /// No description provided for @availableStatus.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get availableStatus;

  /// No description provided for @sampleReviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get sampleReviewLabel;

  /// No description provided for @noReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviewsTitle;

  /// No description provided for @noReviewsHint.
  ///
  /// In en, this message translates to:
  /// **'Reviews will appear here once available.'**
  String get noReviewsHint;

  /// No description provided for @workDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Work Detail'**
  String get workDetailTitle;

  /// No description provided for @experienceYearsLabel.
  ///
  /// In en, this message translates to:
  /// **'Years experience'**
  String get experienceYearsLabel;

  /// No description provided for @requestServiceFlowTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Service'**
  String get requestServiceFlowTitle;

  /// No description provided for @stepSelectService.
  ///
  /// In en, this message translates to:
  /// **'Select Service'**
  String get stepSelectService;

  /// No description provided for @stepRequirements.
  ///
  /// In en, this message translates to:
  /// **'Requirements'**
  String get stepRequirements;

  /// No description provided for @stepLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get stepLocation;

  /// No description provided for @stepSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get stepSchedule;

  /// No description provided for @stepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get stepReview;

  /// No description provided for @stepConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get stepConfirm;

  /// No description provided for @problemDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem'**
  String get problemDescriptionLabel;

  /// No description provided for @problemDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us what needs to be fixed'**
  String get problemDescriptionHint;

  /// No description provided for @addPhotosButton.
  ///
  /// In en, this message translates to:
  /// **'Add Photos'**
  String get addPhotosButton;

  /// No description provided for @savedLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved location'**
  String get savedLocationLabel;

  /// No description provided for @addNewAddressButton.
  ///
  /// In en, this message translates to:
  /// **'Add new address'**
  String get addNewAddressButton;

  /// No description provided for @preferredDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred date'**
  String get preferredDateLabel;

  /// No description provided for @preferredTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred time'**
  String get preferredTimeLabel;

  /// No description provided for @reviewRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Review service request'**
  String get reviewRequestTitle;

  /// No description provided for @confirmRequestButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm Request'**
  String get confirmRequestButton;

  /// No description provided for @requestCreatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Demo request created'**
  String get requestCreatedMessage;

  /// No description provided for @requestIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Request ID'**
  String get requestIdLabel;

  /// No description provided for @allRequestsTab.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allRequestsTab;

  /// No description provided for @pendingTab.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingTab;

  /// No description provided for @acceptedTab.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get acceptedTab;

  /// No description provided for @inProgressTab.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get inProgressTab;

  /// No description provided for @completedTab.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedTab;

  /// No description provided for @cancelledTab.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelledTab;

  /// No description provided for @requestDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Service request details'**
  String get requestDetailsTitle;

  /// No description provided for @assignedProfessionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Assigned Professional'**
  String get assignedProfessionalLabel;

  /// No description provided for @statusTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Status Timeline'**
  String get statusTimelineTitle;

  /// No description provided for @cancelRequestButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel Request'**
  String get cancelRequestButton;

  /// No description provided for @requestCancelledMessage.
  ///
  /// In en, this message translates to:
  /// **'Demo request cancelled'**
  String get requestCancelledMessage;

  /// No description provided for @searchConversationsHint.
  ///
  /// In en, this message translates to:
  /// **'Search conversations'**
  String get searchConversationsHint;

  /// No description provided for @noConversationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get noConversationsTitle;

  /// No description provided for @noConversationsHint.
  ///
  /// In en, this message translates to:
  /// **'Conversations will appear here.'**
  String get noConversationsHint;

  /// No description provided for @typeMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message'**
  String get typeMessageHint;

  /// No description provided for @sendButton.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendButton;

  /// No description provided for @removeSavedButton.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeSavedButton;

  /// No description provided for @noSavedProfessionalsHint2.
  ///
  /// In en, this message translates to:
  /// **'Save professionals to see them here.'**
  String get noSavedProfessionalsHint2;

  /// No description provided for @customerProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get customerProfileTitle;

  /// No description provided for @editProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileButton;

  /// No description provided for @savedAddressesTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Addresses'**
  String get savedAddressesTitle;

  /// No description provided for @notificationsTitle2.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle2;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @helpSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupportTitle;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsTitle;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyTitle;

  /// No description provided for @technicianDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Technician Dashboard'**
  String get technicianDashboardTitle;

  /// No description provided for @technicianRequirementsTitle.
  ///
  /// In en, this message translates to:
  /// **'New Requirements'**
  String get technicianRequirementsTitle;

  /// No description provided for @technicianJobsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Jobs'**
  String get technicianJobsTitle;

  /// No description provided for @technicianServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Services'**
  String get technicianServicesTitle;

  /// No description provided for @technicianLocationsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Locations'**
  String get technicianLocationsTitle;

  /// No description provided for @technicianPortfolioTitle.
  ///
  /// In en, this message translates to:
  /// **'My Portfolio'**
  String get technicianPortfolioTitle;

  /// No description provided for @technicianProfileTitle2.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get technicianProfileTitle2;

  /// No description provided for @newRequirementsLabel.
  ///
  /// In en, this message translates to:
  /// **'New Requirements'**
  String get newRequirementsLabel;

  /// No description provided for @appliedRequirementsLabel.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get appliedRequirementsLabel;

  /// No description provided for @incomingRequestsLabel.
  ///
  /// In en, this message translates to:
  /// **'Incoming Requests'**
  String get incomingRequestsLabel;

  /// No description provided for @activeJobsLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Jobs'**
  String get activeJobsLabel;

  /// No description provided for @viewDetailsButton.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetailsButton;

  /// No description provided for @interestedButton.
  ///
  /// In en, this message translates to:
  /// **'Interested'**
  String get interestedButton;

  /// No description provided for @applyButton.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyButton;

  /// No description provided for @acceptButton.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptButton;

  /// No description provided for @rejectButton.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectButton;

  /// No description provided for @scheduleButton.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleButton;

  /// No description provided for @markInProgressButton.
  ///
  /// In en, this message translates to:
  /// **'Mark In Progress'**
  String get markInProgressButton;

  /// No description provided for @markCompletedButton.
  ///
  /// In en, this message translates to:
  /// **'Mark Completed'**
  String get markCompletedButton;

  /// No description provided for @addServiceButton.
  ///
  /// In en, this message translates to:
  /// **'Add Service'**
  String get addServiceButton;

  /// No description provided for @addLocationButton.
  ///
  /// In en, this message translates to:
  /// **'Add Location'**
  String get addLocationButton;

  /// No description provided for @addWorkButton.
  ///
  /// In en, this message translates to:
  /// **'Add Work'**
  String get addWorkButton;

  /// No description provided for @editButton.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editButton;

  /// No description provided for @activateButton.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activateButton;

  /// No description provided for @deactivateButton.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivateButton;

  /// No description provided for @primaryLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get primaryLocationLabel;

  /// No description provided for @onlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineStatus;

  /// No description provided for @offlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineStatus;

  /// No description provided for @technicianChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Technician Chat'**
  String get technicianChatTitle;

  /// No description provided for @companyDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Company Dashboard'**
  String get companyDashboardTitle;

  /// No description provided for @companyRequirementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Requirements'**
  String get companyRequirementsTitle;

  /// No description provided for @companyJobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Company Jobs'**
  String get companyJobsTitle;

  /// No description provided for @companyServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Company Services'**
  String get companyServicesTitle;

  /// No description provided for @companyLocationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Company Locations'**
  String get companyLocationsTitle;

  /// No description provided for @companyPortfolioTitle.
  ///
  /// In en, this message translates to:
  /// **'Company Portfolio'**
  String get companyPortfolioTitle;

  /// No description provided for @companyProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Company Profile'**
  String get companyProfileTitle;

  /// No description provided for @corporateProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Corporate Profile'**
  String get corporateProfileTitle;

  /// No description provided for @companyTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Team Overview'**
  String get companyTeamTitle;

  /// No description provided for @activeJobsLabel2.
  ///
  /// In en, this message translates to:
  /// **'Active Jobs'**
  String get activeJobsLabel2;

  /// No description provided for @newRequirementsLabel2.
  ///
  /// In en, this message translates to:
  /// **'New Requirements'**
  String get newRequirementsLabel2;

  /// No description provided for @pendingRequestsLabel2.
  ///
  /// In en, this message translates to:
  /// **'Pending Requests'**
  String get pendingRequestsLabel2;

  /// No description provided for @completedJobsLabel2.
  ///
  /// In en, this message translates to:
  /// **'Completed Jobs'**
  String get completedJobsLabel2;

  /// No description provided for @teamSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Team Size'**
  String get teamSizeLabel;

  /// No description provided for @activeTechniciansLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Technicians'**
  String get activeTechniciansLabel;

  /// No description provided for @assignedWorkLabel.
  ///
  /// In en, this message translates to:
  /// **'Assigned Work'**
  String get assignedWorkLabel;

  /// No description provided for @recentActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivityTitle;

  /// No description provided for @manageServicesButton.
  ///
  /// In en, this message translates to:
  /// **'Manage Services'**
  String get manageServicesButton;

  /// No description provided for @manageLocationsButton.
  ///
  /// In en, this message translates to:
  /// **'Manage Locations'**
  String get manageLocationsButton;

  /// No description provided for @addWorkButton2.
  ///
  /// In en, this message translates to:
  /// **'Add Work'**
  String get addWorkButton2;

  /// No description provided for @viewRequirementsButton.
  ///
  /// In en, this message translates to:
  /// **'View Requirements'**
  String get viewRequirementsButton;

  /// No description provided for @manageTeamButton.
  ///
  /// In en, this message translates to:
  /// **'Manage Team'**
  String get manageTeamButton;

  /// No description provided for @businessRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Requests'**
  String get businessRequestsTitle;

  /// No description provided for @legalSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get legalSectionTitle;

  /// No description provided for @supportSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportSectionTitle;

  /// No description provided for @aboutSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSectionTitle;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// No description provided for @termsTitle2.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsTitle2;

  /// No description provided for @refundTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund & Cancellation Policy'**
  String get refundTitle;

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Policy'**
  String get paymentTitle;

  /// No description provided for @disclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get disclaimerTitle;

  /// No description provided for @serviceTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Terms & Policy'**
  String get serviceTermsTitle;

  /// No description provided for @userConductTitle.
  ///
  /// In en, this message translates to:
  /// **'User Conduct / Community Guidelines'**
  String get userConductTitle;

  /// No description provided for @technicianGuidelinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Technician & Service Provider Guidelines'**
  String get technicianGuidelinesTitle;

  /// No description provided for @safetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety Guidelines'**
  String get safetyTitle;

  /// No description provided for @accountDeletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Deletion & Data Deletion Policy'**
  String get accountDeletionTitle;

  /// No description provided for @aboutTitle2.
  ///
  /// In en, this message translates to:
  /// **'About Sabsudhrega'**
  String get aboutTitle2;

  /// No description provided for @contactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactTitle;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpTitle;

  /// No description provided for @grievanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Grievance & Complaint Support'**
  String get grievanceTitle;

  /// No description provided for @reportUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a User'**
  String get reportUserTitle;

  /// No description provided for @appInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'App Information'**
  String get appInfoTitle;

  /// No description provided for @licensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get licensesTitle;

  /// No description provided for @privacyPolicyBody.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get privacyPolicyBody;

  /// No description provided for @termsBody2.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get termsBody2;

  /// No description provided for @refundBody.
  ///
  /// In en, this message translates to:
  /// **'Refund & Cancellation Policy\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get refundBody;

  /// No description provided for @paymentBody.
  ///
  /// In en, this message translates to:
  /// **'Payment Policy\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get paymentBody;

  /// No description provided for @disclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get disclaimerBody;

  /// No description provided for @serviceTermsBody.
  ///
  /// In en, this message translates to:
  /// **'Service Terms & Policy\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get serviceTermsBody;

  /// No description provided for @userConductBody.
  ///
  /// In en, this message translates to:
  /// **'User Conduct / Community Guidelines\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get userConductBody;

  /// No description provided for @technicianGuidelinesBody.
  ///
  /// In en, this message translates to:
  /// **'Technician & Service Provider Guidelines\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get technicianGuidelinesBody;

  /// No description provided for @safetyBody.
  ///
  /// In en, this message translates to:
  /// **'Safety Guidelines\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get safetyBody;

  /// No description provided for @accountDeletionBody.
  ///
  /// In en, this message translates to:
  /// **'Account Deletion & Data Deletion Policy\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get accountDeletionBody;

  /// No description provided for @aboutBody2.
  ///
  /// In en, this message translates to:
  /// **'About Sabsudhrega\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get aboutBody2;

  /// No description provided for @contactBody.
  ///
  /// In en, this message translates to:
  /// **'Contact Us\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get contactBody;

  /// No description provided for @helpBody.
  ///
  /// In en, this message translates to:
  /// **'Help & Support\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get helpBody;

  /// No description provided for @grievanceBody.
  ///
  /// In en, this message translates to:
  /// **'Grievance & Complaint Support\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get grievanceBody;

  /// No description provided for @reportUserBody.
  ///
  /// In en, this message translates to:
  /// **'Report a User\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get reportUserBody;

  /// No description provided for @appInfoBody.
  ///
  /// In en, this message translates to:
  /// **'App Information\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get appInfoBody;

  /// No description provided for @licensesBody.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses\n\nThis page provides general information about Sabsudhrega and its services. Sabsudhrega is a platform that connects customers with individual technicians and service provider companies.\n\nInformation may be provided by users when they create accounts, browse services, submit requirements, communicate with professionals, upload profile or work portfolio images, and use available features.\n\nSabsudhrega does not claim that all backend features are currently live. Some features may be introduced or improved over time.\n\nFor questions or support, contact:\nPhone: 7987497838\nEmail: teetaskindia@gmail.com\n\nThis content is a static informational draft and is not legal advice.'**
  String get licensesBody;

  /// No description provided for @faqQ1.
  ///
  /// In en, this message translates to:
  /// **'How do I find a technician?'**
  String get faqQ1;

  /// No description provided for @faqA1.
  ///
  /// In en, this message translates to:
  /// **'Use Explore or Home categories, search services, and open professional profiles.'**
  String get faqA1;

  /// No description provided for @faqQ2.
  ///
  /// In en, this message translates to:
  /// **'How can I request a service?'**
  String get faqQ2;

  /// No description provided for @faqA2.
  ///
  /// In en, this message translates to:
  /// **'Open a professional profile or service details and use Request Service. Login is required.'**
  String get faqA2;

  /// No description provided for @faqQ3.
  ///
  /// In en, this message translates to:
  /// **'Can I browse without creating an account?'**
  String get faqQ3;

  /// No description provided for @faqA3.
  ///
  /// In en, this message translates to:
  /// **'Yes, guests can browse Home, Explore, services, profiles and work showcase.'**
  String get faqA3;

  /// No description provided for @faqQ4.
  ///
  /// In en, this message translates to:
  /// **'How do I contact a professional?'**
  String get faqQ4;

  /// No description provided for @faqA4.
  ///
  /// In en, this message translates to:
  /// **'Use the Contact/Chat option after logging in.'**
  String get faqA4;

  /// No description provided for @faqQ5.
  ///
  /// In en, this message translates to:
  /// **'How can I cancel a request?'**
  String get faqQ5;

  /// No description provided for @faqA5.
  ///
  /// In en, this message translates to:
  /// **'Open My Requests and use Cancel Request where permitted.'**
  String get faqA5;

  /// No description provided for @faqQ6.
  ///
  /// In en, this message translates to:
  /// **'How can I report an issue?'**
  String get faqQ6;

  /// No description provided for @faqA6.
  ///
  /// In en, this message translates to:
  /// **'Use Report a User or Grievance & Complaint Support.'**
  String get faqA6;

  /// No description provided for @faqQ7.
  ///
  /// In en, this message translates to:
  /// **'How do technicians register?'**
  String get faqQ7;

  /// No description provided for @faqA7.
  ///
  /// In en, this message translates to:
  /// **'Use service professional registration from the welcome screen.'**
  String get faqA7;

  /// No description provided for @faqQ8.
  ///
  /// In en, this message translates to:
  /// **'How can a company register?'**
  String get faqQ8;

  /// No description provided for @faqA8.
  ///
  /// In en, this message translates to:
  /// **'Use service professional registration and choose company account.'**
  String get faqA8;

  /// No description provided for @faqQ9.
  ///
  /// In en, this message translates to:
  /// **'How can I manage my profile?'**
  String get faqQ9;

  /// No description provided for @faqA9.
  ///
  /// In en, this message translates to:
  /// **'Open Profile and edit your details, addresses and settings.'**
  String get faqA9;

  /// No description provided for @faqQ10.
  ///
  /// In en, this message translates to:
  /// **'How do I delete my account?'**
  String get faqQ10;

  /// No description provided for @faqA10.
  ///
  /// In en, this message translates to:
  /// **'Use Account Deletion & Data Deletion Policy or contact support.'**
  String get faqA10;

  /// No description provided for @complaintTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Complaint type'**
  String get complaintTypeLabel;

  /// No description provided for @complaintSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get complaintSubjectLabel;

  /// No description provided for @complaintDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get complaintDescriptionLabel;

  /// No description provided for @complaintReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference/Request ID (optional)'**
  String get complaintReferenceLabel;

  /// No description provided for @submitComplaintButton.
  ///
  /// In en, this message translates to:
  /// **'Submit Complaint'**
  String get submitComplaintButton;

  /// No description provided for @complaintNotConnectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Complaint submission is not connected to a backend yet. Please contact support.'**
  String get complaintNotConnectedMessage;

  /// No description provided for @contactSupportButton.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contactSupportButton;

  /// No description provided for @legalSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Legal & Support'**
  String get legalSupportTitle;

  /// No description provided for @corporateDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Corporate Dashboard'**
  String get corporateDashboardTitle;

  /// No description provided for @amcOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'AMC Overview'**
  String get amcOverviewTitle;

  /// No description provided for @activeAmcLabel.
  ///
  /// In en, this message translates to:
  /// **'Active AMC'**
  String get activeAmcLabel;

  /// No description provided for @upcomingExpiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Expiry'**
  String get upcomingExpiryLabel;

  /// No description provided for @openTicketsLabel.
  ///
  /// In en, this message translates to:
  /// **'Open Tickets'**
  String get openTicketsLabel;

  /// No description provided for @completedServicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed Services'**
  String get completedServicesLabel;

  /// No description provided for @amcContractsTitle.
  ///
  /// In en, this message translates to:
  /// **'AMC Contracts'**
  String get amcContractsTitle;

  /// No description provided for @equipmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Equipment / Assets'**
  String get equipmentTitle;

  /// No description provided for @serviceRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Requests'**
  String get serviceRequestsTitle;

  /// No description provided for @maintenanceProvidersTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance Providers'**
  String get maintenanceProvidersTitle;

  /// No description provided for @branchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Branches & Locations'**
  String get branchesTitle;

  /// No description provided for @serviceHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Service History'**
  String get serviceHistoryTitle;

  /// No description provided for @billingTitle.
  ///
  /// In en, this message translates to:
  /// **'Billing & Invoices'**
  String get billingTitle;

  /// No description provided for @raiseRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Raise Maintenance Request'**
  String get raiseRequestTitle;

  /// No description provided for @contractDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contract Details'**
  String get contractDetailsTitle;

  /// No description provided for @ticketDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ticket Details'**
  String get ticketDetailsTitle;

  /// No description provided for @equipmentDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Equipment Details'**
  String get equipmentDetailsTitle;

  /// No description provided for @invoiceDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice Details'**
  String get invoiceDetailsTitle;

  /// No description provided for @invitationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get invitationsTitle;

  /// No description provided for @acceptInvitationButton.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptInvitationButton;

  /// No description provided for @rejectInvitationButton.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectInvitationButton;

  /// No description provided for @raiseServiceRequestButton.
  ///
  /// In en, this message translates to:
  /// **'Raise Service Request'**
  String get raiseServiceRequestButton;

  /// No description provided for @viewAmcButton.
  ///
  /// In en, this message translates to:
  /// **'View AMC'**
  String get viewAmcButton;

  /// No description provided for @myEquipmentButton.
  ///
  /// In en, this message translates to:
  /// **'My Equipment'**
  String get myEquipmentButton;

  /// No description provided for @serviceHistoryButton.
  ///
  /// In en, this message translates to:
  /// **'Service History'**
  String get serviceHistoryButton;

  /// No description provided for @contactProviderButton.
  ///
  /// In en, this message translates to:
  /// **'Contact Provider'**
  String get contactProviderButton;

  /// No description provided for @viewInvoicesButton.
  ///
  /// In en, this message translates to:
  /// **'View Invoices'**
  String get viewInvoicesButton;

  /// No description provided for @profileAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccountSection;

  /// No description provided for @profilePreferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profilePreferencesSection;

  /// No description provided for @profileSupportSection.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get profileSupportSection;

  /// No description provided for @profileSecuritySection.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get profileSecuritySection;

  /// No description provided for @profileBusinessSection.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get profileBusinessSection;

  /// No description provided for @profileProfessionalSection.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get profileProfessionalSection;

  /// No description provided for @profileOrganizationSection.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get profileOrganizationSection;

  /// No description provided for @profileVerificationPending.
  ///
  /// In en, this message translates to:
  /// **'Verification pending'**
  String get profileVerificationPending;

  /// No description provided for @profileVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified account'**
  String get profileVerified;

  /// No description provided for @editProfileButton2.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileButton2;

  /// No description provided for @addressesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Addresses'**
  String get addressesTitle;

  /// No description provided for @bookingHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking History'**
  String get bookingHistoryTitle;

  /// No description provided for @privacySecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Security'**
  String get privacySecurityTitle;

  /// No description provided for @aboutUsTitle.
  ///
  /// In en, this message translates to:
  /// **'About Sabsudhrega'**
  String get aboutUsTitle;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountTitle;

  /// No description provided for @skillsCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Skills & Service Categories'**
  String get skillsCategoriesTitle;

  /// No description provided for @workExperienceTitle.
  ///
  /// In en, this message translates to:
  /// **'Work Experience'**
  String get workExperienceTitle;

  /// No description provided for @documentsKycTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents & KYC'**
  String get documentsKycTitle;

  /// No description provided for @availabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Availability Settings'**
  String get availabilityTitle;

  /// No description provided for @workPreferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Work Preferences'**
  String get workPreferencesTitle;

  /// No description provided for @earningsPayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Earnings & Payouts'**
  String get earningsPayoutTitle;

  /// No description provided for @bankAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Bank Account Details'**
  String get bankAccountTitle;

  /// No description provided for @ratingsReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ratings & Reviews'**
  String get ratingsReviewsTitle;

  /// No description provided for @businessDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Details'**
  String get businessDetailsTitle;

  /// No description provided for @contactInformationTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get contactInformationTitle;

  /// No description provided for @registeredAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Registered Address'**
  String get registeredAddressTitle;

  /// No description provided for @registrationDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'GST / Registration Details'**
  String get registrationDetailsTitle;

  /// No description provided for @branchManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Branch Management'**
  String get branchManagementTitle;

  /// No description provided for @teamMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Team Members'**
  String get teamMembersTitle;

  /// No description provided for @operatingLocationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Operating Locations'**
  String get operatingLocationsTitle;

  /// No description provided for @businessDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Documents'**
  String get businessDocumentsTitle;

  /// No description provided for @paymentBillingTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment & Billing Details'**
  String get paymentBillingTitle;

  /// No description provided for @organizationDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Organization Details'**
  String get organizationDetailsTitle;

  /// No description provided for @authorizedContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Authorized Contact Person'**
  String get authorizedContactTitle;

  /// No description provided for @employeeManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Employee / User Management'**
  String get employeeManagementTitle;

  /// No description provided for @rolesPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Roles & Permissions'**
  String get rolesPermissionsTitle;

  /// No description provided for @contractsTitle.
  ///
  /// In en, this message translates to:
  /// **'AMC / Service Contracts'**
  String get contractsTitle;

  /// No description provided for @billingInformationTitle.
  ///
  /// In en, this message translates to:
  /// **'Billing Information'**
  String get billingInformationTitle;

  /// No description provided for @invoicesPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoices & Payments'**
  String get invoicesPaymentsTitle;

  /// No description provided for @notificationPreferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Preferences'**
  String get notificationPreferencesTitle;

  /// No description provided for @securitySettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Security Settings'**
  String get securitySettingsTitle;

  /// No description provided for @backendDependencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Backend connection required'**
  String get backendDependencyTitle;

  /// No description provided for @backendDependencyMessage.
  ///
  /// In en, this message translates to:
  /// **'This account feature will be available when the profile service is connected. No changes were made.'**
  String get backendDependencyMessage;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get profileNameLabel;

  /// No description provided for @profileMobileReadOnlyMessage.
  ///
  /// In en, this message translates to:
  /// **'Mobile number is tied to the demo identity.'**
  String get profileMobileReadOnlyMessage;

  /// No description provided for @profileDetailsInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter a name and a valid email address.'**
  String get profileDetailsInvalidMessage;

  /// No description provided for @saveProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get saveProfileButton;

  /// No description provided for @profileAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get profileAddressLabel;

  /// No description provided for @profileCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get profileCityLabel;

  /// No description provided for @profileServiceCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary service category'**
  String get profileServiceCategoryLabel;

  /// No description provided for @profileServiceAreasLabel.
  ///
  /// In en, this message translates to:
  /// **'Service areas'**
  String get profileServiceAreasLabel;

  /// No description provided for @profileExperienceLabel.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get profileExperienceLabel;

  /// No description provided for @profileBusinessTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Business type'**
  String get profileBusinessTypeLabel;

  /// No description provided for @profileWebsiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get profileWebsiteLabel;

  /// No description provided for @profileIndustryLabel.
  ///
  /// In en, this message translates to:
  /// **'Industry'**
  String get profileIndustryLabel;

  /// No description provided for @profileAuthorizedContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Authorized contact'**
  String get profileAuthorizedContactLabel;

  /// No description provided for @profileAddressesLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved addresses'**
  String get profileAddressesLabel;

  /// No description provided for @profileListHint.
  ///
  /// In en, this message translates to:
  /// **'Add one item per line'**
  String get profileListHint;

  /// No description provided for @profilePortfolioLabel.
  ///
  /// In en, this message translates to:
  /// **'Portfolio items'**
  String get profilePortfolioLabel;

  /// No description provided for @profileDocumentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo documents'**
  String get profileDocumentsLabel;

  /// No description provided for @profileEmailNotificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Email notifications'**
  String get profileEmailNotificationsLabel;

  /// No description provided for @profilePushNotificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get profilePushNotificationsLabel;

  /// No description provided for @oneTimeServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'One-time service request'**
  String get oneTimeServiceTitle;

  /// No description provided for @serviceLabel.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get serviceLabel;

  /// No description provided for @branchLabel.
  ///
  /// In en, this message translates to:
  /// **'Corporate branch'**
  String get branchLabel;

  /// No description provided for @requirementsLabel.
  ///
  /// In en, this message translates to:
  /// **'Requirements'**
  String get requirementsLabel;

  /// No description provided for @requirementsHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the issue, equipment, and access instructions'**
  String get requirementsHint;

  /// No description provided for @requirementsValidationMessage.
  ///
  /// In en, this message translates to:
  /// **'Describe the requirements in at least 10 characters.'**
  String get requirementsValidationMessage;

  /// No description provided for @attachmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachmentsLabel;

  /// No description provided for @attachmentsHint.
  ///
  /// In en, this message translates to:
  /// **'Demo only: add one filename per line'**
  String get attachmentsHint;

  /// No description provided for @reviewRequestButton.
  ///
  /// In en, this message translates to:
  /// **'Review request'**
  String get reviewRequestButton;

  /// No description provided for @saveRequestDraftButton.
  ///
  /// In en, this message translates to:
  /// **'Save request draft'**
  String get saveRequestDraftButton;

  /// No description provided for @serviceDraftSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Service request draft saved locally.'**
  String get serviceDraftSavedMessage;

  /// No description provided for @submitServiceRequestButton.
  ///
  /// In en, this message translates to:
  /// **'Submit demo request'**
  String get submitServiceRequestButton;

  /// No description provided for @editRequestButton.
  ///
  /// In en, this message translates to:
  /// **'Edit request'**
  String get editRequestButton;

  /// No description provided for @requestConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Request submitted'**
  String get requestConfirmationTitle;

  /// No description provided for @serviceRequestSubmittedMessage.
  ///
  /// In en, this message translates to:
  /// **'Demo request submitted locally. No provider was contacted.'**
  String get serviceRequestSubmittedMessage;

  /// No description provided for @myServiceRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'My service requests'**
  String get myServiceRequestsTitle;

  /// No description provided for @noServiceRequestsMessage.
  ///
  /// In en, this message translates to:
  /// **'No one-time service requests yet.'**
  String get noServiceRequestsMessage;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @demoContactUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Demo contact action is unavailable on this device.'**
  String get demoContactUnavailableMessage;

  /// No description provided for @demoContactOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo contact options'**
  String get demoContactOptionsTitle;

  /// No description provided for @callButton.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callButton;

  /// No description provided for @whatsappButton.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsappButton;

  /// No description provided for @emailButton.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailButton;

  /// No description provided for @inAppEnquiryButton.
  ///
  /// In en, this message translates to:
  /// **'In-app enquiry'**
  String get inAppEnquiryButton;

  /// No description provided for @providerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search providers'**
  String get providerSearchHint;

  /// No description provided for @noProvidersFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'No providers match this search.'**
  String get noProvidersFoundMessage;

  /// No description provided for @providerVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified provider'**
  String get providerVerified;

  /// No description provided for @providerPending.
  ///
  /// In en, this message translates to:
  /// **'Verification pending'**
  String get providerPending;

  /// No description provided for @providerCoverageTitle.
  ///
  /// In en, this message translates to:
  /// **'Coverage'**
  String get providerCoverageTitle;

  /// No description provided for @requestAmcQuoteButton.
  ///
  /// In en, this message translates to:
  /// **'Request AMC quote'**
  String get requestAmcQuoteButton;

  /// No description provided for @amcEnquiryNextStepMessage.
  ///
  /// In en, this message translates to:
  /// **'AMC enquiry form is the next local workflow.'**
  String get amcEnquiryNextStepMessage;

  /// No description provided for @amcEnquiryTitle.
  ///
  /// In en, this message translates to:
  /// **'AMC enquiry'**
  String get amcEnquiryTitle;

  /// No description provided for @equipmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get equipmentLabel;

  /// No description provided for @amcNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get amcNotesLabel;

  /// No description provided for @amcEquipmentRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the equipment needing coverage.'**
  String get amcEquipmentRequired;

  /// No description provided for @submitAmcEnquiryButton.
  ///
  /// In en, this message translates to:
  /// **'Submit AMC enquiry'**
  String get submitAmcEnquiryButton;

  /// No description provided for @amcEnquirySubmittedMessage.
  ///
  /// In en, this message translates to:
  /// **'AMC enquiry submitted locally. No provider was contacted.'**
  String get amcEnquirySubmittedMessage;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This action requires backend confirmation. Your account has not been deleted.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @confirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmButton;

  /// No description provided for @cookiePolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Cookie Policy'**
  String get cookiePolicyTitle;

  /// No description provided for @helpCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenterTitle;

  /// No description provided for @faqsTitle.
  ///
  /// In en, this message translates to:
  /// **'FAQs'**
  String get faqsTitle;

  /// No description provided for @contactSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contactSupportTitle;

  /// No description provided for @reportProblemTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a Problem'**
  String get reportProblemTitle;

  /// No description provided for @workReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Work Reports'**
  String get workReportsTitle;

  /// No description provided for @receiptsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Receipts'**
  String get receiptsTitle;

  /// No description provided for @documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsTitle;

  /// No description provided for @searchRecordsHint.
  ///
  /// In en, this message translates to:
  /// **'Search demo records'**
  String get searchRecordsHint;

  /// No description provided for @filterStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter by status'**
  String get filterStatusLabel;

  /// No description provided for @allStatusesLabel.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get allStatusesLabel;

  /// No description provided for @noMatchingRecordsMessage.
  ///
  /// In en, this message translates to:
  /// **'No matching demo records'**
  String get noMatchingRecordsMessage;

  /// No description provided for @previewPdfButton.
  ///
  /// In en, this message translates to:
  /// **'Preview PDF'**
  String get previewPdfButton;

  /// No description provided for @sharePdfButton.
  ///
  /// In en, this message translates to:
  /// **'Share demo PDF'**
  String get sharePdfButton;

  /// No description provided for @demoRecordNotice.
  ///
  /// In en, this message translates to:
  /// **'Fictional demo record. External processing has not occurred.'**
  String get demoRecordNotice;

  /// No description provided for @workOrderLabel.
  ///
  /// In en, this message translates to:
  /// **'Work order'**
  String get workOrderLabel;

  /// No description provided for @technicianLabel.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get technicianLabel;

  /// No description provided for @customerLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerLabel;

  /// No description provided for @completionLabel.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get completionLabel;

  /// No description provided for @paymentReceiptLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get paymentReceiptLabel;

  /// No description provided for @invoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceLabel;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @paidOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get paidOnLabel;

  /// No description provided for @methodLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get methodLabel;

  /// No description provided for @documentVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Document version'**
  String get documentVersionLabel;

  /// No description provided for @fileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get fileNameLabel;

  /// No description provided for @createdAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Created at'**
  String get createdAtLabel;

  /// No description provided for @gstSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'GST Settings'**
  String get gstSettingsTitle;

  /// No description provided for @businessLegalNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business legal name'**
  String get businessLegalNameLabel;

  /// No description provided for @gstRegisteredLabel.
  ///
  /// In en, this message translates to:
  /// **'GST registered'**
  String get gstRegisteredLabel;

  /// No description provided for @gstinDemoIdentifierLabel.
  ///
  /// In en, this message translates to:
  /// **'GSTIN / demo identifier'**
  String get gstinDemoIdentifierLabel;

  /// No description provided for @supplierStateCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplier state code'**
  String get supplierStateCodeLabel;

  /// No description provided for @saveGstSettingsButton.
  ///
  /// In en, this message translates to:
  /// **'Save GST settings'**
  String get saveGstSettingsButton;

  /// No description provided for @gstSettingsSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'GST settings saved locally as demo data.'**
  String get gstSettingsSavedMessage;

  /// No description provided for @invoicePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice preview'**
  String get invoicePreviewTitle;

  /// No description provided for @paymentDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment details'**
  String get paymentDetailsTitle;

  /// No description provided for @recordStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Record status'**
  String get recordStatusLabel;

  /// No description provided for @invoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoicesTitle;

  /// No description provided for @paymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsTitle;

  /// No description provided for @amcCoveredServicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Covered services'**
  String get amcCoveredServicesLabel;

  /// No description provided for @relatedInvoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Related invoice'**
  String get relatedInvoiceLabel;

  /// No description provided for @demoBillingNotice.
  ///
  /// In en, this message translates to:
  /// **'Fictional demo billing record. No payment was processed.'**
  String get demoBillingNotice;

  /// No description provided for @problemLabel.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get problemLabel;

  /// No description provided for @workPerformedLabel.
  ///
  /// In en, this message translates to:
  /// **'Work performed'**
  String get workPerformedLabel;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @invoiceNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoice number'**
  String get invoiceNumberLabel;

  /// No description provided for @supplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierLabel;

  /// No description provided for @recipientLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get recipientLabel;

  /// No description provided for @invoiceDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoice date'**
  String get invoiceDateLabel;

  /// No description provided for @placeOfSupplyLabel.
  ///
  /// In en, this message translates to:
  /// **'Place of supply'**
  String get placeOfSupplyLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @taxableValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Taxable value'**
  String get taxableValueLabel;

  /// No description provided for @cgstLabel.
  ///
  /// In en, this message translates to:
  /// **'CGST'**
  String get cgstLabel;

  /// No description provided for @sgstLabel.
  ///
  /// In en, this message translates to:
  /// **'SGST'**
  String get sgstLabel;

  /// No description provided for @igstLabel.
  ///
  /// In en, this message translates to:
  /// **'IGST'**
  String get igstLabel;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @contractNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Contract number'**
  String get contractNumberLabel;

  /// No description provided for @clientLabel.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get clientLabel;

  /// No description provided for @effectivePeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Effective period'**
  String get effectivePeriodLabel;

  /// No description provided for @closeButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeButton;

  /// No description provided for @gstDemoNotice.
  ///
  /// In en, this message translates to:
  /// **'GSTIN and registration details are fictional and have not been verified.'**
  String get gstDemoNotice;

  /// No description provided for @maharashtraStateOption.
  ///
  /// In en, this message translates to:
  /// **'27 - Maharashtra'**
  String get maharashtraStateOption;

  /// No description provided for @karnatakaStateOption.
  ///
  /// In en, this message translates to:
  /// **'29 - Karnataka'**
  String get karnatakaStateOption;

  /// No description provided for @companyWorkforceTitle.
  ///
  /// In en, this message translates to:
  /// **'Workforce management'**
  String get companyWorkforceTitle;

  /// No description provided for @workforceOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get workforceOverviewTitle;

  /// No description provided for @workforceTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get workforceTeamTitle;

  /// No description provided for @workforceWorkOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Work orders'**
  String get workforceWorkOrdersTitle;

  /// No description provided for @workforceAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get workforceAttendanceTitle;

  /// No description provided for @workforcePerformanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get workforcePerformanceTitle;

  /// No description provided for @companySettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Company settings'**
  String get companySettingsTitle;

  /// No description provided for @companyLocalSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Account-scoped local settings'**
  String get companyLocalSettingsTitle;

  /// No description provided for @companyLocalSettingsNotice.
  ///
  /// In en, this message translates to:
  /// **'These preferences apply to this Company demo account. Delivery and authorization remain backend responsibilities.'**
  String get companyLocalSettingsNotice;

  /// No description provided for @companyLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get companyLanguageLabel;

  /// No description provided for @companyEmailNotificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Email notifications'**
  String get companyEmailNotificationsLabel;

  /// No description provided for @companyInAppUpdatesLabel.
  ///
  /// In en, this message translates to:
  /// **'In-app updates'**
  String get companyInAppUpdatesLabel;

  /// No description provided for @companySmsNotificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'SMS notifications'**
  String get companySmsNotificationsLabel;

  /// No description provided for @companySecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security and access'**
  String get companySecurityTitle;

  /// No description provided for @companySecurityNotice.
  ///
  /// In en, this message translates to:
  /// **'Real identity, role authorization, sessions and account deletion require backend support.'**
  String get companySecurityNotice;

  /// No description provided for @companyWorkspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Company workspace'**
  String get companyWorkspaceTitle;

  /// No description provided for @companyWorkspaceLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load company workspace.'**
  String get companyWorkspaceLoadError;

  /// No description provided for @companyWorkspaceCrmLeads.
  ///
  /// In en, this message translates to:
  /// **'CRM & Leads'**
  String get companyWorkspaceCrmLeads;

  /// No description provided for @companyWorkspaceServicesBranches.
  ///
  /// In en, this message translates to:
  /// **'Services & Branches'**
  String get companyWorkspaceServicesBranches;

  /// No description provided for @companyWorkspaceFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get companyWorkspaceFinance;

  /// No description provided for @companyWorkspaceAmcMaintenance.
  ///
  /// In en, this message translates to:
  /// **'AMC & Maintenance'**
  String get companyWorkspaceAmcMaintenance;

  /// No description provided for @companyWorkspaceReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get companyWorkspaceReports;

  /// No description provided for @companyPortfolioReviews.
  ///
  /// In en, this message translates to:
  /// **'Portfolio & reviews'**
  String get companyPortfolioReviews;

  /// No description provided for @companySupportComplaints.
  ///
  /// In en, this message translates to:
  /// **'Support & complaints'**
  String get companySupportComplaints;

  /// No description provided for @companyAddRecord.
  ///
  /// In en, this message translates to:
  /// **'Add record'**
  String get companyAddRecord;

  /// No description provided for @companyAddRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Add company record'**
  String get companyAddRecordTitle;

  /// No description provided for @companyNameTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Name / title'**
  String get companyNameTitleLabel;

  /// No description provided for @companySummaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get companySummaryLabel;

  /// No description provided for @companyDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get companyDetailsLabel;

  /// No description provided for @companyRecordTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Record type'**
  String get companyRecordTypeLabel;

  /// No description provided for @companyCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get companyCancel;

  /// No description provided for @companySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get companySave;

  /// No description provided for @companyCreatedLocally.
  ///
  /// In en, this message translates to:
  /// **'Created locally'**
  String get companyCreatedLocally;

  /// No description provided for @companyFollowUpRequired.
  ///
  /// In en, this message translates to:
  /// **'Follow-up required'**
  String get companyFollowUpRequired;

  /// No description provided for @companyRecordsLabel.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get companyRecordsLabel;

  /// No description provided for @companyActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get companyActiveLabel;

  /// No description provided for @companyQuoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get companyQuoteLabel;

  /// No description provided for @companyNoRecords.
  ///
  /// In en, this message translates to:
  /// **'No records yet. Add a local demo record to begin.'**
  String get companyNoRecords;

  /// No description provided for @companyAdvanceStatus.
  ///
  /// In en, this message translates to:
  /// **'Advance status'**
  String get companyAdvanceStatus;

  /// No description provided for @companyToggleActive.
  ///
  /// In en, this message translates to:
  /// **'Toggle active state'**
  String get companyToggleActive;

  /// No description provided for @companyOpenDetailNote.
  ///
  /// In en, this message translates to:
  /// **'Open detail note'**
  String get companyOpenDetailNote;

  /// No description provided for @companyStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get companyStatusLabel;

  /// No description provided for @companyBranchLabel.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get companyBranchLabel;

  /// No description provided for @companyClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get companyClose;

  /// No description provided for @companyMarketplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Marketplace operations'**
  String get companyMarketplaceTitle;

  /// No description provided for @companyLeadOffers.
  ///
  /// In en, this message translates to:
  /// **'Lead offers'**
  String get companyLeadOffers;

  /// No description provided for @companyAcceptedJobs.
  ///
  /// In en, this message translates to:
  /// **'Accepted jobs'**
  String get companyAcceptedJobs;

  /// No description provided for @companyHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get companyHistory;

  /// No description provided for @companyNoEligibleOffers.
  ///
  /// In en, this message translates to:
  /// **'No eligible Company offers. New offers remain sequential and consent-scoped.'**
  String get companyNoEligibleOffers;

  /// No description provided for @companyNoAcceptedJobs.
  ///
  /// In en, this message translates to:
  /// **'No accepted Company jobs yet.'**
  String get companyNoAcceptedJobs;

  /// No description provided for @companyNoHandledOffers.
  ///
  /// In en, this message translates to:
  /// **'No declined, expired or handled Company offers yet.'**
  String get companyNoHandledOffers;

  /// No description provided for @companyRetryMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Retry marketplace'**
  String get companyRetryMarketplace;

  /// No description provided for @companyDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get companyDecline;

  /// No description provided for @companyAcceptOffer.
  ///
  /// In en, this message translates to:
  /// **'Accept offer'**
  String get companyAcceptOffer;

  /// No description provided for @companyConsentLabel.
  ///
  /// In en, this message translates to:
  /// **'Consent'**
  String get companyConsentLabel;

  /// No description provided for @companyAuthorizedChannels.
  ///
  /// In en, this message translates to:
  /// **'Authorized channels available'**
  String get companyAuthorizedChannels;

  /// No description provided for @companyContactScoped.
  ///
  /// In en, this message translates to:
  /// **'Contact remains scoped'**
  String get companyContactScoped;

  /// No description provided for @companySendToDispatch.
  ///
  /// In en, this message translates to:
  /// **'Send to company dispatch'**
  String get companySendToDispatch;

  /// No description provided for @companyCrmLeadLabel.
  ///
  /// In en, this message translates to:
  /// **'CRM lead'**
  String get companyCrmLeadLabel;

  /// No description provided for @subscriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscriptionLabel;

  /// No description provided for @portfolioLabel.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get portfolioLabel;

  /// No description provided for @quoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get quoteLabel;

  /// No description provided for @expenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expenseLabel;

  /// No description provided for @amcContractLabel.
  ///
  /// In en, this message translates to:
  /// **'AMC contract'**
  String get amcContractLabel;

  /// No description provided for @reportLabel.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportLabel;

  /// No description provided for @notificationLabel.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notificationLabel;

  /// No description provided for @companyAddProject.
  ///
  /// In en, this message translates to:
  /// **'Add project'**
  String get companyAddProject;

  /// No description provided for @companyRetryPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Retry portfolio'**
  String get companyRetryPortfolio;

  /// No description provided for @companyPublicationBoundaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Review and publication boundary'**
  String get companyPublicationBoundaryTitle;

  /// No description provided for @companyPublicationBoundaryNotice.
  ///
  /// In en, this message translates to:
  /// **'Published work is illustrative until backend media and review moderation are available.'**
  String get companyPublicationBoundaryNotice;

  /// No description provided for @companyNoProjects.
  ///
  /// In en, this message translates to:
  /// **'No projects yet. Add a draft to begin.'**
  String get companyNoProjects;

  /// No description provided for @companyPortfolioSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Portfolio submitted'**
  String get companyPortfolioSubmitted;

  /// No description provided for @companyProjectPendingReview.
  ///
  /// In en, this message translates to:
  /// **'The project is pending local review.'**
  String get companyProjectPendingReview;

  /// No description provided for @companyProjectDetails.
  ///
  /// In en, this message translates to:
  /// **'Project details'**
  String get companyProjectDetails;

  /// No description provided for @companyEditProject.
  ///
  /// In en, this message translates to:
  /// **'Edit project'**
  String get companyEditProject;

  /// No description provided for @companySubmitForReview.
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get companySubmitForReview;

  /// No description provided for @companyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get companyDelete;

  /// No description provided for @companyReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Review note'**
  String get companyReviewNote;

  /// No description provided for @companyMediaMetadata.
  ///
  /// In en, this message translates to:
  /// **'Media metadata'**
  String get companyMediaMetadata;

  /// No description provided for @companyBefore.
  ///
  /// In en, this message translates to:
  /// **'before'**
  String get companyBefore;

  /// No description provided for @companyAfter.
  ///
  /// In en, this message translates to:
  /// **'after'**
  String get companyAfter;

  /// No description provided for @companyNewProject.
  ///
  /// In en, this message translates to:
  /// **'New portfolio project'**
  String get companyNewProject;

  /// No description provided for @companyEditPortfolioProject.
  ///
  /// In en, this message translates to:
  /// **'Edit portfolio project'**
  String get companyEditPortfolioProject;

  /// No description provided for @companyProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Project title'**
  String get companyProjectTitle;

  /// No description provided for @companyLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get companyLocationLabel;

  /// No description provided for @companyDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get companyDescriptionLabel;

  /// No description provided for @companyStatusLabel2.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get companyStatusLabel2;

  /// No description provided for @companyAddBefore.
  ///
  /// In en, this message translates to:
  /// **'Add before'**
  String get companyAddBefore;

  /// No description provided for @companyAddAfter.
  ///
  /// In en, this message translates to:
  /// **'Add after'**
  String get companyAddAfter;

  /// No description provided for @companyMediaMetadataNotice.
  ///
  /// In en, this message translates to:
  /// **'local media metadata record(s); files are not uploaded.'**
  String get companyMediaMetadataNotice;

  /// No description provided for @companyServiceProject.
  ///
  /// In en, this message translates to:
  /// **'Service project'**
  String get companyServiceProject;

  /// No description provided for @companyNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get companyNotSpecified;

  /// No description provided for @companyNewTicket.
  ///
  /// In en, this message translates to:
  /// **'New ticket'**
  String get companyNewTicket;

  /// No description provided for @companyRetrySupport.
  ///
  /// In en, this message translates to:
  /// **'Retry support'**
  String get companyRetrySupport;

  /// No description provided for @companyLocalSupportHistory.
  ///
  /// In en, this message translates to:
  /// **'Local support history'**
  String get companyLocalSupportHistory;

  /// No description provided for @companyNoSupportTickets.
  ///
  /// In en, this message translates to:
  /// **'No support tickets yet.'**
  String get companyNoSupportTickets;

  /// No description provided for @companyCreateSupportTicket.
  ///
  /// In en, this message translates to:
  /// **'Create support ticket'**
  String get companyCreateSupportTicket;

  /// No description provided for @companyGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get companyGeneral;

  /// No description provided for @companyComplaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint'**
  String get companyComplaint;

  /// No description provided for @companyAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get companyAccount;

  /// No description provided for @companyPortfolioReview.
  ///
  /// In en, this message translates to:
  /// **'Portfolio review'**
  String get companyPortfolioReview;

  /// No description provided for @companyCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get companyCategory;

  /// No description provided for @companySubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get companySubject;

  /// No description provided for @companyChooseAttachment.
  ///
  /// In en, this message translates to:
  /// **'Choose attachment metadata'**
  String get companyChooseAttachment;

  /// No description provided for @companyDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get companyDetails;

  /// No description provided for @companyAttachmentName.
  ///
  /// In en, this message translates to:
  /// **'Attachment name (metadata only)'**
  String get companyAttachmentName;

  /// No description provided for @companyCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get companyCreate;

  /// No description provided for @companyTicketSaved.
  ///
  /// In en, this message translates to:
  /// **'Support ticket saved'**
  String get companyTicketSaved;

  /// No description provided for @companyNoLocalReplies.
  ///
  /// In en, this message translates to:
  /// **'No local replies yet.'**
  String get companyNoLocalReplies;

  /// No description provided for @companyAddLocalMessage.
  ///
  /// In en, this message translates to:
  /// **'Add local message'**
  String get companyAddLocalMessage;

  /// No description provided for @companyAttachmentMetadata.
  ///
  /// In en, this message translates to:
  /// **'Attachment metadata'**
  String get companyAttachmentMetadata;

  /// No description provided for @companySaveMessage.
  ///
  /// In en, this message translates to:
  /// **'Save message'**
  String get companySaveMessage;

  /// No description provided for @draftStatus.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draftStatus;

  /// No description provided for @pendingReviewStatus.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get pendingReviewStatus;

  /// No description provided for @publishedStatus.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get publishedStatus;

  /// No description provided for @rejectedStatus.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejectedStatus;

  /// No description provided for @companySupportHistoryNotice.
  ///
  /// In en, this message translates to:
  /// **'Tickets are stored locally. No external ticket has been opened.'**
  String get companySupportHistoryNotice;

  /// No description provided for @companyConversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get companyConversation;

  /// No description provided for @companySupportDemo.
  ///
  /// In en, this message translates to:
  /// **'Support demo'**
  String get companySupportDemo;

  /// No description provided for @companyStartReview.
  ///
  /// In en, this message translates to:
  /// **'Start review'**
  String get companyStartReview;

  /// No description provided for @companyOpenStatus.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get companyOpenStatus;

  /// No description provided for @companyInProgressStatus.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get companyInProgressStatus;

  /// No description provided for @companyResolvedStatus.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get companyResolvedStatus;

  /// No description provided for @companyClosedStatus.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get companyClosedStatus;

  /// No description provided for @companyLocalTicketNotice.
  ///
  /// In en, this message translates to:
  /// **'Your local Company support ticket is ready for review.'**
  String get companyLocalTicketNotice;

  /// No description provided for @companyLabel.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get companyLabel;

  /// No description provided for @workforceActiveEmployees.
  ///
  /// In en, this message translates to:
  /// **'Active employees'**
  String get workforceActiveEmployees;

  /// No description provided for @workforceActiveJobs.
  ///
  /// In en, this message translates to:
  /// **'Active jobs'**
  String get workforceActiveJobs;

  /// No description provided for @workforceHighPriorityJobs.
  ///
  /// In en, this message translates to:
  /// **'High-priority jobs'**
  String get workforceHighPriorityJobs;

  /// No description provided for @workforceClosedJobs.
  ///
  /// In en, this message translates to:
  /// **'Closed jobs'**
  String get workforceClosedJobs;

  /// No description provided for @workforceOperationsWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Operations workflow'**
  String get workforceOperationsWorkflow;

  /// No description provided for @workforceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, employee ID or branch'**
  String get workforceSearchHint;

  /// No description provided for @workforceActiveOnly.
  ///
  /// In en, this message translates to:
  /// **'Active employees only'**
  String get workforceActiveOnly;

  /// No description provided for @workforceNoEmployees.
  ///
  /// In en, this message translates to:
  /// **'No employees match these filters.'**
  String get workforceNoEmployees;

  /// No description provided for @workforceAddEmployee.
  ///
  /// In en, this message translates to:
  /// **'Add employee'**
  String get workforceAddEmployee;

  /// No description provided for @workforceFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get workforceFullName;

  /// No description provided for @workforceFullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a full name'**
  String get workforceFullNameRequired;

  /// No description provided for @workforceDesignation.
  ///
  /// In en, this message translates to:
  /// **'Designation'**
  String get workforceDesignation;

  /// No description provided for @workforceDesignationRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a designation'**
  String get workforceDesignationRequired;

  /// No description provided for @workforceSaveEmployee.
  ///
  /// In en, this message translates to:
  /// **'Save employee'**
  String get workforceSaveEmployee;

  /// No description provided for @workforceEditEmployee.
  ///
  /// In en, this message translates to:
  /// **'Edit employee'**
  String get workforceEditEmployee;

  /// No description provided for @workforceBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get workforceBranch;

  /// No description provided for @workforceSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get workforceSaveChanges;

  /// No description provided for @workforceApproveClose.
  ///
  /// In en, this message translates to:
  /// **'Approve and close job'**
  String get workforceApproveClose;

  /// No description provided for @workforceReassignTechnician.
  ///
  /// In en, this message translates to:
  /// **'Reassign technician'**
  String get workforceReassignTechnician;

  /// No description provided for @workforceAssignTechnician.
  ///
  /// In en, this message translates to:
  /// **'Assign technician'**
  String get workforceAssignTechnician;

  /// No description provided for @workforceCustomerLocation.
  ///
  /// In en, this message translates to:
  /// **'Customer and location'**
  String get workforceCustomerLocation;

  /// No description provided for @workforceServiceEquipment.
  ///
  /// In en, this message translates to:
  /// **'Service and equipment'**
  String get workforceServiceEquipment;

  /// No description provided for @workforceSchedulePriority.
  ///
  /// In en, this message translates to:
  /// **'Schedule and priority'**
  String get workforceSchedulePriority;

  /// No description provided for @workforceRequiredSkills.
  ///
  /// In en, this message translates to:
  /// **'Required skills'**
  String get workforceRequiredSkills;

  /// No description provided for @workforceInstructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get workforceInstructions;

  /// No description provided for @workforceProgressUpdate.
  ///
  /// In en, this message translates to:
  /// **'Progress update'**
  String get workforceProgressUpdate;

  /// No description provided for @workforceAssignedTechnicians.
  ///
  /// In en, this message translates to:
  /// **'Assigned technicians'**
  String get workforceAssignedTechnicians;

  /// No description provided for @workforceUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get workforceUnassigned;

  /// No description provided for @workforceStatusTimeline.
  ///
  /// In en, this message translates to:
  /// **'Status timeline'**
  String get workforceStatusTimeline;

  /// No description provided for @workforceCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get workforceCheckIn;

  /// No description provided for @workforceAttendanceRecords.
  ///
  /// In en, this message translates to:
  /// **'Attendance records'**
  String get workforceAttendanceRecords;

  /// No description provided for @workforceTrackedJobs.
  ///
  /// In en, this message translates to:
  /// **'Tracked jobs'**
  String get workforceTrackedJobs;

  /// No description provided for @workforceCompletedJobs.
  ///
  /// In en, this message translates to:
  /// **'Completed jobs'**
  String get workforceCompletedJobs;

  /// No description provided for @workforceCompletionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion rate'**
  String get workforceCompletionRate;

  /// No description provided for @workforcePendingWorkload.
  ///
  /// In en, this message translates to:
  /// **'Pending workload'**
  String get workforcePendingWorkload;

  /// No description provided for @workforceTechnicianWorkload.
  ///
  /// In en, this message translates to:
  /// **'Technician workload'**
  String get workforceTechnicianWorkload;

  /// No description provided for @workforceCompleted.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get workforceCompleted;

  /// No description provided for @workforcePending.
  ///
  /// In en, this message translates to:
  /// **'pending'**
  String get workforcePending;

  /// No description provided for @workforceJobs.
  ///
  /// In en, this message translates to:
  /// **'jobs'**
  String get workforceJobs;

  /// No description provided for @workforcePriority.
  ///
  /// In en, this message translates to:
  /// **'priority'**
  String get workforcePriority;

  /// No description provided for @workforceAssignedJobs.
  ///
  /// In en, this message translates to:
  /// **'Assigned workforce jobs'**
  String get workforceAssignedJobs;

  /// No description provided for @workforceNoAssignedJobs.
  ///
  /// In en, this message translates to:
  /// **'No jobs are assigned to you.'**
  String get workforceNoAssignedJobs;

  /// No description provided for @workforceProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get workforceProgress;

  /// No description provided for @workforceAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get workforceAccept;

  /// No description provided for @workforceReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get workforceReject;

  /// No description provided for @workforceStartWork.
  ///
  /// In en, this message translates to:
  /// **'Start work'**
  String get workforceStartWork;

  /// No description provided for @workforceUpdateProgress.
  ///
  /// In en, this message translates to:
  /// **'Update progress'**
  String get workforceUpdateProgress;

  /// No description provided for @workforceSubmitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get workforceSubmitReport;

  /// No description provided for @workforceRejectJob.
  ///
  /// In en, this message translates to:
  /// **'Reject job'**
  String get workforceRejectJob;

  /// No description provided for @workforceRejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Rejection reason'**
  String get workforceRejectionReason;

  /// No description provided for @workforceConfirmRejection.
  ///
  /// In en, this message translates to:
  /// **'Confirm rejection'**
  String get workforceConfirmRejection;

  /// No description provided for @workforceProgressDetails.
  ///
  /// In en, this message translates to:
  /// **'Progress details'**
  String get workforceProgressDetails;

  /// No description provided for @workforceDescribeProgress.
  ///
  /// In en, this message translates to:
  /// **'Describe work completed so far'**
  String get workforceDescribeProgress;

  /// No description provided for @workforceSaveProgress.
  ///
  /// In en, this message translates to:
  /// **'Save progress'**
  String get workforceSaveProgress;

  /// No description provided for @workforceCompletionReport.
  ///
  /// In en, this message translates to:
  /// **'Submit completion report'**
  String get workforceCompletionReport;

  /// No description provided for @workforceDiagnosticFindings.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic findings'**
  String get workforceDiagnosticFindings;

  /// No description provided for @workforceServiceNotes.
  ///
  /// In en, this message translates to:
  /// **'Service notes'**
  String get workforceServiceNotes;

  /// No description provided for @workforceDemoNotice.
  ///
  /// In en, this message translates to:
  /// **'Local demo workforce data. Assignment, attendance and approval actions are not connected to a backend.'**
  String get workforceDemoNotice;

  /// No description provided for @workforceNewRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get workforceNewRequest;

  /// No description provided for @workforceAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get workforceAssigned;

  /// No description provided for @workforceAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get workforceAccepted;

  /// No description provided for @workforceOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get workforceOnTheWay;

  /// No description provided for @workforceArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get workforceArrived;

  /// No description provided for @workforceWorkStarted.
  ///
  /// In en, this message translates to:
  /// **'Work started'**
  String get workforceWorkStarted;

  /// No description provided for @workforceInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get workforceInProgress;

  /// No description provided for @workforceOnHold.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get workforceOnHold;

  /// No description provided for @workforceAwaitingParts.
  ///
  /// In en, this message translates to:
  /// **'Awaiting parts'**
  String get workforceAwaitingParts;

  /// No description provided for @workforceAwaitingCustomer.
  ///
  /// In en, this message translates to:
  /// **'Awaiting customer'**
  String get workforceAwaitingCustomer;

  /// No description provided for @workforceCompletedStatus.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get workforceCompletedStatus;

  /// No description provided for @workforceAwaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get workforceAwaitingApproval;

  /// No description provided for @workforceClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get workforceClosed;

  /// No description provided for @workforceCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get workforceCancelled;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
