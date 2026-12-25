# DoctorInHou — Flutter Base Architecture

Base project Flutter theo hướng **best practice** cho ứng dụng mobile production:
- **Kiến trúc**: Feature-first + **MVVM** (`views` / `viewmodels` / `repositories` / `models`)
- **State Management**: **Riverpod** (`flutter_riverpod`)
- **Navigation**: **GoRouter** (`StatefulShellRoute.indexedStack` + Auth Guard)
- **Networking**: **Dio** (`AuthInterceptor` auto-refresh 401, `LoggingInterceptor`, `ErrorInterceptor`) + `Result<T>` & `AppException`
- **Storage**: `SharedPreferences` (cấu hình) + `FlutterSecureStorage` (token mã hoá)
- **Multi-Environment / Flavors**: `dev`, `staging`, `prod` qua `--dart-define-from-file`
- **i18n & Theme**: Đa ngôn ngữ (`vi` / `en`) + Material 3 Light / Dark / System Theme
- **Quality**: Strict `analysis_options.yaml`, Unit & Widget Tests mẫu, GitHub Actions CI

---

## 1. Cấu trúc thư mục

```text
DoctorInHou/
├── .editorconfig                   # Chuẩn format chung cho IDE (VS Code / IntelliJ / Android Studio)
├── .gitattributes                  # Chuẩn hoá line-ending (LF/CRLF) & binary files
├── .gitignore                      # Danh sách file bỏ qua khỏi Git (secrets, build, IDE)
├── .github/
│   ├── workflows/ci.yml            # CI: format, analyze, test
│   ├── dependabot.yml              # Tự động kiểm tra cập nhật pub & GitHub Actions
│   ├── PULL_REQUEST_TEMPLATE.md    # Mẫu Pull Request
│   └── ISSUE_TEMPLATE/             # Mẫu báo lỗi & đề xuất tính năng
├── .vscode/
│   ├── launch.json                 # Cấu hình chạy nhanh Dev / Staging / Prod
│   ├── settings.json               # Format on save, organize imports, Dart rules
│   └── extensions.json             # Danh sách extension khuyến nghị
├── devtools_options.yaml           # Cấu hình Flutter DevTools
├── android/                        # Cấu hình Android Gradle, flavor (dev/staging/prod), ProGuard, signing template
├── ios/                            # Cấu hình iOS cơ bản
├── env/
│   ├── dev.json                    # Biến môi trường Dev (bật mock data mặc định)
│   ├── staging.json                # Biến môi trường Staging
│   └── prod.example.json           # Template Production (copy -> env/prod.json)
├── lib/
│   ├── main.dart                   # Entrypoint mặc định
│   ├── main_dev.dart               # Entrypoint Dev
│   ├── main_staging.dart           # Entrypoint Staging
│   ├── main_prod.dart              # Entrypoint Production
│   ├── app/
│   │   ├── app.dart                # Root MaterialApp.router
│   │   └── bootstrap.dart          # Khởi tạo app, global error handling, ProviderScope
│   ├── core/
│   │   ├── config/                 # AppConfig, Env, AppEnvironment
│   │   ├── constants/              # ApiEndpoints, AppConstants, StorageKeys
│   │   ├── error/                  # AppException, ErrorHandler, Result<T>
│   │   ├── l10n/                   # LocaleController (persist vi/en)
│   │   ├── logging/                # AppLogger (tự tắt log ở release)
│   │   ├── network/                # DioClient + Interceptors (Auth/Log/Error)
│   │   ├── router/                 # GoRouter + Auth redirect + RoutePaths
│   │   ├── storage/                # LocalStorageService & SecureStorageService
│   │   ├── theme/                  # AppColors, AppSpacing, AppTypography, AppTheme, ThemeController
│   │   ├── utils/                  # Extensions & Form Validators
│   │   └── widgets/                # AppButton, AppTextField, AppScaffold, AsyncValueWidget, ErrorView, EmptyStateView
│   ├── l10n/                       # ARB files (app_en.arb, app_vi.arb) & AppLocalizations
│   └── features/
│       ├── auth/                   # models, repositories, viewmodels, views
│       ├── home/                   # models, repositories, viewmodels, views
│       └── settings/               # views (Theme, Language, Environment, Logout)
└── test/                           # Unit tests & Widget tests
```

---

## 2. Khởi chạy dự án (Setup lần đầu)

Yêu cầu: **Flutter SDK >= 3.27.0** (Dart >= 3.6.0).

```bash
# 1. Sinh phần native runner còn thiếu cho Android/iOS (giữ nguyên file cấu hình đã có)
flutter create . --platforms=android,ios --org com.doctorinhou

# 2. Cài đặt packages
flutter pub get

# 3. (Tuỳ chọn) Sinh lại file đa ngôn ngữ khi chỉnh sửa file .arb
flutter gen-l10n
```

---

## 3. Chạy ứng dụng theo từng môi trường (Flavors)

### Development (có sẵn Mock Data để test ngay)
```bash
flutter run -t lib/main_dev.dart --flavor dev --dart-define-from-file=env/dev.json
```

### Staging
```bash
flutter run -t lib/main_staging.dart --flavor staging --dart-define-from-file=env/staging.json
```

### Production
```bash
# Tạo file env/prod.json từ template (không commit env/prod.json lên Git)
cp env/prod.example.json env/prod.json

flutter build appbundle -t lib/main_prod.dart --flavor prod --dart-define-from-file=env/prod.json
```

---

## 4. Kiểm tra chất lượng code & Test

```bash
# Kiểm tra format
dart format --output=none --set-exit-if-changed lib test

# Static analysis theo bộ lint chuẩn
flutter analyze --fatal-infos

# Chạy toàn bộ unit & widget tests
flutter test --coverage
```

---

## 5. Hướng dẫn thêm một Feature mới (MVVM)

Tạo thư mục `lib/features/<ten_feature>/` gồm 4 lớp:

1. `models/` — Immutable data classes (`fromJson`, `toJson`, `copyWith`).
2. `repositories/` — Định nghĩa `abstract interface class` + implementation dùng `Dio`, trả về `Future<Result<T>>`.
3. `viewmodels/` — `Notifier` hoặc `AsyncNotifier` của Riverpod, gọi Repository và quản lý UI state.
4. `views/` — `ConsumerWidget` / `ConsumerStatefulWidget`, chỉ render UI và lắng nghe ViewModel (không gọi trực tiếp `Dio` hay xử lý business logic).
5. Đăng ký route mới trong `lib/core/router/route_paths.dart` và `lib/core/router/app_router.dart`.
