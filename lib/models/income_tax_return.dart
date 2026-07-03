// Full port of Angular's IncomeTaxReturn model (income-tax-return.model.ts — 147 lines)
// Phase 3: added all income fields + tax calculation fields

class IncomeTaxReturn {
  final int    id;
  final int?   taxpayerId;
  final String? assessmentYear;   // "2023-2024"
  final String? status;           // Draft | Submitted | Accepted | Rejected
  final String? submissionDate;

  // ── Income fields ─────────────────────────────────────────────────────────
  final double? salaryIncome;
  final double? businessIncome;
  final double? housePropertyIncome;
  final double? agriculturalIncome;
  final double? capitalGainIncome;
  final double? otherIncome;
  final double? totalIncome;

  // ── Tax calculation ───────────────────────────────────────────────────────
  final double? grossTax;
  final double? taxRebate;
  final double? netTaxPayable;

  // ── Payments ──────────────────────────────────────────────────────────────
  final double? advanceTaxPaid;
  final double? withholdingTax;   // TDS
  final double? taxPaid;

  const IncomeTaxReturn({
    required this.id,
    this.taxpayerId,
    this.assessmentYear,
    this.status,
    this.submissionDate,
    this.salaryIncome,
    this.businessIncome,
    this.housePropertyIncome,
    this.agriculturalIncome,
    this.capitalGainIncome,
    this.otherIncome,
    this.totalIncome,
    this.grossTax,
    this.taxRebate,
    this.netTaxPayable,
    this.advanceTaxPaid,
    this.withholdingTax,
    this.taxPaid,
  });

  factory IncomeTaxReturn.fromJson(Map<String, dynamic> json) {
    double? d(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int)    return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    }

    return IncomeTaxReturn(
      id:                   (json['id'] as num).toInt(),
      taxpayerId:           json['taxpayerId'] != null ? (json['taxpayerId'] as num).toInt() : null,
      assessmentYear:       json['assessmentYear']     as String?,
      status:               json['status']             as String?,
      submissionDate:       json['submissionDate']     as String?,
      salaryIncome:         d(json['salaryIncome']),
      businessIncome:       d(json['businessIncome']),
      housePropertyIncome:  d(json['housePropertyIncome']),
      agriculturalIncome:   d(json['agriculturalIncome']),
      capitalGainIncome:    d(json['capitalGainIncome']),
      otherIncome:          d(json['otherIncome']),
      totalIncome:          d(json['totalIncome']),
      grossTax:             d(json['grossTax']),
      taxRebate:            d(json['taxRebate']),
      netTaxPayable:        d(json['netTaxPayable']),
      advanceTaxPaid:       d(json['advanceTaxPaid']),
      withholdingTax:       d(json['withholdingTax']),
      taxPaid:              d(json['taxPaid']),
    );
  }

  // ── Computed ──────────────────────────────────────────────────────────────
  bool get isAccepted => status?.toLowerCase() == 'accepted';

  double get computedTotalIncome =>
    totalIncome ??
    ((salaryIncome ?? 0) + (businessIncome ?? 0) + (housePropertyIncome ?? 0) +
     (agriculturalIncome ?? 0) + (capitalGainIncome ?? 0) + (otherIncome ?? 0));

  double get totalPaid =>
    (advanceTaxPaid ?? 0) + (withholdingTax ?? 0) + (taxPaid ?? 0);

  double get balanceTax =>
    ((netTaxPayable ?? 0) - totalPaid).clamp(0.0, double.infinity);

  bool get isFullyPaid => balanceTax <= 0;
}
