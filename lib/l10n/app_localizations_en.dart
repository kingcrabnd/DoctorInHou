// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DoctorInHou';

  @override
  String get loginTitle => 'Welcome Back';

  @override
  String get loginSubtitle => 'Sign in to continue to your workspace';

  @override
  String get loginTagline =>
      'Verified peer-to-peer medical shift sharing for clinicians.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get usernameOrEmailLabel => 'Username or Email';

  @override
  String get usernameOrEmailHint => 'Enter username or email';

  @override
  String get usernameRequired => 'Please enter your username or email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get signIn => 'Sign In';

  @override
  String get signInWithKeycloak => 'Sign in with Keycloak';

  @override
  String get keycloakAuthSubtitle =>
      'Sign in securely using your Keycloak clinician account (OAuth 2.0 + PKCE).';

  @override
  String get signOut => 'Sign Out';

  @override
  String get continueAsDemoDoctor => 'Continue as Dr. Nguyen (Demo)';

  @override
  String get demoHint => 'Demo mode: use any valid email and 6+ char password';

  @override
  String get emailRequired => 'Please enter your email';

  @override
  String get emailInvalid => 'Please enter a valid email address';

  @override
  String get passwordRequired => 'Please enter your password';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navMessages => 'Messages';

  @override
  String get navProfile => 'Profile';

  @override
  String get navSettings => 'Settings';

  @override
  String get shareShift => 'Share Shift';

  @override
  String get homeTitle => 'Overview';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get detailTitle => 'Details';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get emptySubtitle => 'Pull down to refresh or check back later.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageSection => 'Language';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageEnglish => 'English';

  @override
  String get environmentLabel => 'Environment';

  @override
  String get accountSection => 'Account';

  @override
  String get specialtyCardiology => 'Cardiology';

  @override
  String get specialtyInternalMedicine => 'Internal Medicine';

  @override
  String get specialtyPediatrics => 'Pediatrics';

  @override
  String get specialtyDermatology => 'Dermatology';

  @override
  String get specialtyOrthopedics => 'Orthopedics';

  @override
  String get specialtyNeurology => 'Neurology';

  @override
  String get specialtyFamilyMedicine => 'Family Medicine';

  @override
  String get specialtyEmergency => 'Emergency';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusPendingReview => 'Pending Review';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get urgentBadge => 'Urgent';

  @override
  String get peerExchange => 'Peer Exchange';

  @override
  String patientsCount(int count) {
    return '$count patients';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get allNotificationsMarkedRead => 'All notifications marked as read.';

  @override
  String get allCaughtUpTitle => 'All caught up';

  @override
  String get allCaughtUpSubtitle =>
      'Transfer requests and shift confirmations will appear here.';

  @override
  String get bannerNeedCoverageTitle => 'Need trusted shift coverage?';

  @override
  String get bannerNeedCoverageSubtitle =>
      'Share scheduled appointments with verified peers in minutes.';

  @override
  String get shareAnAppointment => 'Share an Appointment';

  @override
  String get todaysOverview => 'Today\'s Overview';

  @override
  String get metricToday => 'Today';

  @override
  String get metricRequests => 'Requests';

  @override
  String get metricOpenCases => 'Open Cases';

  @override
  String get pendingRequestsTitle => 'Pending Appointment Requests';

  @override
  String get pendingRequestsSubtitle =>
      'Review verified doctors ready to cover you';

  @override
  String get upcomingAppointmentsTitle => 'Upcoming Appointments';

  @override
  String get seeAll => 'See all';

  @override
  String get noUpcomingTitle => 'No upcoming appointments';

  @override
  String get noUpcomingSubtitle =>
      'Accepted or shared shifts will appear here.';

  @override
  String get sharedByYou => 'Shared by you';

  @override
  String get coveringShift => 'Covering shift';

  @override
  String get recentlySharedTitle => 'Recently Shared Cases';

  @override
  String get recentlySharedSubtitle =>
      'Qualified shifts available across your network';

  @override
  String get noOpenCasesTitle => 'No open cases right now';

  @override
  String get noOpenCasesSubtitle =>
      'Pull down to refresh for newly posted shifts.';

  @override
  String get actionNeeded => 'Action Needed';

  @override
  String forAppointment(String title) {
    return 'For: $title';
  }

  @override
  String yearsExpShort(int years) {
    return '${years}y exp';
  }

  @override
  String get reviewButton => 'Review';

  @override
  String get confirmButton => 'Confirm';

  @override
  String get confirmCoveringDoctorTitle => 'Confirm Covering Doctor?';

  @override
  String confirmCoveringDoctorContent(
      String doctorName, String appointmentTitle) {
    return 'Assign $doctorName to cover \"$appointmentTitle\"?\n\nBoth doctors will receive an instant confirmation notification.';
  }

  @override
  String get confirmTransfer => 'Confirm Transfer';

  @override
  String confirmedDoctorNotified(String doctorName) {
    return 'Confirmed! $doctorName has been notified.';
  }

  @override
  String get exploreCasesTitle => 'Explore Cases';

  @override
  String get filterByLocation => 'Filter by Location';

  @override
  String get allLocations => 'All Locations';

  @override
  String get searchExploreHint => 'Search specialty, hospital, or doctor...';

  @override
  String get anyDate => 'Any Date';

  @override
  String get resetFilters => 'Reset';

  @override
  String get allSpecialties => 'All Specialties';

  @override
  String casesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cases available',
      one: '1 case available',
    );
    return '$_temp0';
  }

  @override
  String get noMatchingAppointmentsTitle => 'No matching appointments';

  @override
  String get noMatchingAppointmentsSubtitle =>
      'Try broadening your specialty, date, or city filter.';

  @override
  String get clearAllFilters => 'Clear All Filters';

  @override
  String get myScheduleTitle => 'My Schedule';

  @override
  String get allDates => 'All Dates';

  @override
  String get tabUpcoming => 'Upcoming';

  @override
  String get tabSharedByMe => 'Shared by Me';

  @override
  String get tabAccepted => 'Accepted';

  @override
  String get tabPending => 'Pending';

  @override
  String get tabCompleted => 'Completed';

  @override
  String showingDate(String date) {
    return 'Showing $date';
  }

  @override
  String noShiftsInTabTitle(String tabLabel) {
    return 'No $tabLabel shifts';
  }

  @override
  String get noShiftsForDateSubtitle =>
      'No appointments match this date in the selected tab.';

  @override
  String get noShiftsEmptySubtitle =>
      'Share an appointment or explore open cases to fill your schedule.';

  @override
  String get showAllDates => 'Show All Dates';

  @override
  String get acceptedCoverage => 'Accepted coverage';

  @override
  String get requestedByYou => 'Requested by you';

  @override
  String get previousMonth => 'Previous Month';

  @override
  String get nextMonth => 'Next Month';

  @override
  String get weekdayMon => 'M';

  @override
  String get weekdayTue => 'T';

  @override
  String get weekdayWed => 'W';

  @override
  String get weekdayThu => 'T';

  @override
  String get weekdayFri => 'F';

  @override
  String get weekdaySat => 'S';

  @override
  String get weekdaySun => 'S';

  @override
  String get appointmentDetailsTitle => 'Appointment Details';

  @override
  String get appointmentNotFoundTitle => 'Appointment not found';

  @override
  String get appointmentNotFoundSubtitle =>
      'This shift may have been removed or archived.';

  @override
  String get compensationLabel => 'Compensation';

  @override
  String get patientLoadLabel => 'Patient Load';

  @override
  String get youConfirmedCoverage => 'You are confirmed to cover this shift';

  @override
  String get coverageConfirmed => 'Coverage Confirmed';

  @override
  String coveringDoctorLabel(String doctorName) {
    return 'Covering Doctor: $doctorName';
  }

  @override
  String get messageCoveringDoctor => 'Message Covering Doctor';

  @override
  String incomingRequestsCount(int count) {
    return 'Incoming Requests ($count)';
  }

  @override
  String get requestDeclined => 'Request declined.';

  @override
  String get locationAndSchedule => 'Location & Schedule';

  @override
  String get originalDoctor => 'Original Doctor';

  @override
  String get youBadge => 'You';

  @override
  String reviewsAndExp(String rating, int reviewCount, int years) {
    return '$rating ($reviewCount reviews) • $years yrs exp';
  }

  @override
  String get requiredQualifications => 'Required Qualifications';

  @override
  String get appointmentOverview => 'Appointment Overview';

  @override
  String get contactButton => 'Contact';

  @override
  String get registerToTakeOver => 'Register to Take Over';

  @override
  String get requestPending => 'Request Pending';

  @override
  String registerTakeoverContent(String doctorName, String appointmentTitle) {
    return 'Send a coverage request to $doctorName for \"$appointmentTitle\".';
  }

  @override
  String get handoffNoteLabel => 'Handoff Note (Optional)';

  @override
  String get handoffNoteHint =>
      'Share relevant experience, EHR readiness, or arrival time...';

  @override
  String get submitRequest => 'Submit Request';

  @override
  String requestSentMessage(String doctorName) {
    return 'Request sent to $doctorName! You will be notified upon confirmation.';
  }

  @override
  String get confirmSelectedDoctorTitle => 'Confirm Selected Doctor?';

  @override
  String confirmSelectedDoctorContent(
      String doctorName, String appointmentTitle) {
    return 'Confirm $doctorName to take over \"$appointmentTitle\"?\n\nBoth doctors will immediately receive confirmation notifications.';
  }

  @override
  String get confirmDoctorButton => 'Confirm Doctor';

  @override
  String get transferConfirmedMessage =>
      'Transfer confirmed! Both doctors have received confirmation.';

  @override
  String get messageDoctorTooltip => 'Message Doctor';

  @override
  String get declineButton => 'Decline';

  @override
  String get stepClinical => 'Clinical';

  @override
  String get stepSchedule => 'Schedule';

  @override
  String get stepReview => 'Review';

  @override
  String get validationTitleRequired => 'Please enter an appointment title.';

  @override
  String get validationDescriptionMin =>
      'Please provide a brief clinical description (at least 10 characters).';

  @override
  String get validationEndTimeAfterStart =>
      'End time must be later than start time.';

  @override
  String get validationLocationRequired =>
      'Please enter the clinic or hospital name.';

  @override
  String get publishDialogTitle => 'Publish Shared Appointment?';

  @override
  String publishDialogContent(String specialty, String location, String date) {
    return 'Your $specialty shift at $location on $date will be visible to verified doctors.';
  }

  @override
  String get reviewAgain => 'Review Again';

  @override
  String get publishNow => 'Publish Now';

  @override
  String get publishedSuccessTitle => 'Appointment Published!';

  @override
  String get publishedSuccessContent =>
      'Verified doctors matching your specialty can now discover this case and submit coverage requests.';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get viewAppointment => 'View Appointment';

  @override
  String get backButton => 'Back';

  @override
  String get continueButton => 'Continue';

  @override
  String get publishingButton => 'Publishing...';

  @override
  String get publishAppointmentButton => 'Publish Appointment';

  @override
  String get medicalSpecialtyTitle => 'Medical Specialty';

  @override
  String get medicalSpecialtySubtitle =>
      'Select the clinical specialty required for this block.';

  @override
  String get appointmentDetailsSection => 'Appointment Details';

  @override
  String get appointmentTitleLabel => 'Appointment Title';

  @override
  String get appointmentTitleHint =>
      'e.g., Morning Cardiology Follow-Up Clinic';

  @override
  String get clinicalDescriptionLabel => 'Clinical Description';

  @override
  String get clinicalDescriptionHint =>
      'Summarize patient profile, case complexity, and EHR prep...';

  @override
  String estimatedPatients(int count) {
    return 'Estimated Patients: $count';
  }

  @override
  String get markAsUrgent => 'Mark as Urgent Coverage';

  @override
  String get markAsUrgentSubtitle => 'Highlight for faster peer response';

  @override
  String get requiredQualificationsSubtitle =>
      'Choose credentials expected from the covering doctor.';

  @override
  String get addCustomQualificationHint => 'Add custom qualification...';

  @override
  String get addTooltip => 'Add';

  @override
  String get dateAndTimeWindow => 'Date & Time Window';

  @override
  String get appointmentDateLabel => 'Appointment Date';

  @override
  String get startTimeLabel => 'Start Time';

  @override
  String get endTimeLabel => 'End Time';

  @override
  String get clinicOrHospitalLocation => 'Clinic or Hospital Location';

  @override
  String get hospitalClinicNameLabel => 'Hospital / Clinic Name';

  @override
  String get hospitalClinicNameHint =>
      'e.g., University Medical Center — Wing B';

  @override
  String get streetAddressOptionalLabel => 'Street Address (Optional)';

  @override
  String get streetAddressHint => 'e.g., 215 Hong Bang, District 5';

  @override
  String get cityLabel => 'City';

  @override
  String get compensationAndNotes => 'Compensation & Notes';

  @override
  String get compensationSubtitle =>
      'Leave compensation blank for mutual peer shift exchange.';

  @override
  String get compensationUsdLabel => 'Compensation (USD)';

  @override
  String get compensationUsdHint => 'e.g., 380';

  @override
  String get additionalNotesLabel => 'Additional Handoff Notes (Optional)';

  @override
  String get additionalNotesHint =>
      'Parking details, nurse support, dress code, EHR...';

  @override
  String get readyToPublishSummary => 'Ready to Publish Summary';

  @override
  String get summaryTitle => 'Title';

  @override
  String get summarySpecialty => 'Specialty';

  @override
  String get summarySchedule => 'Schedule';

  @override
  String get summaryLocation => 'Location';

  @override
  String get summaryPatients => 'Patients';

  @override
  String get summaryCompensation => 'Compensation';

  @override
  String get summaryQualifications => 'Qualifications';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get searchMessagesHint => 'Search doctors or appointments...';

  @override
  String get noConversationsTitle => 'No conversations found';

  @override
  String get noConversationsSubtitle =>
      'Contact any doctor from an appointment detail screen to coordinate handoff.';

  @override
  String get justNow => 'Just now';

  @override
  String get yesterday => 'Yesterday';

  @override
  String replyPrefix(String title) {
    return 'Re: $title';
  }

  @override
  String get startConversation => 'Start a conversation';

  @override
  String get chatTitle => 'Chat';

  @override
  String get conversationNotFoundTitle => 'Conversation not found';

  @override
  String get conversationNotFoundSubtitle =>
      'Return to Messages to open an active thread.';

  @override
  String get chatComposerHint => 'Write a clinical handoff message...';

  @override
  String get sendTooltip => 'Send';

  @override
  String get doctorProfileTitle => 'Doctor Profile';

  @override
  String get verifiedClinician => 'Verified Clinician';

  @override
  String yearsShort(int years) {
    return '$years yrs';
  }

  @override
  String get experienceLabel => 'Experience';

  @override
  String reviewsCountLabel(int count) {
    return '$count Reviews';
  }

  @override
  String get transfersLabel => 'Transfers';

  @override
  String get professionalCredentials => 'Professional Credentials';

  @override
  String get professionalCredentialsSubtitle =>
      'Verified medical licenses & board certifications';

  @override
  String get peerReviewsRatings => 'Peer Reviews & Ratings';

  @override
  String ratedAcrossHandoffs(String rating, int count) {
    return 'Rated $rating/5.0 across $count handoffs';
  }

  @override
  String get appointmentHistory => 'Appointment History';

  @override
  String get appointmentHistorySubtitle =>
      'Recently completed shared & covered shifts';

  @override
  String get fullSchedule => 'Full Schedule';
}
