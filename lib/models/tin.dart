class Tin {
  final int    id;
  final String tinNumber;
  final String? status;      // ACTIVE | INACTIVE
  final String? issuedDate;  // ISO date string from backend
  final String? expiryDate;
  final int?   taxpayerId;

  const Tin({
    required this.id,
    required this.tinNumber,
    this.status,
    this.issuedDate,
    this.expiryDate,
    this.taxpayerId,
  });

  factory Tin.fromJson(Map<String, dynamic> json) {
    return Tin(
      id:          (json['id'] as num).toInt(),
      tinNumber:   json['tinNumber']   as String? ?? '',
      status:      json['status']      as String?,
      issuedDate:  json['issuedDate']  as String?,
      expiryDate:  json['expiryDate']  as String?,
      taxpayerId:  json['taxpayerId'] != null
          ? (json['taxpayerId'] as num).toInt()
          : null,
    );
  }

  bool get isActive => status?.toUpperCase() == 'ACTIVE';

  // Format "2023-01-15" → "15 Jan 2023" for display
  String get formattedIssuedDate {
    if (issuedDate == null) return '—';
    try {
      final parts = issuedDate!.split('-');
      if (parts.length < 3) return issuedDate!;
      const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      final m = int.tryParse(parts[1]) ?? 0;
      return '${parts[2]} ${months[m]} ${parts[0]}';
    } catch (_) {
      return issuedDate!;
    }
  }
}
