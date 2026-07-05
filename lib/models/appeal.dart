class Appeal {
  final int     id;
  final String? appealNumber;
  final String? appealType;   // ITR | VAT_RETURN | AIT | TIN | PENALTY
  final String? status;       // PENDING | UNDER_REVIEW | APPROVED | REJECTED | WITHDRAWN
  final String? filedDate;
  final String? description;
  final String? outcome;
  final String? outcomeDate;
  final int?    taxpayerId;
  final int?    referenceId;  // id of the ITR / VAT return being appealed

  const Appeal({
    required this.id,
    this.appealNumber,
    this.appealType,
    this.status,
    this.filedDate,
    this.description,
    this.outcome,
    this.outcomeDate,
    this.taxpayerId,
    this.referenceId,
  });

  factory Appeal.fromJson(Map<String, dynamic> json) {
    return Appeal(
      id:           (json['id'] as num).toInt(),
      appealNumber: json['appealNumber'] as String?,
      appealType:   json['appealType']   as String?,
      status:       json['status']       as String?,
      filedDate:    json['filedDate']    as String?,
      description:  json['description']  as String?,
      outcome:      json['outcome']      as String?,
      outcomeDate:  json['outcomeDate']  as String?,
      taxpayerId:   json['taxpayerId'] != null ? (json['taxpayerId'] as num).toInt() : null,
      referenceId:  json['referenceId'] != null ? (json['referenceId'] as num).toInt() : null,
    );
  }

  bool get canWithdraw =>
      ['PENDING', 'UNDER_REVIEW'].contains(status?.toUpperCase());

  String get appealTypeLabel {
    switch (appealType?.toUpperCase()) {
      case 'ITR':        return 'Income Tax Return';
      case 'VAT_RETURN': return 'VAT Return';
      case 'AIT':        return 'Advance Income Tax';
      case 'TIN':        return 'TIN Decision';
      case 'PENALTY':    return 'Penalty';
      default: return appealType ?? 'Appeal';
    }
  }

  String get formattedDate {
    if (filedDate == null) return '—';
    try {
      final p = filedDate!.split('T')[0].split('-');
      if (p.length < 3) return filedDate!;
      const m = ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${p[2]} ${m[int.tryParse(p[1]) ?? 0]} ${p[0]}';
    } catch (_) { return filedDate!; }
  }
}
