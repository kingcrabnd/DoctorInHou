import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/config/env.dart';

/// Immutable runtime configuration injected at app startup via `ProviderScope`.
@immutable
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.appName,
    required this.apiBaseUrl,
    required this.keycloakIssuerUrl,
    required this.keycloakClientId,
    required this.keycloakRedirectUri,
    required this.keycloakPostLogoutRedirectUri,
    required this.enableLogging,
    required this.useMockData,
    this.connectTimeout = const Duration(seconds: 20),
    this.receiveTimeout = const Duration(seconds: 20),
    this.sendTimeout = const Duration(seconds: 20),
  });

  factory AppConfig.fromEnvironment({AppEnvironment? environment}) {
    final resolvedEnv = environment ?? AppEnvironment.fromString(Env.appEnv);
    return AppConfig(
      environment: resolvedEnv,
      appName: Env.appName,
      apiBaseUrl: Env.apiBaseUrl,
      keycloakIssuerUrl: Env.keycloakIssuerUrl,
      keycloakClientId: Env.keycloakClientId,
      keycloakRedirectUri: Env.keycloakRedirectUri,
      keycloakPostLogoutRedirectUri: Env.keycloakPostLogoutRedirectUri,
      enableLogging: resolvedEnv.isProd ? false : Env.enableLogging,
      useMockData: resolvedEnv.isProd ? false : Env.useMockData,
    );
  }

  final AppEnvironment environment;
  final String appName;
  final String apiBaseUrl;
  final String keycloakIssuerUrl;
  final String keycloakClientId;
  final String keycloakRedirectUri;
  final String keycloakPostLogoutRedirectUri;
  final bool enableLogging;
  final bool useMockData;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final Duration sendTimeout;

  bool get showDebugBanner => !environment.isProd;

  String get keycloakDiscoveryUrl =>
      '$keycloakIssuerUrl/.well-known/openid-configuration';

  String get keycloakTokenEndpoint =>
      '$keycloakIssuerUrl/protocol/openid-connect/token';

  String get keycloakLogoutEndpoint =>
      '$keycloakIssuerUrl/protocol/openid-connect/logout';

  bool get allowInsecureKeycloakConnections =>
      !environment.isProd && keycloakIssuerUrl.startsWith('http://');
}

/// Overridden in `bootstrap.dart` with the active flavor's [AppConfig].
final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.fromEnvironment();
});
