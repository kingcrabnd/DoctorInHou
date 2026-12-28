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
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'ban@example.com';

  @override
  String get passwordLabel => 'Mật khẩu';

  @override
  String get passwordHint => 'Nhập mật khẩu của bạn';

  @override
  String get signIn => 'Đăng nhập';

  @override
  String get signOut => 'Đăng xuất';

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
  String get navSettings => 'Cài đặt';

  @override
  String get homeTitle => 'Tổng quan';

  @override
  String homeGreeting(String name) {
    return 'Xin chào, $name';
  }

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
}
