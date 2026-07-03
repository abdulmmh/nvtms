// Direct port of Angular's AuthUser interface (models/auth-user.model.ts)
class AuthUser {
  final int    id;
  final String fullName;
  final String email;
  final String role;
  final String token;
  final int?   taxpayerId;
  final String? taxpayerType;  // e.g. "Individual", "Business", "Organization"
  final String? tinNumber;
  final String? photoUrl;
  final String? approvalStatus; // PENDING_REVIEW | REJECTED | APPROVED

  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.token,
    this.taxpayerId,
    this.taxpayerType,
    this.tinNumber,
    this.photoUrl,
    this.approvalStatus,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id:             (json['id'] as num).toInt(),
      fullName:       json['fullName']  as String? ?? '',
      email:          json['email']     as String? ?? '',
      role:           json['role']      as String? ?? 'TAXPAYER',
      token:          json['token']     as String? ?? '',
      taxpayerId:     json['taxpayerId'] != null ? (json['taxpayerId'] as num).toInt() : null,
      taxpayerType:   json['taxpayerType']  as String?,
      tinNumber:      json['tinNumber']     as String?,
      photoUrl:       json['photoUrl']      as String?,
      approvalStatus: json['approvalStatus'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id':             id,
    'fullName':       fullName,
    'email':          email,
    'role':           role,
    'token':          token,
    'taxpayerId':     taxpayerId,
    'taxpayerType':   taxpayerType,
    'tinNumber':      tinNumber,
    'photoUrl':       photoUrl,
    'approvalStatus': approvalStatus,
  };

  // Convenience getters — mirrors Angular status checks in auth guard
  bool get isApproved     => approvalStatus == 'APPROVED';
  bool get isPendingReview => approvalStatus == 'PENDING_REVIEW';
  bool get isRejected     => approvalStatus == 'REJECTED';
  bool get isLocked       => isPendingReview || isRejected;

  AuthUser copyWith({String? approvalStatus}) {
    return AuthUser(
      id:             id,
      fullName:       fullName,
      email:          email,
      role:           role,
      token:          token,
      taxpayerId:     taxpayerId,
      taxpayerType:   taxpayerType,
      tinNumber:      tinNumber,
      photoUrl:       photoUrl,
      approvalStatus: approvalStatus ?? this.approvalStatus,
    );
  }
}
