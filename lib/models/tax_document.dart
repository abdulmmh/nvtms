class TaxDocument {
  final int     id;
  final String? fileName;
  final String? documentType;  // NID | TRADE_LICENSE | TAX_CERT | BANK_STATEMENT | OTHER
  final String? uploadDate;
  final String? status;        // ACTIVE | EXPIRED | PENDING_REVIEW
  final int?    fileSize;      // bytes
  final String? filePath;
  final int?    taxpayerId;

  const TaxDocument({
    required this.id,
    this.fileName,
    this.documentType,
    this.uploadDate,
    this.status,
    this.fileSize,
    this.filePath,
    this.taxpayerId,
  });

  factory TaxDocument.fromJson(Map<String, dynamic> json) {
    return TaxDocument(
      id:           (json['id'] as num).toInt(),
      fileName:     json['fileName']     as String?,
      documentType: json['documentType'] as String?,
      uploadDate:   json['uploadDate']   as String?,
      status:       json['status']       as String?,
      fileSize:     json['fileSize'] != null ? (json['fileSize'] as num).toInt() : null,
      filePath:     json['filePath']     as String?,
      taxpayerId:   json['taxpayerId'] != null ? (json['taxpayerId'] as num).toInt() : null,
    );
  }

  String get documentTypeLabel {
    switch (documentType?.toUpperCase()) {
      case 'NID':             return 'National ID (NID)';
      case 'TRADE_LICENSE':   return 'Trade License';
      case 'TAX_CERT':        return 'Tax Certificate';
      case 'BANK_STATEMENT':  return 'Bank Statement';
      case 'PASSPORT':        return 'Passport';
      case 'TIN_CERT':        return 'TIN Certificate';
      default: return documentType ?? 'Document';
    }
  }

  String get fileSizeLabel {
    if (fileSize == null) return '';
    if (fileSize! < 1024) return '${fileSize}B';
    if (fileSize! < 1024 * 1024) return '${(fileSize! / 1024).toStringAsFixed(1)}KB';
    return '${(fileSize! / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  String get formattedDate {
    if (uploadDate == null) return '—';
    try {
      final p = uploadDate!.split('T')[0].split('-');
      if (p.length < 3) return uploadDate!;
      const m = ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${p[2]} ${m[int.tryParse(p[1]) ?? 0]} ${p[0]}';
    } catch (_) { return uploadDate!; }
  }

  bool get isPdf => fileName?.toLowerCase().endsWith('.pdf') == true;
}
