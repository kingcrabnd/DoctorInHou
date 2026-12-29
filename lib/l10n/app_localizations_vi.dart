// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'DoctorInHou';

  @override
  String get loginTitle => 'Chào mừng trở lại';

  @override
  String get loginSubtitle => 'Đăng nhập để tiếp tục sử dụng ứng dụng';

  @override
  String get loginTagline =>
      'Nền tảng chia sẻ và chuyển giao ca khám đáng tin cậy dành cho bác sĩ.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'ban@example.com';

  @override
  String get usernameOrEmailLabel => 'Tên đăng nhập hoặc Email';

  @override
  String get usernameOrEmailHint => 'Nhập tên đăng nhập hoặc email';

  @override
  String get usernameRequired => 'Vui lòng nhập tên đăng nhập hoặc email';

  @override
  String get passwordLabel => 'Mật khẩu';

  @override
  String get passwordHint => 'Nhập mật khẩu của bạn';

  @override
  String get signIn => 'Đăng nhập';

  @override
  String get signInWithKeycloak => 'Đăng nhập qua Keycloak';

  @override
  String get keycloakAuthSubtitle =>
      'Xác thực an toàn bằng tài khoản bác sĩ Keycloak (OAuth 2.0 + PKCE).';

  @override
  String get signOut => 'Đăng xuất';

  @override
  String get continueAsDemoDoctor => 'Tiếp tục với BS. Nguyễn (Demo)';

  @override
  String get demoHint =>
      'Chế độ Demo: nhập email hợp lệ và mật khẩu từ 6 ký tự trở lên';

  @override
  String get emailRequired => 'Vui lòng nhập email';

  @override
  String get emailInvalid => 'Địa chỉ email không hợp lệ';

  @override
  String get passwordRequired => 'Vui lòng nhập mật khẩu';

  @override
  String get passwordTooShort => 'Mật khẩu phải có ít nhất 6 ký tự';

  @override
  String get navHome => 'Trang chủ';

  @override
  String get navExplore => 'Khám phá';

  @override
  String get navSchedule => 'Lịch trực';

  @override
  String get navMessages => 'Tin nhắn';

  @override
  String get navProfile => 'Hồ sơ';

  @override
  String get navSettings => 'Cài đặt';

  @override
  String get shareShift => 'Chia sẻ ca';

  @override
  String get homeTitle => 'Tổng quan';

  @override
  String homeGreeting(String name) {
    return 'Xin chào, $name';
  }

  @override
  String get greetingMorning => 'Chào buổi sáng';

  @override
  String get greetingAfternoon => 'Chào buổi chiều';

  @override
  String get greetingEvening => 'Chào buổi tối';

  @override
  String get detailTitle => 'Chi tiết';

  @override
  String get emptyTitle => 'Chưa có dữ liệu';

  @override
  String get emptySubtitle => 'Kéo xuống để làm mới hoặc quay lại sau.';

  @override
  String get errorGeneric => 'Đã có lỗi xảy ra. Vui lòng thử lại.';

  @override
  String get retry => 'Thử lại';

  @override
  String get cancel => 'Huỷ';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get appearanceSection => 'Giao diện';

  @override
  String get themeSystem => 'Hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get languageSection => 'Ngôn ngữ';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageEnglish => 'English';

  @override
  String get environmentLabel => 'Môi trường';

  @override
  String get accountSection => 'Tài khoản';

  @override
  String get specialtyCardiology => 'Tim mạch';

  @override
  String get specialtyInternalMedicine => 'Nội tổng quát';

  @override
  String get specialtyPediatrics => 'Nhi khoa';

  @override
  String get specialtyDermatology => 'Da liễu';

  @override
  String get specialtyOrthopedics => 'Chấn thương chỉnh hình';

  @override
  String get specialtyNeurology => 'Thần kinh';

  @override
  String get specialtyFamilyMedicine => 'Y học gia đình';

  @override
  String get specialtyEmergency => 'Cấp cứu';

  @override
  String get statusOpen => 'Đang mở';

  @override
  String get statusPendingReview => 'Chờ duyệt';

  @override
  String get statusConfirmed => 'Đã xác nhận';

  @override
  String get statusCompleted => 'Hoàn thành';

  @override
  String get statusCancelled => 'Đã huỷ';

  @override
  String get urgentBadge => 'Khẩn cấp';

  @override
  String get peerExchange => 'Đổi ca ngang hàng';

  @override
  String patientsCount(int count) {
    return '$count bệnh nhân';
  }

  @override
  String get notificationsTitle => 'Thông báo';

  @override
  String get markAllRead => 'Đọc tất cả';

  @override
  String get allNotificationsMarkedRead =>
      'Đã đánh dấu tất cả thông báo là đã đọc.';

  @override
  String get allCaughtUpTitle => 'Bạn đã xem hết thông báo';

  @override
  String get allCaughtUpSubtitle =>
      'Yêu cầu nhận ca và xác nhận chuyển giao sẽ hiển thị tại đây.';

  @override
  String get bannerNeedCoverageTitle => 'Cần bác sĩ hỗ trợ trực thay?';

  @override
  String get bannerNeedCoverageSubtitle =>
      'Chia sẻ lịch khám với đồng nghiệp đã xác minh chỉ trong vài phút.';

  @override
  String get shareAnAppointment => 'Chia sẻ lịch khám';

  @override
  String get todaysOverview => 'Tổng quan hôm nay';

  @override
  String get metricToday => 'Hôm nay';

  @override
  String get metricRequests => 'Yêu cầu';

  @override
  String get metricOpenCases => 'Ca đang mở';

  @override
  String get pendingRequestsTitle => 'Yêu cầu nhận ca đang chờ';

  @override
  String get pendingRequestsSubtitle =>
      'Xem xét bác sĩ đã xác minh sẵn sàng trực thay bạn';

  @override
  String get upcomingAppointmentsTitle => 'Lịch khám sắp tới';

  @override
  String get seeAll => 'Xem tất cả';

  @override
  String get noUpcomingTitle => 'Chưa có lịch khám sắp tới';

  @override
  String get noUpcomingSubtitle =>
      'Các ca đã nhận hoặc đã chia sẻ sẽ hiển thị tại đây.';

  @override
  String get sharedByYou => 'Bạn đã chia sẻ';

  @override
  String get coveringShift => 'Ca trực thay';

  @override
  String get recentlySharedTitle => 'Ca khám chia sẻ gần đây';

  @override
  String get recentlySharedSubtitle =>
      'Các ca phù hợp đang mở trong mạng lưới của bạn';

  @override
  String get noOpenCasesTitle => 'Hiện chưa có ca nào đang mở';

  @override
  String get noOpenCasesSubtitle => 'Kéo xuống để làm mới các ca mới đăng.';

  @override
  String get actionNeeded => 'Cần xử lý';

  @override
  String forAppointment(String title) {
    return 'Cho ca: $title';
  }

  @override
  String yearsExpShort(int years) {
    return '$years năm KN';
  }

  @override
  String get reviewButton => 'Xem xét';

  @override
  String get confirmButton => 'Xác nhận';

  @override
  String get confirmCoveringDoctorTitle => 'Xác nhận bác sĩ trực thay?';

  @override
  String confirmCoveringDoctorContent(
      String doctorName, String appointmentTitle) {
    return 'Giao cho $doctorName phụ trách \"$appointmentTitle\"?\n\nCả hai bác sĩ sẽ nhận được thông báo xác nhận ngay lập tức.';
  }

  @override
  String get confirmTransfer => 'Xác nhận chuyển giao';

  @override
  String confirmedDoctorNotified(String doctorName) {
    return 'Đã xác nhận! $doctorName đã nhận được thông báo.';
  }

  @override
  String get exploreCasesTitle => 'Khám phá ca khám';

  @override
  String get filterByLocation => 'Lọc theo khu vực';

  @override
  String get allLocations => 'Tất cả khu vực';

  @override
  String get searchExploreHint => 'Tìm chuyên khoa, bệnh viện hoặc bác sĩ...';

  @override
  String get anyDate => 'Mọi ngày';

  @override
  String get resetFilters => 'Đặt lại';

  @override
  String get allSpecialties => 'Tất cả chuyên khoa';

  @override
  String casesAvailable(int count) {
    return '$count ca đang mở';
  }

  @override
  String get noMatchingAppointmentsTitle => 'Không tìm thấy ca phù hợp';

  @override
  String get noMatchingAppointmentsSubtitle =>
      'Hãy thử mở rộng bộ lọc chuyên khoa, ngày hoặc khu vực.';

  @override
  String get clearAllFilters => 'Xoá tất cả bộ lọc';

  @override
  String get myScheduleTitle => 'Lịch của tôi';

  @override
  String get allDates => 'Tất cả ngày';

  @override
  String get tabUpcoming => 'Sắp tới';

  @override
  String get tabSharedByMe => 'Tôi chia sẻ';

  @override
  String get tabAccepted => 'Đã nhận';

  @override
  String get tabPending => 'Đang chờ';

  @override
  String get tabCompleted => 'Hoàn thành';

  @override
  String showingDate(String date) {
    return 'Đang lọc ngày $date';
  }

  @override
  String noShiftsInTabTitle(String tabLabel) {
    return 'Chưa có ca $tabLabel';
  }

  @override
  String get noShiftsForDateSubtitle =>
      'Không có lịch khám nào vào ngày này ở mục đang chọn.';

  @override
  String get noShiftsEmptySubtitle =>
      'Chia sẻ ca khám hoặc khám phá các ca đang mở để bổ sung lịch của bạn.';

  @override
  String get showAllDates => 'Hiện tất cả ngày';

  @override
  String get acceptedCoverage => 'Đã nhận trực thay';

  @override
  String get requestedByYou => 'Bạn đã đăng ký';

  @override
  String get previousMonth => 'Tháng trước';

  @override
  String get nextMonth => 'Tháng sau';

  @override
  String get weekdayMon => 'T2';

  @override
  String get weekdayTue => 'T3';

  @override
  String get weekdayWed => 'T4';

  @override
  String get weekdayThu => 'T5';

  @override
  String get weekdayFri => 'T6';

  @override
  String get weekdaySat => 'T7';

  @override
  String get weekdaySun => 'CN';

  @override
  String get appointmentDetailsTitle => 'Chi tiết lịch khám';

  @override
  String get appointmentNotFoundTitle => 'Không tìm thấy lịch khám';

  @override
  String get appointmentNotFoundSubtitle =>
      'Ca khám này có thể đã bị xoá hoặc lưu trữ.';

  @override
  String get compensationLabel => 'Thù lao';

  @override
  String get patientLoadLabel => 'Số bệnh nhân';

  @override
  String get youConfirmedCoverage => 'Bạn đã được xác nhận trực thay ca này';

  @override
  String get coverageConfirmed => 'Đã xác nhận trực thay';

  @override
  String coveringDoctorLabel(String doctorName) {
    return 'Bác sĩ trực thay: $doctorName';
  }

  @override
  String get messageCoveringDoctor => 'Nhắn tin bác sĩ trực thay';

  @override
  String incomingRequestsCount(int count) {
    return 'Yêu cầu nhận ca ($count)';
  }

  @override
  String get requestDeclined => 'Đã từ chối yêu cầu.';

  @override
  String get locationAndSchedule => 'Địa điểm & Thời gian';

  @override
  String get originalDoctor => 'Bác sĩ chia sẻ';

  @override
  String get youBadge => 'Bạn';

  @override
  String reviewsAndExp(String rating, int reviewCount, int years) {
    return '$rating ($reviewCount đánh giá) • $years năm KN';
  }

  @override
  String get requiredQualifications => 'Yêu cầu chuyên môn';

  @override
  String get appointmentOverview => 'Mô tả ca khám';

  @override
  String get contactButton => 'Liên hệ';

  @override
  String get registerToTakeOver => 'Đăng ký nhận ca';

  @override
  String get requestPending => 'Đang chờ duyệt';

  @override
  String registerTakeoverContent(String doctorName, String appointmentTitle) {
    return 'Gửi yêu cầu nhận ca tới $doctorName cho \"$appointmentTitle\".';
  }

  @override
  String get handoffNoteLabel => 'Ghi chú bàn giao (Tuỳ chọn)';

  @override
  String get handoffNoteHint =>
      'Chia sẻ kinh nghiệm liên quan, hồ sơ bệnh án điện tử hoặc giờ có mặt...';

  @override
  String get submitRequest => 'Gửi yêu cầu';

  @override
  String requestSentMessage(String doctorName) {
    return 'Đã gửi yêu cầu tới $doctorName! Bạn sẽ nhận thông báo khi được xác nhận.';
  }

  @override
  String get confirmSelectedDoctorTitle => 'Xác nhận bác sĩ được chọn?';

  @override
  String confirmSelectedDoctorContent(
      String doctorName, String appointmentTitle) {
    return 'Xác nhận $doctorName tiếp nhận \"$appointmentTitle\"?\n\nCả hai bác sĩ sẽ nhận được thông báo xác nhận ngay lập tức.';
  }

  @override
  String get confirmDoctorButton => 'Xác nhận bác sĩ';

  @override
  String get transferConfirmedMessage =>
      'Đã xác nhận chuyển giao! Cả hai bác sĩ đã nhận thông báo.';

  @override
  String get messageDoctorTooltip => 'Nhắn tin bác sĩ';

  @override
  String get declineButton => 'Từ chối';

  @override
  String get stepClinical => 'Chuyên môn';

  @override
  String get stepSchedule => 'Lịch & Nơi khám';

  @override
  String get stepReview => 'Xem lại';

  @override
  String get validationTitleRequired => 'Vui lòng nhập tiêu đề lịch khám.';

  @override
  String get validationDescriptionMin =>
      'Vui lòng nhập mô tả chuyên môn ngắn gọn (tối thiểu 10 ký tự).';

  @override
  String get validationEndTimeAfterStart =>
      'Giờ kết thúc phải muộn hơn giờ bắt đầu.';

  @override
  String get validationLocationRequired =>
      'Vui lòng nhập tên phòng khám hoặc bệnh viện.';

  @override
  String get publishDialogTitle => 'Đăng chia sẻ lịch khám?';

  @override
  String publishDialogContent(String specialty, String location, String date) {
    return 'Ca $specialty tại $location vào ngày $date sẽ hiển thị với các bác sĩ đã xác minh.';
  }

  @override
  String get reviewAgain => 'Kiểm tra lại';

  @override
  String get publishNow => 'Đăng ngay';

  @override
  String get publishedSuccessTitle => 'Đã đăng lịch khám!';

  @override
  String get publishedSuccessContent =>
      'Các bác sĩ đã xác minh cùng chuyên khoa hiện có thể tìm thấy ca này và gửi yêu cầu nhận ca.';

  @override
  String get backToHome => 'Về trang chủ';

  @override
  String get viewAppointment => 'Xem lịch khám';

  @override
  String get backButton => 'Quay lại';

  @override
  String get continueButton => 'Tiếp tục';

  @override
  String get publishingButton => 'Đang đăng...';

  @override
  String get publishAppointmentButton => 'Đăng lịch khám';

  @override
  String get medicalSpecialtyTitle => 'Chuyên khoa';

  @override
  String get medicalSpecialtySubtitle =>
      'Chọn chuyên khoa phù hợp cho ca khám này.';

  @override
  String get appointmentDetailsSection => 'Thông tin ca khám';

  @override
  String get appointmentTitleLabel => 'Tiêu đề ca khám';

  @override
  String get appointmentTitleHint =>
      'VD: Phòng khám tái khám Tim mạch buổi sáng';

  @override
  String get clinicalDescriptionLabel => 'Mô tả chuyên môn';

  @override
  String get clinicalDescriptionHint =>
      'Tóm tắt tình trạng bệnh nhân, mức độ ca và chuẩn bị bệnh án...';

  @override
  String estimatedPatients(int count) {
    return 'Số bệnh nhân dự kiến: $count';
  }

  @override
  String get markAsUrgent => 'Đánh dấu cần gấp';

  @override
  String get markAsUrgentSubtitle =>
      'Làm nổi bật để đồng nghiệp phản hồi nhanh hơn';

  @override
  String get requiredQualificationsSubtitle =>
      'Chọn chứng chỉ mong muốn từ bác sĩ trực thay.';

  @override
  String get addCustomQualificationHint => 'Thêm yêu cầu khác...';

  @override
  String get addTooltip => 'Thêm';

  @override
  String get dateAndTimeWindow => 'Ngày & Khung giờ';

  @override
  String get appointmentDateLabel => 'Ngày khám';

  @override
  String get startTimeLabel => 'Giờ bắt đầu';

  @override
  String get endTimeLabel => 'Giờ kết thúc';

  @override
  String get clinicOrHospitalLocation => 'Phòng khám hoặc Bệnh viện';

  @override
  String get hospitalClinicNameLabel => 'Tên Bệnh viện / Phòng khám';

  @override
  String get hospitalClinicNameHint => 'VD: Bệnh viện Đại học Y Dược — Khu B';

  @override
  String get streetAddressOptionalLabel => 'Địa chỉ (Tuỳ chọn)';

  @override
  String get streetAddressHint => 'VD: 215 Hồng Bàng, Quận 5';

  @override
  String get cityLabel => 'Thành phố';

  @override
  String get compensationAndNotes => 'Thù lao & Ghi chú';

  @override
  String get compensationSubtitle =>
      'Để trống thù lao nếu muốn đổi ca ngang hàng với đồng nghiệp.';

  @override
  String get compensationUsdLabel => 'Thù lao (USD)';

  @override
  String get compensationUsdHint => 'VD: 380';

  @override
  String get additionalNotesLabel => 'Ghi chú bàn giao thêm (Tuỳ chọn)';

  @override
  String get additionalNotesHint =>
      'Chỗ gửi xe, điều dưỡng hỗ trợ, trang phục, hệ thống EHR...';

  @override
  String get readyToPublishSummary => 'Tóm tắt trước khi đăng';

  @override
  String get summaryTitle => 'Tiêu đề';

  @override
  String get summarySpecialty => 'Chuyên khoa';

  @override
  String get summarySchedule => 'Thời gian';

  @override
  String get summaryLocation => 'Địa điểm';

  @override
  String get summaryPatients => 'Bệnh nhân';

  @override
  String get summaryCompensation => 'Thù lao';

  @override
  String get summaryQualifications => 'Yêu cầu';

  @override
  String get messagesTitle => 'Tin nhắn';

  @override
  String get searchMessagesHint => 'Tìm bác sĩ hoặc lịch khám...';

  @override
  String get noConversationsTitle => 'Chưa có cuộc trò chuyện';

  @override
  String get noConversationsSubtitle =>
      'Liên hệ với bác sĩ từ trang chi tiết ca khám để trao đổi bàn giao.';

  @override
  String get justNow => 'Vừa xong';

  @override
  String get yesterday => 'Hôm qua';

  @override
  String replyPrefix(String title) {
    return 'Về ca: $title';
  }

  @override
  String get startConversation => 'Bắt đầu trò chuyện';

  @override
  String get chatTitle => 'Trò chuyện';

  @override
  String get conversationNotFoundTitle => 'Không tìm thấy cuộc trò chuyện';

  @override
  String get conversationNotFoundSubtitle =>
      'Quay lại mục Tin nhắn để mở hội thoại khác.';

  @override
  String get chatComposerHint => 'Nhập tin nhắn bàn giao chuyên môn...';

  @override
  String get sendTooltip => 'Gửi';

  @override
  String get doctorProfileTitle => 'Hồ sơ bác sĩ';

  @override
  String get verifiedClinician => 'Bác sĩ đã xác minh';

  @override
  String yearsShort(int years) {
    return '$years năm';
  }

  @override
  String get experienceLabel => 'Kinh nghiệm';

  @override
  String reviewsCountLabel(int count) {
    return '$count đánh giá';
  }

  @override
  String get transfersLabel => 'Ca chuyển giao';

  @override
  String get professionalCredentials => 'Chứng chỉ hành nghề';

  @override
  String get professionalCredentialsSubtitle =>
      'Giấy phép y khoa & chứng nhận chuyên khoa đã xác minh';

  @override
  String get peerReviewsRatings => 'Đánh giá từ đồng nghiệp';

  @override
  String ratedAcrossHandoffs(String rating, int count) {
    return 'Đạt $rating/5.0 qua $count lần bàn giao';
  }

  @override
  String get appointmentHistory => 'Lịch sử ca khám';

  @override
  String get appointmentHistorySubtitle =>
      'Các ca chia sẻ và trực thay đã hoàn thành gần đây';

  @override
  String get fullSchedule => 'Xem toàn bộ lịch';
}
