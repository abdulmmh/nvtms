// Advance Income Tax deduction records
// Taxpayer's tax deducted at source (salary, bank interest, etc.)
class Ait {
  final int     id;
  final int?    taxpayerId;
  final String? assessmentYear;
  final double? amount;
  final String? status;
  final String? deductorName;      // company / bank that deducted the tax
  final String? deductionDate;
  final String? certificateNumber; // TDS certificate number
  final String? source;            // SALARY | BANK_INTEREST | DIVIDEND | OTHER

  const Ait({
    required this.id,
    this.taxpayerId,
    this.assessmentYear,
    this.amount,
    this.status,
    this.deductorName,
    this.deductionDate,
    this.certificateNumber,
    this.source,
  });

  factory Ait.fromJson(Map<String, dynamic> json) {
    double? d(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int)    return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    }
    return Ait(
      id:                (json['id'] as num).toInt(),
      taxpayerId:        json['taxpayerId'] != null ? (json['taxpayerId'] as num).toInt() : null,
      assessmentYear:    json['assessmentYear']    as String?,
      amount:            d(json['amount']),
      status:            json['status']            as String?,
      deductorName:      json['deductorName']      as String?,
      deductionDate:     json['deductionDate']     as String?,
      certificateNumber: json['certificateNumber'] as String?,
      source:            json['source']            as String?,
    );
  }

  String get sourceLabel {
    switch (source?.toUpperCase()) {
      case 'SALARY':        return 'Employment Salary';
      case 'BANK_INTEREST': return 'Bank Interest';
      case 'DIVIDEND':      return 'Dividend';
      default: return source ?? 'Other';
    }
  }

  String get formattedDate {
    if (deductionDate == null) return '—';
    try {
      final p = deductionDate!.split('T')[0].split('-');
      if (p.length < 3) return deductionDate!;
      const m = ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${p[2]} ${m[int.tryParse(p[1]) ?? 0]} ${p[0]}';
    } catch (_) { return deductionDate!; }
  }
}
