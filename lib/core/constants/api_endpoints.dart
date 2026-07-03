// Direct port of Angular's api.constants.ts
// Change baseUrl depending on your environment:
//   Android emulator → 10.0.2.2 (maps to localhost on host machine)
//   iOS simulator    → localhost
//   Real device      → your machine's LAN IP e.g. 192.168.1.100

class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'http://10.0.2.2:8080/api';

  // ── Auth ────────────────────────────────────────────────────────────────────
  static const String login           = '$baseUrl/auth/login';
  static const String logout          = '$baseUrl/auth/logout';
  static const String authProfile     = '$baseUrl/auth/profile';
  static const String register        = '$baseUrl/public/register';
  static const String verifyOtp       = '$baseUrl/auth/verify-otp';
  static const String resendOtp       = '$baseUrl/auth/resend-otp';
  static const String forgotPassword  = '$baseUrl/auth/forgot-password';
  static const String resetPassword   = '$baseUrl/auth/reset-password';

  // ── Taxpayer ────────────────────────────────────────────────────────────────
  static const String taxpayerList   = '$baseUrl/taxpayers';
  static const String taxpayerMe     = '$baseUrl/taxpayers/me';
  static String taxpayerGet(int id)          => '$baseUrl/taxpayers/$id';
  static String taxpayerUpdate(int id)       => '$baseUrl/taxpayers/$id';
  static String taxpayerUploadPhoto(int id)  => '$baseUrl/taxpayers/$id/photo';

  // ── Business ────────────────────────────────────────────────────────────────
  static const String businessList = '$baseUrl/businesses';
  static String businessGet(int id)               => '$baseUrl/businesses/$id';
  static String businessByTaxpayer(int taxId)     => '$baseUrl/businesses/by-taxpayer/$taxId/vat-status';

  // ── TIN ─────────────────────────────────────────────────────────────────────
  static const String tinList = '$baseUrl/tins';
  static String tinByTaxpayer(int taxId)   => '$baseUrl/tins/my-tin/$taxId';
  static String tinCertificate(int id)     => '$baseUrl/tins/$id/certificate';

  // ── VAT Registration ────────────────────────────────────────────────────────
  static const String vatRegList   = '$baseUrl/vat-registrations';
  static String vatRegGet(int id)    => '$baseUrl/vat-registrations/$id';
  static String vatRegUpdate(int id) => '$baseUrl/vat-registrations/$id';

  // ── VAT Returns ─────────────────────────────────────────────────────────────
  static const String vatReturnList = '$baseUrl/vat-returns';
  static String vatReturnGet(int id) => '$baseUrl/vat-returns/$id';

  // ── Income Tax Returns ───────────────────────────────────────────────────────
  static const String itrList = '$baseUrl/income-tax-returns';
  static String itrGet(int id)    => '$baseUrl/income-tax-returns/$id';
  static String itrDelete(int id) => '$baseUrl/income-tax-returns/$id';

  // ── AIT ─────────────────────────────────────────────────────────────────────
  static const String aitList = '$baseUrl/ait-records';
  static String aitGet(int id) => '$baseUrl/ait-records/$id';

  // ── Payments ────────────────────────────────────────────────────────────────
  static const String paymentList = '$baseUrl/payments';
  static String paymentOutstanding(int taxId) => '$baseUrl/payments/outstanding?taxpayerId=$taxId';

  // ── Notices ─────────────────────────────────────────────────────────────────
  static const String noticesMy         = '$baseUrl/notices/my';
  static const String noticesUnreadCount = '$baseUrl/notices/my/unread-count';
  static String noticesMarkRead(int id)  => '$baseUrl/notices/$id/read';

  // ── Audits (my-portal) ───────────────────────────────────────────────────────
  static const String myAuditList           = '$baseUrl/my-portal/audits/my';
  static String myAuditGet(int id)          => '$baseUrl/my-portal/audits/$id';
  static String myAuditRespond(int id)      => '$baseUrl/my-portal/audits/$id/respond';
  static String myAuditUpload(int id)       => '$baseUrl/my-portal/audits/$id/upload-documents';

  // ── Appeals (my-portal) ─────────────────────────────────────────────────────
  static const String myAppealList         = '$baseUrl/my-portal/appeals';
  static String myAppealGet(int id)        => '$baseUrl/my-portal/appeals/$id';
  static String myAppealWithdraw(int id)   => '$baseUrl/my-portal/appeals/$id/withdraw';

  // ── Refunds ─────────────────────────────────────────────────────────────────
  static const String myRefundList  = '$baseUrl/refunds/my';
  static String refundGet(int id)   => '$baseUrl/refunds/$id';
}
