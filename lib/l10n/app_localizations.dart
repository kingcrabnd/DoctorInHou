import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'DoctorInHou'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue to your workspace'**
  String get loginSubtitle;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Verified peer-to-peer medical shift sharing for clinicians.'**
  String get loginTagline;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @usernameOrEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Username or Email'**
  String get usernameOrEmailLabel;

  /// No description provided for @usernameOrEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter username or email'**
  String get usernameOrEmailHint;

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your username or email'**
  String get usernameRequired;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signInWithKeycloak.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Keycloak'**
  String get signInWithKeycloak;

  /// No description provided for @keycloakAuthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in securely using your Keycloak clinician account (OAuth 2.0 + PKCE).'**
  String get keycloakAuthSubtitle;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @continueAsDemoDoctor.
  ///
  /// In en, this message translates to:
  /// **'Continue as Dr. Nguyen (Demo)'**
  String get continueAsDemoDoctor;

  /// No description provided for @demoHint.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: use any valid email and 6+ char password'**
  String get demoHint;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get navSchedule;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @shareShift.
  ///
  /// In en, this message translates to:
  /// **'Share Shift'**
  String get shareShift;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get homeTitle;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeGreeting(String name);

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @detailTitle.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailTitle;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyTitle;

  /// No description provided for @emptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pull down to refresh or check back later.'**
  String get emptySubtitle;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @appearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSection;

  /// No description provided for @languageVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @environmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get environmentLabel;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @specialtyCardiology.
  ///
  /// In en, this message translates to:
  /// **'Cardiology'**
  String get specialtyCardiology;

  /// No description provided for @specialtyInternalMedicine.
  ///
  /// In en, this message translates to:
  /// **'Internal Medicine'**
  String get specialtyInternalMedicine;

  /// No description provided for @specialtyPediatrics.
  ///
  /// In en, this message translates to:
  /// **'Pediatrics'**
  String get specialtyPediatrics;

  /// No description provided for @specialtyDermatology.
  ///
  /// In en, this message translates to:
  /// **'Dermatology'**
  String get specialtyDermatology;

  /// No description provided for @specialtyOrthopedics.
  ///
  /// In en, this message translates to:
  /// **'Orthopedics'**
  String get specialtyOrthopedics;

  /// No description provided for @specialtyNeurology.
  ///
  /// In en, this message translates to:
  /// **'Neurology'**
  String get specialtyNeurology;

  /// No description provided for @specialtyFamilyMedicine.
  ///
  /// In en, this message translates to:
  /// **'Family Medicine'**
  String get specialtyFamilyMedicine;

  /// No description provided for @specialtyEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get specialtyEmergency;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statusOpen;

  /// No description provided for @statusPendingReview.
  ///
  /// In en, this message translates to:
  /// **'Pending Review'**
  String get statusPendingReview;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @urgentBadge.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get urgentBadge;

  /// No description provided for @peerExchange.
  ///
  /// In en, this message translates to:
  /// **'Peer Exchange'**
  String get peerExchange;

  /// No description provided for @patientsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} patients'**
  String patientsCount(int count);

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @allNotificationsMarkedRead.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read.'**
  String get allNotificationsMarkedRead;

  /// No description provided for @allCaughtUpTitle.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get allCaughtUpTitle;

  /// No description provided for @allCaughtUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer requests and shift confirmations will appear here.'**
  String get allCaughtUpSubtitle;

  /// No description provided for @bannerNeedCoverageTitle.
  ///
  /// In en, this message translates to:
  /// **'Need trusted shift coverage?'**
  String get bannerNeedCoverageTitle;

  /// No description provided for @bannerNeedCoverageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share scheduled appointments with verified peers in minutes.'**
  String get bannerNeedCoverageSubtitle;

  /// No description provided for @shareAnAppointment.
  ///
  /// In en, this message translates to:
  /// **'Share an Appointment'**
  String get shareAnAppointment;

  /// No description provided for @todaysOverview.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Overview'**
  String get todaysOverview;

  /// No description provided for @metricToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get metricToday;

  /// No description provided for @metricRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get metricRequests;

  /// No description provided for @metricOpenCases.
  ///
  /// In en, this message translates to:
  /// **'Open Cases'**
  String get metricOpenCases;

  /// No description provided for @pendingRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending Appointment Requests'**
  String get pendingRequestsTitle;

  /// No description provided for @pendingRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review verified doctors ready to cover you'**
  String get pendingRequestsSubtitle;

  /// No description provided for @upcomingAppointmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Appointments'**
  String get upcomingAppointmentsTitle;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @noUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'No upcoming appointments'**
  String get noUpcomingTitle;

  /// No description provided for @noUpcomingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accepted or shared shifts will appear here.'**
  String get noUpcomingSubtitle;

  /// No description provided for @sharedByYou.
  ///
  /// In en, this message translates to:
  /// **'Shared by you'**
  String get sharedByYou;

  /// No description provided for @coveringShift.
  ///
  /// In en, this message translates to:
  /// **'Covering shift'**
  String get coveringShift;

  /// No description provided for @recentlySharedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently Shared Cases'**
  String get recentlySharedTitle;

  /// No description provided for @recentlySharedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Qualified shifts available across your network'**
  String get recentlySharedSubtitle;

  /// No description provided for @noOpenCasesTitle.
  ///
  /// In en, this message translates to:
  /// **'No open cases right now'**
  String get noOpenCasesTitle;

  /// No description provided for @noOpenCasesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pull down to refresh for newly posted shifts.'**
  String get noOpenCasesSubtitle;

  /// No description provided for @actionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Action Needed'**
  String get actionNeeded;

  /// No description provided for @forAppointment.
  ///
  /// In en, this message translates to:
  /// **'For: {title}'**
  String forAppointment(String title);

  /// No description provided for @yearsExpShort.
  ///
  /// In en, this message translates to:
  /// **'{years}y exp'**
  String yearsExpShort(int years);

  /// No description provided for @reviewButton.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewButton;

  /// No description provided for @confirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmButton;

  /// No description provided for @confirmCoveringDoctorTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Covering Doctor?'**
  String get confirmCoveringDoctorTitle;

  /// No description provided for @confirmCoveringDoctorContent.
  ///
  /// In en, this message translates to:
  /// **'Assign {doctorName} to cover \"{appointmentTitle}\"?\n\nBoth doctors will receive an instant confirmation notification.'**
  String confirmCoveringDoctorContent(
      String doctorName, String appointmentTitle);

  /// No description provided for @confirmTransfer.
  ///
  /// In en, this message translates to:
  /// **'Confirm Transfer'**
  String get confirmTransfer;

  /// No description provided for @confirmedDoctorNotified.
  ///
  /// In en, this message translates to:
  /// **'Confirmed! {doctorName} has been notified.'**
  String confirmedDoctorNotified(String doctorName);

  /// No description provided for @exploreCasesTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore Cases'**
  String get exploreCasesTitle;

  /// No description provided for @filterByLocation.
  ///
  /// In en, this message translates to:
  /// **'Filter by Location'**
  String get filterByLocation;

  /// No description provided for @allLocations.
  ///
  /// In en, this message translates to:
  /// **'All Locations'**
  String get allLocations;

  /// No description provided for @searchExploreHint.
  ///
  /// In en, this message translates to:
  /// **'Search specialty, hospital, or doctor...'**
  String get searchExploreHint;

  /// No description provided for @anyDate.
  ///
  /// In en, this message translates to:
  /// **'Any Date'**
  String get anyDate;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetFilters;

  /// No description provided for @allSpecialties.
  ///
  /// In en, this message translates to:
  /// **'All Specialties'**
  String get allSpecialties;

  /// No description provided for @casesAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 case available} other{{count} cases available}}'**
  String casesAvailable(int count);

  /// No description provided for @noMatchingAppointmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching appointments'**
  String get noMatchingAppointmentsTitle;

  /// No description provided for @noMatchingAppointmentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try broadening your specialty, date, or city filter.'**
  String get noMatchingAppointmentsSubtitle;

  /// No description provided for @clearAllFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear All Filters'**
  String get clearAllFilters;

  /// No description provided for @myScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'My Schedule'**
  String get myScheduleTitle;

  /// No description provided for @allDates.
  ///
  /// In en, this message translates to:
  /// **'All Dates'**
  String get allDates;

  /// No description provided for @tabUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tabUpcoming;

  /// No description provided for @tabSharedByMe.
  ///
  /// In en, this message translates to:
  /// **'Shared by Me'**
  String get tabSharedByMe;

  /// No description provided for @tabAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get tabAccepted;

  /// No description provided for @tabPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get tabPending;

  /// No description provided for @tabCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tabCompleted;

  /// No description provided for @showingDate.
  ///
  /// In en, this message translates to:
  /// **'Showing {date}'**
  String showingDate(String date);

  /// No description provided for @noShiftsInTabTitle.
  ///
  /// In en, this message translates to:
  /// **'No {tabLabel} shifts'**
  String noShiftsInTabTitle(String tabLabel);

  /// No description provided for @noShiftsForDateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No appointments match this date in the selected tab.'**
  String get noShiftsForDateSubtitle;

  /// No description provided for @noShiftsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share an appointment or explore open cases to fill your schedule.'**
  String get noShiftsEmptySubtitle;

  /// No description provided for @showAllDates.
  ///
  /// In en, this message translates to:
  /// **'Show All Dates'**
  String get showAllDates;

  /// No description provided for @acceptedCoverage.
  ///
  /// In en, this message translates to:
  /// **'Accepted coverage'**
  String get acceptedCoverage;

  /// No description provided for @requestedByYou.
  ///
  /// In en, this message translates to:
  /// **'Requested by you'**
  String get requestedByYou;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous Month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next Month'**
  String get nextMonth;

  /// No description provided for @weekdayMon.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get weekdaySun;

  /// No description provided for @appointmentDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointment Details'**
  String get appointmentDetailsTitle;

  /// No description provided for @appointmentNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointment not found'**
  String get appointmentNotFoundTitle;

  /// No description provided for @appointmentNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This shift may have been removed or archived.'**
  String get appointmentNotFoundSubtitle;

  /// No description provided for @compensationLabel.
  ///
  /// In en, this message translates to:
  /// **'Compensation'**
  String get compensationLabel;

  /// No description provided for @patientLoadLabel.
  ///
  /// In en, this message translates to:
  /// **'Patient Load'**
  String get patientLoadLabel;

  /// No description provided for @youConfirmedCoverage.
  ///
  /// In en, this message translates to:
  /// **'You are confirmed to cover this shift'**
  String get youConfirmedCoverage;

  /// No description provided for @coverageConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Coverage Confirmed'**
  String get coverageConfirmed;

  /// No description provided for @coveringDoctorLabel.
  ///
  /// In en, this message translates to:
  /// **'Covering Doctor: {doctorName}'**
  String coveringDoctorLabel(String doctorName);

  /// No description provided for @messageCoveringDoctor.
  ///
  /// In en, this message translates to:
  /// **'Message Covering Doctor'**
  String get messageCoveringDoctor;

  /// No description provided for @incomingRequestsCount.
  ///
  /// In en, this message translates to:
  /// **'Incoming Requests ({count})'**
  String incomingRequestsCount(int count);

  /// No description provided for @requestDeclined.
  ///
  /// In en, this message translates to:
  /// **'Request declined.'**
  String get requestDeclined;

  /// No description provided for @locationAndSchedule.
  ///
  /// In en, this message translates to:
  /// **'Location & Schedule'**
  String get locationAndSchedule;

  /// No description provided for @originalDoctor.
  ///
  /// In en, this message translates to:
  /// **'Original Doctor'**
  String get originalDoctor;

  /// No description provided for @youBadge.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youBadge;

  /// No description provided for @reviewsAndExp.
  ///
  /// In en, this message translates to:
  /// **'{rating} ({reviewCount} reviews) • {years} yrs exp'**
  String reviewsAndExp(String rating, int reviewCount, int years);

  /// No description provided for @requiredQualifications.
  ///
  /// In en, this message translates to:
  /// **'Required Qualifications'**
  String get requiredQualifications;

  /// No description provided for @appointmentOverview.
  ///
  /// In en, this message translates to:
  /// **'Appointment Overview'**
  String get appointmentOverview;

  /// No description provided for @contactButton.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactButton;

  /// No description provided for @registerToTakeOver.
  ///
  /// In en, this message translates to:
  /// **'Register to Take Over'**
  String get registerToTakeOver;

  /// No description provided for @requestPending.
  ///
  /// In en, this message translates to:
  /// **'Request Pending'**
  String get requestPending;

  /// No description provided for @registerTakeoverContent.
  ///
  /// In en, this message translates to:
  /// **'Send a coverage request to {doctorName} for \"{appointmentTitle}\".'**
  String registerTakeoverContent(String doctorName, String appointmentTitle);

  /// No description provided for @handoffNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Handoff Note (Optional)'**
  String get handoffNoteLabel;

  /// No description provided for @handoffNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Share relevant experience, EHR readiness, or arrival time...'**
  String get handoffNoteHint;

  /// No description provided for @submitRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit Request'**
  String get submitRequest;

  /// No description provided for @requestSentMessage.
  ///
  /// In en, this message translates to:
  /// **'Request sent to {doctorName}! You will be notified upon confirmation.'**
  String requestSentMessage(String doctorName);

  /// No description provided for @confirmSelectedDoctorTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Selected Doctor?'**
  String get confirmSelectedDoctorTitle;

  /// No description provided for @confirmSelectedDoctorContent.
  ///
  /// In en, this message translates to:
  /// **'Confirm {doctorName} to take over \"{appointmentTitle}\"?\n\nBoth doctors will immediately receive confirmation notifications.'**
  String confirmSelectedDoctorContent(
      String doctorName, String appointmentTitle);

  /// No description provided for @confirmDoctorButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm Doctor'**
  String get confirmDoctorButton;

  /// No description provided for @transferConfirmedMessage.
  ///
  /// In en, this message translates to:
  /// **'Transfer confirmed! Both doctors have received confirmation.'**
  String get transferConfirmedMessage;

  /// No description provided for @messageDoctorTooltip.
  ///
  /// In en, this message translates to:
  /// **'Message Doctor'**
  String get messageDoctorTooltip;

  /// No description provided for @declineButton.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get declineButton;

  /// No description provided for @stepClinical.
  ///
  /// In en, this message translates to:
  /// **'Clinical'**
  String get stepClinical;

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

  /// No description provided for @validationTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter an appointment title.'**
  String get validationTitleRequired;

  /// No description provided for @validationDescriptionMin.
  ///
  /// In en, this message translates to:
  /// **'Please provide a brief clinical description (at least 10 characters).'**
  String get validationDescriptionMin;

  /// No description provided for @validationEndTimeAfterStart.
  ///
  /// In en, this message translates to:
  /// **'End time must be later than start time.'**
  String get validationEndTimeAfterStart;

  /// No description provided for @validationLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the clinic or hospital name.'**
  String get validationLocationRequired;

  /// No description provided for @publishDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Publish Shared Appointment?'**
  String get publishDialogTitle;

  /// No description provided for @publishDialogContent.
  ///
  /// In en, this message translates to:
  /// **'Your {specialty} shift at {location} on {date} will be visible to verified doctors.'**
  String publishDialogContent(String specialty, String location, String date);

  /// No description provided for @reviewAgain.
  ///
  /// In en, this message translates to:
  /// **'Review Again'**
  String get reviewAgain;

  /// No description provided for @publishNow.
  ///
  /// In en, this message translates to:
  /// **'Publish Now'**
  String get publishNow;

  /// No description provided for @publishedSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointment Published!'**
  String get publishedSuccessTitle;

  /// No description provided for @publishedSuccessContent.
  ///
  /// In en, this message translates to:
  /// **'Verified doctors matching your specialty can now discover this case and submit coverage requests.'**
  String get publishedSuccessContent;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @viewAppointment.
  ///
  /// In en, this message translates to:
  /// **'View Appointment'**
  String get viewAppointment;

  /// No description provided for @backButton.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backButton;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @publishingButton.
  ///
  /// In en, this message translates to:
  /// **'Publishing...'**
  String get publishingButton;

  /// No description provided for @publishAppointmentButton.
  ///
  /// In en, this message translates to:
  /// **'Publish Appointment'**
  String get publishAppointmentButton;

  /// No description provided for @medicalSpecialtyTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical Specialty'**
  String get medicalSpecialtyTitle;

  /// No description provided for @medicalSpecialtySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select the clinical specialty required for this block.'**
  String get medicalSpecialtySubtitle;

  /// No description provided for @appointmentDetailsSection.
  ///
  /// In en, this message translates to:
  /// **'Appointment Details'**
  String get appointmentDetailsSection;

  /// No description provided for @appointmentTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Appointment Title'**
  String get appointmentTitleLabel;

  /// No description provided for @appointmentTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Morning Cardiology Follow-Up Clinic'**
  String get appointmentTitleHint;

  /// No description provided for @clinicalDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Clinical Description'**
  String get clinicalDescriptionLabel;

  /// No description provided for @clinicalDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Summarize patient profile, case complexity, and EHR prep...'**
  String get clinicalDescriptionHint;

  /// No description provided for @estimatedPatients.
  ///
  /// In en, this message translates to:
  /// **'Estimated Patients: {count}'**
  String estimatedPatients(int count);

  /// No description provided for @markAsUrgent.
  ///
  /// In en, this message translates to:
  /// **'Mark as Urgent Coverage'**
  String get markAsUrgent;

  /// No description provided for @markAsUrgentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Highlight for faster peer response'**
  String get markAsUrgentSubtitle;

  /// No description provided for @requiredQualificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose credentials expected from the covering doctor.'**
  String get requiredQualificationsSubtitle;

  /// No description provided for @addCustomQualificationHint.
  ///
  /// In en, this message translates to:
  /// **'Add custom qualification...'**
  String get addCustomQualificationHint;

  /// No description provided for @addTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addTooltip;

  /// No description provided for @dateAndTimeWindow.
  ///
  /// In en, this message translates to:
  /// **'Date & Time Window'**
  String get dateAndTimeWindow;

  /// No description provided for @appointmentDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Appointment Date'**
  String get appointmentDateLabel;

  /// No description provided for @startTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get startTimeLabel;

  /// No description provided for @endTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'End Time'**
  String get endTimeLabel;

  /// No description provided for @clinicOrHospitalLocation.
  ///
  /// In en, this message translates to:
  /// **'Clinic or Hospital Location'**
  String get clinicOrHospitalLocation;

  /// No description provided for @hospitalClinicNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Hospital / Clinic Name'**
  String get hospitalClinicNameLabel;

  /// No description provided for @hospitalClinicNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., University Medical Center — Wing B'**
  String get hospitalClinicNameHint;

  /// No description provided for @streetAddressOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Street Address (Optional)'**
  String get streetAddressOptionalLabel;

  /// No description provided for @streetAddressHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 215 Hong Bang, District 5'**
  String get streetAddressHint;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @compensationAndNotes.
  ///
  /// In en, this message translates to:
  /// **'Compensation & Notes'**
  String get compensationAndNotes;

  /// No description provided for @compensationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Leave compensation blank for mutual peer shift exchange.'**
  String get compensationSubtitle;

  /// No description provided for @compensationUsdLabel.
  ///
  /// In en, this message translates to:
  /// **'Compensation (USD)'**
  String get compensationUsdLabel;

  /// No description provided for @compensationUsdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 380'**
  String get compensationUsdHint;

  /// No description provided for @additionalNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Additional Handoff Notes (Optional)'**
  String get additionalNotesLabel;

  /// No description provided for @additionalNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Parking details, nurse support, dress code, EHR...'**
  String get additionalNotesHint;

  /// No description provided for @readyToPublishSummary.
  ///
  /// In en, this message translates to:
  /// **'Ready to Publish Summary'**
  String get readyToPublishSummary;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get summaryTitle;

  /// No description provided for @summarySpecialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty'**
  String get summarySpecialty;

  /// No description provided for @summarySchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get summarySchedule;

  /// No description provided for @summaryLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get summaryLocation;

  /// No description provided for @summaryPatients.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get summaryPatients;

  /// No description provided for @summaryCompensation.
  ///
  /// In en, this message translates to:
  /// **'Compensation'**
  String get summaryCompensation;

  /// No description provided for @summaryQualifications.
  ///
  /// In en, this message translates to:
  /// **'Qualifications'**
  String get summaryQualifications;

  /// No description provided for @messagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messagesTitle;

  /// No description provided for @searchMessagesHint.
  ///
  /// In en, this message translates to:
  /// **'Search doctors or appointments...'**
  String get searchMessagesHint;

  /// No description provided for @noConversationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No conversations found'**
  String get noConversationsTitle;

  /// No description provided for @noConversationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Contact any doctor from an appointment detail screen to coordinate handoff.'**
  String get noConversationsSubtitle;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @replyPrefix.
  ///
  /// In en, this message translates to:
  /// **'Re: {title}'**
  String replyPrefix(String title);

  /// No description provided for @startConversation.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation'**
  String get startConversation;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @conversationNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation not found'**
  String get conversationNotFoundTitle;

  /// No description provided for @conversationNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Return to Messages to open an active thread.'**
  String get conversationNotFoundSubtitle;

  /// No description provided for @chatComposerHint.
  ///
  /// In en, this message translates to:
  /// **'Write a clinical handoff message...'**
  String get chatComposerHint;

  /// No description provided for @sendTooltip.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendTooltip;

  /// No description provided for @doctorProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor Profile'**
  String get doctorProfileTitle;

  /// No description provided for @verifiedClinician.
  ///
  /// In en, this message translates to:
  /// **'Verified Clinician'**
  String get verifiedClinician;

  /// No description provided for @yearsShort.
  ///
  /// In en, this message translates to:
  /// **'{years} yrs'**
  String yearsShort(int years);

  /// No description provided for @experienceLabel.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experienceLabel;

  /// No description provided for @reviewsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} Reviews'**
  String reviewsCountLabel(int count);

  /// No description provided for @transfersLabel.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get transfersLabel;

  /// No description provided for @professionalCredentials.
  ///
  /// In en, this message translates to:
  /// **'Professional Credentials'**
  String get professionalCredentials;

  /// No description provided for @professionalCredentialsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verified medical licenses & board certifications'**
  String get professionalCredentialsSubtitle;

  /// No description provided for @peerReviewsRatings.
  ///
  /// In en, this message translates to:
  /// **'Peer Reviews & Ratings'**
  String get peerReviewsRatings;

  /// No description provided for @ratedAcrossHandoffs.
  ///
  /// In en, this message translates to:
  /// **'Rated {rating}/5.0 across {count} handoffs'**
  String ratedAcrossHandoffs(String rating, int count);

  /// No description provided for @appointmentHistory.
  ///
  /// In en, this message translates to:
  /// **'Appointment History'**
  String get appointmentHistory;

  /// No description provided for @appointmentHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recently completed shared & covered shifts'**
  String get appointmentHistorySubtitle;

  /// No description provided for @fullSchedule.
  ///
  /// In en, this message translates to:
  /// **'Full Schedule'**
  String get fullSchedule;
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
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
