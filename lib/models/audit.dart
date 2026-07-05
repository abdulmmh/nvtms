// Port of Angular's Audit model (audit.model.ts — 220 lines)
// Includes nested AuditDocument and AuditResponse classes

class AuditDocument {
  final int     id;
  final String? fileName;
  final String? filePath;
  final String? uploadDate;
  final String? uploadedBy; // taxpayer or officer

  const AuditDocument({
    required this.id,
    this.fileName,
    this.filePath,
    this.uploadDate,
    this.uploadedBy,
  });

  factory AuditDocument.fromJson(Map<String, dynamic> json) {
    return AuditDocument(
      id:          (json['id'] as num).toInt(),
      fileName:    json['fileName']    as String?,
      filePath:    json['filePath']    as String?,
      uploadDate:  json['uploadDate']  as String?,
      uploadedBy:  json['uploadedBy']  as String?,
    );
  }

  bool get isPdf => fileName?.toLowerCase().endsWith('.pdf') == true;
}

class AuditResponse {
  final int                  id;
  final String?              responseText;
  final String?              responseDate;
  final String?              respondedBy;
  final List<AuditDocument>  documents;

  const AuditResponse({
    required this.id,
    this.responseText,
    this.responseDate,
    this.respondedBy,
    this.documents = const [],
  });

  factory AuditResponse.fromJson(Map<String, dynamic> json) {
    return AuditResponse(
      id:           (json['id'] as num).toInt(),
      responseText: json['responseText'] as String?,
      responseDate: json['responseDate'] as String?,
      respondedBy:  json['respondedBy']  as String?,
      documents:    (json['documents'] as List? ?? [])
          .map((e) => AuditDocument.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  String get formattedDate {
    if (responseDate == null) return '';
    try {
      final p = responseDate!.split('T')[0].split('-');
      if (p.length < 3) return responseDate!;
      const m = ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${p[2]} ${m[int.tryParse(p[1]) ?? 0]} ${p[0]}';
    } catch (_) { return responseDate!; }
  }
}

class Audit {
  final int                  id;
  final String?              auditNumber;
  final String?              auditType;       // TAX_COMPLIANCE | VAT_AUDIT | INCOME_AUDIT
  final String?              status;          // INITIATED | PENDING_RESPONSE | UNDER_REVIEW | CLOSED | RESOLVED
  final String?              initiatedDate;
  final String?              dueDate;
  final String?              description;     // notice from tax officer
  final String?              remarks;         // additional remarks / outcome
  final int?                 taxpayerId;
  final List<AuditResponse>  responses;
  final List<AuditDocument>  documents;

  const Audit({
    required this.id,
    this.auditNumber,
    this.auditType,
    this.status,
    this.initiatedDate,
    this.dueDate,
    this.description,
    this.remarks,
    this.taxpayerId,
    this.responses = const [],
    this.documents = const [],
  });

  factory Audit.fromJson(Map<String, dynamic> json) {
    return Audit(
      id:            (json['id'] as num).toInt(),
      auditNumber:   json['auditNumber']   as String?,
      auditType:     json['auditType']     as String?,
      status:        json['status']        as String?,
      initiatedDate: json['initiatedDate'] as String?,
      dueDate:       json['dueDate']       as String?,
      description:   json['description']   as String?,
      remarks:       json['remarks']       as String?,
      taxpayerId:    json['taxpayerId'] != null ? (json['taxpayerId'] as num).toInt() : null,
      responses:     (json['responses'] as List? ?? [])
          .map((e) => AuditResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      documents:     (json['documents'] as List? ?? [])
          .map((e) => AuditDocument.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  bool get canRespond =>
      ['INITIATED', 'PENDING_RESPONSE'].contains(status?.toUpperCase());

  bool get isOverdue {
    if (dueDate == null) return false;
    try {
      return DateTime.parse(dueDate!).isBefore(DateTime.now());
    } catch (_) { return false; }
  }

  String get auditTypeLabel {
    switch (auditType?.toUpperCase()) {
      case 'TAX_COMPLIANCE': return 'Tax Compliance';
      case 'VAT_AUDIT':      return 'VAT Audit';
      case 'INCOME_AUDIT':   return 'Income Audit';
      default: return auditType ?? 'Audit';
    }
  }

  String get formattedDueDate {
    if (dueDate == null) return '—';
    try {
      final p = dueDate!.split('T')[0].split('-');
      if (p.length < 3) return dueDate!;
      const m = ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${p[2]} ${m[int.tryParse(p[1]) ?? 0]} ${p[0]}';
    } catch (_) { return dueDate!; }
  }
}
