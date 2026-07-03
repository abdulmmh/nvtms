// Port of Angular's Payment model (payment.model.ts)
class Payment {
  final int     id;
  final double? amount;
  final String? paymentMethod;   // BANK_TRANSFER | MOBILE_BANKING | ONLINE | CASH
  final String? paymentDate;     // ISO date string
  final String? status;          // PENDING | COMPLETED | FAILED | PROCESSING
  final int?    taxpayerId;
  final String? returnType;      // ITR | VAT_RETURN | AIT | TIN
  final String? referenceNumber;
  final String? transactionId;
  final String? description;

  const Payment({
    required this.id,
    this.amount,
    this.paymentMethod,
    this.paymentDate,
    this.status,
    this.taxpayerId,
    this.returnType,
    this.referenceNumber,
    this.transactionId,
    this.description,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    double? d(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int)    return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    }
    return Payment(
      id:              (json['id'] as num).toInt(),
      amount:          d(json['amount']),
      paymentMethod:   json['paymentMethod']   as String?,
      paymentDate:     json['paymentDate']     as String?,
      status:          json['status']          as String?,
      taxpayerId:      json['taxpayerId'] != null ? (json['taxpayerId'] as num).toInt() : null,
      returnType:      json['returnType']      as String?,
      referenceNumber: json['referenceNumber'] as String?,
      transactionId:   json['transactionId']   as String?,
      description:     json['description']     as String?,
    );
  }

  bool get isCompleted  => status?.toUpperCase() == 'COMPLETED';
  bool get isPending    => status?.toUpperCase() == 'PENDING';
  bool get isFailed     => status?.toUpperCase() == 'FAILED';

  // Display helpers — clean labels for UI
  String get paymentMethodLabel {
    switch (paymentMethod?.toUpperCase()) {
      case 'BANK_TRANSFER':    return 'Bank Transfer';
      case 'MOBILE_BANKING':   return 'Mobile Banking';
      case 'ONLINE':           return 'Online Payment';
      case 'CASH':             return 'Cash';
      default: return paymentMethod ?? '—';
    }
  }

  String get returnTypeLabel {
    switch (returnType?.toUpperCase()) {
      case 'ITR':        return 'Income Tax Return';
      case 'VAT_RETURN': return 'VAT Return';
      case 'AIT':        return 'Advance Income Tax';
      case 'TIN':        return 'TIN Registration';
      default: return returnType ?? 'Payment';
    }
  }

  // "2024-01-15" → "15 Jan 2024"
  String get formattedDate {
    if (paymentDate == null) return '—';
    try {
      final p = paymentDate!.split('T')[0].split('-');
      if (p.length < 3) return paymentDate!;
      const m = ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${p[2]} ${m[int.tryParse(p[1]) ?? 0]} ${p[0]}';
    } catch (_) { return paymentDate!; }
  }
}
