// Port of Angular's VatReturn model (vat-return.model.ts)
class VatReturn {
  final int     id;
  final String? period;          // "2024-01" (year-month)
  final String? periodDisplay;   // "January 2024" — may come from backend
  final double? totalSales;
  final double? totalPurchases;
  final double? outputVat;       // VAT collected on sales
  final double? inputVat;        // VAT paid on purchases (deductible)
  final double? netVat;          // outputVat - inputVat = amount payable
  final String? status;          // Draft | Submitted | Accepted | Rejected
  final String? submissionDate;
  final int?    businessId;
  final int?    taxpayerId;

  const VatReturn({
    required this.id,
    this.period,
    this.periodDisplay,
    this.totalSales,
    this.totalPurchases,
    this.outputVat,
    this.inputVat,
    this.netVat,
    this.status,
    this.submissionDate,
    this.businessId,
    this.taxpayerId,
  });

  factory VatReturn.fromJson(Map<String, dynamic> json) {
    double? d(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int)    return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    }
    return VatReturn(
      id:              (json['id'] as num).toInt(),
      period:          json['period']          as String?,
      periodDisplay:   json['periodDisplay']   as String?,
      totalSales:      d(json['totalSales']),
      totalPurchases:  d(json['totalPurchases']),
      outputVat:       d(json['outputVat']),
      inputVat:        d(json['inputVat']),
      netVat:          d(json['netVat']),
      status:          json['status']          as String?,
      submissionDate:  json['submissionDate']  as String?,
      businessId:      json['businessId'] != null ? (json['businessId'] as num).toInt() : null,
      taxpayerId:      json['taxpayerId'] != null ? (json['taxpayerId'] as num).toInt() : null,
    );
  }

  bool get isAccepted => status?.toLowerCase() == 'accepted';

  // Fallback display if backend doesn't send periodDisplay
  String get displayPeriod {
    if (periodDisplay != null && periodDisplay!.isNotEmpty) return periodDisplay!;
    if (period == null) return '—';
    try {
      final parts = period!.split('-');
      if (parts.length < 2) return period!;
      const months = ['','January','February','March','April','May','June',
                         'July','August','September','October','November','December'];
      final m = int.tryParse(parts[1]) ?? 0;
      return '${months[m]} ${parts[0]}';
    } catch (_) { return period!; }
  }

  // computedNetVat if backend doesn't calculate
  double get computedNetVat => netVat ?? ((outputVat ?? 0) - (inputVat ?? 0));
}
