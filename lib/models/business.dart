class Business {
  final int    id;
  final String businessName;
  final String? businessType;
  final String? registrationNumber;
  final String? tradeLicenseNumber;
  final String? tradeLicenseExpiry;
  final String? status;             // ACTIVE | INACTIVE
  final bool    hasVatRegistration;
  final int?    vatRegistrationId;
  final String? phone;
  final String? email;
  final String? address;
  final int?    taxpayerId;

  const Business({
    required this.id,
    required this.businessName,
    this.businessType,
    this.registrationNumber,
    this.tradeLicenseNumber,
    this.tradeLicenseExpiry,
    this.status,
    this.hasVatRegistration = false,
    this.vatRegistrationId,
    this.phone,
    this.email,
    this.address,
    this.taxpayerId,
  });

  factory Business.fromJson(Map<String, dynamic> json) {
    return Business(
      id:                   (json['id'] as num).toInt(),
      businessName:         json['businessName']         as String? ?? '',
      businessType:         json['businessType']         as String?,
      registrationNumber:   json['registrationNumber']   as String?,
      tradeLicenseNumber:   json['tradeLicenseNumber']   as String?,
      tradeLicenseExpiry:   json['tradeLicenseExpiry']   as String?,
      status:               json['status']               as String?,
      hasVatRegistration:   json['hasVatRegistration']   as bool?  ?? false,
      vatRegistrationId:    json['vatRegistrationId'] != null
          ? (json['vatRegistrationId'] as num).toInt()
          : null,
      phone:                json['phone']                as String?,
      email:                json['email']                as String?,
      address:              json['address']              as String?,
      taxpayerId:           json['taxpayerId'] != null
          ? (json['taxpayerId'] as num).toInt()
          : null,
    );
  }

  bool get isActive => status?.toUpperCase() == 'ACTIVE';
}
