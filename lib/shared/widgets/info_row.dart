import 'package:flutter/material.dart';

// ── InfoRow ───────────────────────────────────────────────────────────────────
// Displays a label + value pair (like Angular's detail view rows)
// Usage: InfoRow(label: 'NID', value: taxpayer.nid, icon: Icons.badge)
class InfoRow extends StatelessWidget {
  final String   label;
  final String?  value;
  final IconData? icon;
  final Widget?  trailing;

  const InfoRow({
    super.key,
    required this.label,
    this.value,
    this.icon,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 1, right: 10),
              child: Icon(icon, size: 16, color: const Color(0xFF006B5E)),
            ),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color:      Color(0xFF6B7A8D),
                    fontSize:   11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value?.isNotEmpty == true ? value! : '—',
                  style: const TextStyle(
                    color:      Color(0xFF1A2E3B),
                    fontSize:   14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// ── SectionCard ───────────────────────────────────────────────────────────────
// Groups related InfoRows into a titled card (like Bootstrap card with header)
// Usage:
//   SectionCard(
//     title: 'Personal Information',
//     icon: Icons.person,
//     rows: [InfoRow(...), InfoRow(...)],
//   )
class SectionCard extends StatelessWidget {
  final String        title;
  final IconData?     icon;
  final List<InfoRow> rows;

  const SectionCard({
    super.key,
    required this.title,
    required this.rows,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 15, color: const Color(0xFF006B5E)),
                  const SizedBox(width: 7),
                ],
                Text(
                  title,
                  style: const TextStyle(
                    fontSize:    13,
                    fontWeight:  FontWeight.w700,
                    color:       Color(0xFF006B5E),
                    letterSpacing: 0.1,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Rows with dividers between them
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount:        rows.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder:      (_, i) => rows[i],
            ),
          ),
        ],
      ),
    );
  }
}
