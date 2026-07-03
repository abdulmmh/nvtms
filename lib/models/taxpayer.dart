// Full port of Angular's Taxpayer + TaxpayerType model
// Phase 2 — added address, personal and business fields

class TaxpayerType {
  final int    id;
  final String typeName;
  final String category; // "Individual" | "Business" | "Organization"

  const TaxpayerType({
    required this.id,
    required this.typeName,
    required this.category,
  });

  factory TaxpayerType.fromJson(Map<String, dynamic> json) {
    return TaxpayerType(
      id:       (json['id'] as num).toInt(),
      typeName: json['typeName'] as String? ?? '',
      category: json['category'] as String? ?? 'Individual',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'typeName': typeName, 'category': category,
  };
}

class Taxpayer {
  final int    id;

  // ── Individual ───────────────────────────────────────────────────────────────
  final String? fullName;
  final String? nid;
  final String? dateOfBirth;
  final String? gender;        // Male | Female | Other
  final String? nationality;

  // ── Business / Organization ──────────────────────────────────────────────────
  final String? companyName;
  final String? registrationNumber;
  final String? incorporationDate;

  // ── Shared ───────────────────────────────────────────────────────────────────
  final String? email;
  final String? phone;
  final String? photoPath;
  final String? tinNumber;

  // ── Address ──────────────────────────────────────────────────────────────────
  final String? division;
  final String? district;
  final String? thana;
  final String? address;

  // ── Status ───────────────────────────────────────────────────────────────────
  final TaxpayerType? taxpayerType;
  final String? approvalStatus;
  final String? remarks; // rejection reason

  const Taxpayer({
    required this.id,
    this.fullName,
    this.nid,
    this.dateOfBirth,
    this.gender,
    this.nationality,
    this.companyName,
    this.registrationNumber,
    this.incorporationDate,
    this.email,
    this.phone,
    this.photoPath,
    this.tinNumber,
    this.division,
    this.district,
    this.thana,
    this.address,
    this.taxpayerType,
    this.approvalStatus,
    this.remarks,
  });

  factory Taxpayer.fromJson(Map<String, dynamic> json) {
    return Taxpayer(
      id:                  (json['id'] as num).toInt(),
      fullName:            json['fullName']           as String?,
      nid:                 json['nid']                as String?,
      dateOfBirth:         json['dateOfBirth']        as String?,
      gender:              json['gender']             as String?,
      nationality:         json['nationality']        as String?,
      companyName:         json['companyName']        as String?,
      registrationNumber:  json['registrationNumber'] as String?,
      incorporationDate:   json['incorporationDate']  as String?,
      email:               json['email']              as String?,
      phone:               json['phone']              as String?,
      photoPath:           json['photoPath']          as String?,
      tinNumber:           json['tinNumber']          as String?,
      division:            json['division']           as String?,
      district:            json['district']           as String?,
      thana:               json['thana']              as String?,
      address:             json['address']            as String?,
      taxpayerType:        json['taxpayerType'] != null
          ? TaxpayerType.fromJson(json['taxpayerType'] as Map<String, dynamic>)
          : null,
      approvalStatus:      json['approvalStatus']     as String?,
      remarks:             json['remarks']            as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'fullName':           fullName,
    'nid':                nid,
    'dateOfBirth':        dateOfBirth,
    'gender':             gender,
    'nationality':        nationality,
    'companyName':        companyName,
    'registrationNumber': registrationNumber,
    'incorporationDate':  incorporationDate,
    'email':              email,
    'phone':              phone,
    'division':           division,
    'district':           district,
    'thana':              thana,
    'address':            address,
  };

  String get displayName    => fullName ?? companyName ?? 'Taxpayer';
  String get categoryLabel  => taxpayerType?.category ?? 'Individual';
  bool   get isIndividual   => categoryLabel == 'Individual';
  bool   get isBusiness     => categoryLabel == 'Business';
  bool   get isOrganization => categoryLabel == 'Organization';
}
