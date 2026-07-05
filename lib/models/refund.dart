// Port of Angular's Refund model (refund.model.ts — 156 lines)
class Refund {
  final int     id;
  final double? amount;
  final String? refundType;      // ITR | VAT_RETURN
  final String? status;          // PENDING | PROCESSING | APPROVED | PAID | REJECTED
  final String? requestDate;
  final String? processedDate;
  final String? bankName;
  final String? bankAccount;
  final String? bankRoutingNumber;
  final String? remarks;
  final int?    taxpayerId;
  final String? assessmentYear;  // for ITR refunds

  const Refund({
    required this.id,
    this.amount,
    this.refundType,
    this.status,
    this.requestDate,
    this.processedDate,
    this.bankName,
    this.bankAccount,
    this.bankRoutingNumber,
    this.remarks,
    this.taxpayerId,
    this.assessmentYear,
  });

  factory Refund.fromJson(Map<String, dynamic> json) {
    double? d(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int)    return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    }
    return Refund(
      id:                (json['id'] as num).toInt(),
      amount:            d(json['amount']),
      refundType:        json['refundType']        as String?,
      status:            json['status']            as String?,
      requestDate:       json['requestDate']       as String?,
      processedDate:     json['processedDate']     as String?,
      bankName:          json['bankName']          as String?,
      bankAccount:       json['bankAccount']       as String?,
      bankRoutingNumber: json['bankRoutingNumber'] as String?,
      remarks:           json['remarks']           as String?,
      taxpayerId:        json['taxpayerId'] != null ? (json['taxpayerId'] as num).toInt() : null,
      assessmentYear:    json['assessmentYear']    as String?,
    );
  }

  bool get isPaid       => status?.toUpperCase() == 'PAID';
  bool get isApproved   => status?.toUpperCase() == 'APPROVED';
  bool get isRejected   => status?.toUpperCase() == 'REJECTED';

  String get refundTypeLabel {
    switch (refundType?.toUpperCase()) {
      case 'ITR':        return 'Income Tax Refund';
      case 'VAT_RETURN': return 'VAT Refund';
      default: return refundType ?? 'Refund';
    }
  }

  String _fmtDate(String? d) {
    if (d == null) return '—';
    try {
      final p = d.split('T')[0].split('-');
      if (p.length < 3) return d;
      const m = ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${p[2]} ${m[int.tryParse(p[1]) ?? 0]} ${p[0]}';
    } catch (_) { return d; }
  }

  String get formattedRequestDate   => _fmtDate(requestDate);
  String get formattedProcessedDate => _fmtDate(processedDate);
}
