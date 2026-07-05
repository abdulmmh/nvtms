// ────────────────────────────────────────────────────────────────────────────
//  BASE URL — change based on your run target:
//
//  Android Emulator  → 'http://10.0.2.2:8080/api'
//  iOS Simulator     → 'http://localhost:8080/api'
//  macOS Desktop     → 'http://localhost:8080/api'
//  Real Device       → 'http://192.168.X.X:8080/api'  (your machine's LAN IP)
//
//  Run `ipconfig` (Windows) or `ifconfig` (Mac/Linux) to find your LAN IP.
// ────────────────────────────────────────────────────────────────────────────

import 'dart:io' show Platform;

class ApiEndpoints {
  ApiEndpoints._();

  // Auto-detect platform — override _manualBaseUrl to force a specific URL
  static const String? _manualBaseUrl = null; // e.g. 'http://192.168.1.100:8080/api'

  static String get baseUrl {
    if (_manualBaseUrl != null) return _manualBaseUrl!;
    // Android emulator maps 10.0.2.2 → host machine localhost
    if (Platform.isAndroid) return 'http://10.0.2.2:8080/api';
    // iOS Simulator and macOS both reach localhost directly
    return 'http://localhost:8080/api';
  }

  // ── Auth ──────────────────────────────────────────────────────────────────
  static String get login          => '$baseUrl/auth/login';
  static String get logout         => '$baseUrl/auth/logout';
  static String get authProfile    => '$baseUrl/auth/profile';
  static String get register       => '$baseUrl/public/register';
  static String get verifyOtp      => '$baseUrl/auth/verify-otp';
  static String get resendOtp      => '$baseUrl/auth/resend-otp';
  static String get forgotPassword => '$baseUrl/auth/forgot-password';
  static String get resetPassword  => '$baseUrl/auth/reset-password';

  // ── Taxpayer ──────────────────────────────────────────────────────────────
  static String get taxpayerList  => '$baseUrl/taxpayers';
  static String get taxpayerMe    => '$baseUrl/taxpayers/me';
  static String taxpayerGet(int id)          => '$baseUrl/taxpayers/$id';
  static String taxpayerUpdate(int id)       => '$baseUrl/taxpayers/$id';
  static String taxpayerUploadPhoto(int id)  => '$baseUrl/taxpayers/$id/photo';

  // ── Business ──────────────────────────────────────────────────────────────
  static String get businessList => '$baseUrl/businesses';
  static String businessGet(int id)           => '$baseUrl/businesses/$id';
  static String businessByTaxpayer(int taxId) => '$baseUrl/businesses/by-taxpayer/$taxId/vat-status';

  // ── TIN ───────────────────────────────────────────────────────────────────
  static String get tinList            => '$baseUrl/tins';
  static String tinByTaxpayer(int id)  => '$baseUrl/tins/my-tin/$id';
  static String tinCertificate(int id) => '$baseUrl/tins/$id/certificate';

  // ── VAT Registration ──────────────────────────────────────────────────────
  static String get vatRegList        => '$baseUrl/vat-registrations';
  static String vatRegGet(int id)     => '$baseUrl/vat-registrations/$id';
  static String vatRegUpdate(int id)  => '$baseUrl/vat-registrations/$id';

  // ── VAT Returns ───────────────────────────────────────────────────────────
  static String get vatReturnList     => '$baseUrl/vat-returns';
  static String vatReturnGet(int id)  => '$baseUrl/vat-returns/$id';

  // ── Income Tax Returns ────────────────────────────────────────────────────
  static String get itrList    => '$baseUrl/income-tax-returns';
  static String itrGet(int id) => '$baseUrl/income-tax-returns/$id';

  // ── AIT ───────────────────────────────────────────────────────────────────
  static String get aitList    => '$baseUrl/ait-records';
  static String aitGet(int id) => '$baseUrl/ait-records/$id';

  // ── Payments ──────────────────────────────────────────────────────────────
  static String get paymentList                      => '$baseUrl/payments';
  static String paymentOutstanding(int taxpayerId)   => '$baseUrl/payments/outstanding?taxpayerId=$taxpayerId';

  // ── Notices ───────────────────────────────────────────────────────────────
  static String get noticesMy          => '$baseUrl/notices/my';
  static String get noticesUnreadCount => '$baseUrl/notices/my/unread-count';
  static String noticesMarkRead(int id) => '$baseUrl/notices/$id/read';

  // ── Audits (my-portal) ────────────────────────────────────────────────────
  static String get myAuditList         => '$baseUrl/my-portal/audits/my';
  static String myAuditGet(int id)      => '$baseUrl/my-portal/audits/$id';
  static String myAuditRespond(int id)  => '$baseUrl/my-portal/audits/$id/respond';
  static String myAuditUpload(int id)   => '$baseUrl/my-portal/audits/$id/upload-documents';

  // ── Appeals (my-portal) ───────────────────────────────────────────────────
  static String get myAppealList        => '$baseUrl/my-portal/appeals';
  static String myAppealGet(int id)     => '$baseUrl/my-portal/appeals/$id';
  static String myAppealWithdraw(int id) => '$baseUrl/my-portal/appeals/$id/withdraw';

  // ── Refunds ───────────────────────────────────────────────────────────────
  static String get myRefundList  => '$baseUrl/refunds/my';
  static String refundGet(int id) => '$baseUrl/refunds/$id';
}
