// Full port of Angular's VatRegistration model (vat-registration.model.ts)
// Exact field names preserved from Angular interface

class VatRegistration {
  final int     id;
  final String  binNo;            // Business Identification Number
  final String? tinNumber;
  final String? businessName;
  final String? ownerName;

  // VAT classification
  final String? vatCategory;      // Standard | Zero Rated | Exempt | Special
  final String? returnPeriod;     // Monthly | Quarterly
  final String? businessType;
  final String? businessCategory;

  // Trade & legal
  final String? tradeLicenseNo;

  // Dates
  final String? registrationDate;
  final String? effectiveDate;
  final String? expiryDate;

  // Financials
  final double? annualTurnover;

  // Contact
  final String? email;
  final String? phone;

  // Address
  final String? address;
  final String? district;
  final String? division;

  // VAT office
  final String? vatZone;
  final String? vatCircle;
  final int?    zoneId;

  // Status
  final String? status;           // Active | Inactive | Pending | Suspended | Cancelled
  final String? remarks;

  // Document paths (uploaded files)
  final String? tradeLicensePath;
  final String? tinCertificatePath;
  final String? nidAuthorizedPath;

  // Relations
  final int? taxpayerId;
  final int? businessId;

  const VatRegistration({
    required this.id,
    required this.binNo,
    this.tinNumber,
    this.businessName,
    this.ownerName,
    this.vatCategory,
    this.returnPeriod,
    this.businessType,
    this.businessCategory,
    this.tradeLicenseNo,
    this.registrationDate,
    this.effectiveDate,
    this.expiryDate,
    this.annualTurnover,
    this.email,
    this.phone,
    this.address,
    this.district,
    this.division,
    this.vatZone,
    this.vatCircle,
    this.zoneId,
    this.status,
    this.remarks,
    this.tradeLicensePath,
    this.tinCertificatePath,
    this.nidAuthorizedPath,
    this.taxpayerId,
    this.businessId,
  });

  factory VatRegistration.fromJson(Map<String, dynamic> json) {
    double? d(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    }

    return VatRegistration(
      id:                   (json['id'] as num).toInt(),
      binNo:                json['binNo']             as String? ?? '',
      tinNumber:            json['tinNumber']         as String?,
      businessName:         json['businessName']      as String?,
      ownerName:            json['ownerName']         as String?,
      vatCategory:          json['vatCategory']       as String?,
      returnPeriod:         json['returnPeriod']      as String?,
      businessType:         json['businessType']      as String?,
      businessCategory:     json['businessCategory']  as String?,
      tradeLicenseNo:       json['tradeLicenseNo']    as String?,
      registrationDate:     json['registrationDate']  as String?,
      effectiveDate:        json['effectiveDate']     as String?,
      expiryDate:           json['expiryDate']        as String?,
      annualTurnover:       d(json['annualTurnover']),
      email:                json['email']             as String?,
      phone:                json['phone']             as String?,
      address:              json['address']           as String?,
      district:             json['district']          as String?,
      division:             json['division']          as String?,
      vatZone:              json['vatZone']           as String?,
      vatCircle:            json['vatCircle']         as String?,
      zoneId:               json['zoneId'] != null ? (json['zoneId'] as num).toInt() : null,
      status:               json['status']            as String?,
      remarks:              json['remarks']           as String?,
      tradeLicensePath:     json['tradeLicensePath']  as String?,
      tinCertificatePath:   json['tinCertificatePath'] as String?,
      nidAuthorizedPath:    json['nidAuthorizedPath'] as String?,
      taxpayerId:           json['taxpayerId'] != null ? (json['taxpayerId'] as num).toInt() : null,
      businessId:           json['businessId'] != null ? (json['businessId'] as num).toInt() : null,
    );
  }

  // ── Convenience getters ───────────────────────────────────────────────────
  bool get isActive    => status?.toLowerCase() == 'active';
  bool get isPending   => status?.toLowerCase() == 'pending';
  bool get isSuspended => status?.toLowerCase() == 'suspended';

  String get vatCategoryLabel {
    switch (vatCategory) {
      case 'Standard':   return 'Standard Rate (15%)';
      case 'Zero Rated': return 'Zero Rated';
      case 'Exempt':     return 'Exempt';
      case 'Special':    return 'Reduced Rate';
      default: return vatCategory ?? '—';
    }
  }

  // "2024-01-15" → "15 Jan 2024"
  String _fmt(String? d) {
    if (d == null) return '—';
    try {
      final p = d.split('T')[0].split('-');
      if (p.length < 3) return d;
      const m = ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${p[2]} ${m[int.tryParse(p[1]) ?? 0]} ${p[0]}';
    } catch (_) { return d; }
  }

  String get formattedRegistrationDate => _fmt(registrationDate);
  String get formattedEffectiveDate    => _fmt(effectiveDate);
  String get formattedExpiryDate       => _fmt(expiryDate);
}
