import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/audits_notifier.dart';
import '../../../models/audit.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/info_row.dart';
import '../../../shared/widgets/app_snackbar.dart';

class AuditDetailScreen extends ConsumerWidget {
  final int    auditId;
  final Audit? initial;
  const AuditDetailScreen({super.key, required this.auditId, this.initial});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(auditDetailProvider(auditId));
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: Text(initial?.auditNumber ?? 'Audit Detail'),
      ),
      body: async.when(
        loading: () => initial != null
            ? _AuditBody(audit: initial!, ref: ref)
            : const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E))),
        error:   (e, _) => Center(child: Text('Could not load audit', style: TextStyle(color: Colors.grey.shade500))),
        data:    (a)    => _AuditBody(audit: a, ref: ref),
      ),
    );
  }
}

class _AuditBody extends StatelessWidget {
  final Audit  audit;
  final WidgetRef ref;
  const _AuditBody({required this.audit, required this.ref});

  // ── Respond bottom sheet ──────────────────────────────────────────────────
  void _showRespondSheet(BuildContext context) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) {
          bool saving = false;
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              left: 20, right: 20, top: 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Text('Submit Response', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                ]),
                const SizedBox(height: 14),
                TextFormField(
                  controller: ctrl,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: 'Your response to the tax office',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFDDE2E8))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFDDE2E8))),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: saving
                        ? null
                        : () async {
                            if (ctrl.text.trim().isEmpty) {
                              AppSnackbar.error(context, 'Response cannot be empty.');
                              return;
                            }
                            setState(() => saving = true);
                            final ok = await ref.read(auditsNotifierProvider.notifier)
                                .respond(audit.id, ctrl.text.trim());
                            Navigator.pop(ctx);
                            if (ok) {
                              AppSnackbar.success(context, 'Response submitted successfully');
                              ref.invalidate(auditDetailProvider(audit.id));
                            } else {
                              AppSnackbar.error(context, 'Could not submit response. Please try again.');
                            }
                          },
                    child: saving
                        ? const SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Submit Response'),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Upload document ───────────────────────────────────────────────────────
  Future<void> _uploadDoc(BuildContext context, ImageSource src) async {
    final picked = await ImagePicker().pickImage(source: src, imageQuality: 80);
    if (picked == null || !context.mounted) return;
    final ok = await ref.read(auditsNotifierProvider.notifier)
        .uploadDocument(audit.id, File(picked.path));
    if (!context.mounted) return;
    if (ok) {
      AppSnackbar.success(context, 'Document uploaded');
      ref.invalidate(auditDetailProvider(audit.id));
    } else {
      AppSnackbar.error(context, 'Upload failed. Please try again.');
    }
  }

  void _showUploadSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: Color(0xFF006B5E)),
              title: const Text('Take Photo'),
              onTap: () { Navigator.pop(context); _uploadDoc(context, ImageSource.camera); },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: Color(0xFF006B5E)),
              title: const Text('Choose from Gallery'),
              onTap: () { Navigator.pop(context); _uploadDoc(context, ImageSource.gallery); },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // ── Header card ────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: audit.isOverdue
                    ? [const Color(0xFFB71C1C), const Color(0xFFC62828)]
                    : [const Color(0xFF263238), const Color(0xFF37474F)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.manage_search, color: Colors.white, size: 28),
                  const SizedBox(width: 10),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(audit.auditNumber ?? 'Audit',
                        style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                    Text(audit.auditTypeLabel, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                  ]),
                  const Spacer(),
                  StatusBadge(status: audit.status ?? 'INITIATED'),
                ]),
                const SizedBox(height: 14),
                Row(children: [
                  const Icon(Icons.event, color: Colors.white54, size: 14),
                  const SizedBox(width: 5),
                  Text('Due: ${audit.formattedDueDate}',
                      style: TextStyle(
                        color: audit.isOverdue ? Colors.orangeAccent : Colors.white70,
                        fontSize: 12,
                        fontWeight: audit.isOverdue ? FontWeight.w600 : FontWeight.w400,
                      )),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── Description ───────────────────────────────────────────────────
          if (audit.description != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Icon(Icons.description_outlined, size: 14, color: Color(0xFF006B5E)),
                  SizedBox(width: 6),
                  Text('Notice from Tax Office',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF006B5E))),
                ]),
                const SizedBox(height: 10),
                Text(audit.description!, style: TextStyle(color: Colors.grey.shade700, fontSize: 13, height: 1.55)),
              ]),
            ),

          // ── Action buttons ────────────────────────────────────────────────
          if (audit.canRespond) ...[
            Row(children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.edit_note),
                  label: const Text('Respond'),
                  onPressed: () => _showRespondSheet(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.attach_file),
                  label: const Text('Upload Doc'),
                  onPressed: () => _showUploadSheet(context),
                ),
              ),
            ]),
            const SizedBox(height: 14),
          ],

          // ── Responses ─────────────────────────────────────────────────────
          if (audit.responses.isNotEmpty) ...[
            _SectionHeader(title: 'Responses (${audit.responses.length})', icon: Icons.chat_outlined),
            ...audit.responses.map((r) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.person_outline, size: 14, color: Color(0xFF006B5E)),
                  const SizedBox(width: 5),
                  Text(r.respondedBy ?? 'Taxpayer',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                  const Spacer(),
                  Text(r.formattedDate, style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
                ]),
                const SizedBox(height: 8),
                Text(r.responseText ?? '', style: TextStyle(color: Colors.grey.shade700, fontSize: 13, height: 1.5)),
                if (r.documents.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, children: r.documents.map((d) => Chip(
                    avatar: Icon(d.isPdf ? Icons.picture_as_pdf : Icons.image, size: 14),
                    label: Text(d.fileName ?? 'file',
                        style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: EdgeInsets.zero,
                  )).toList()),
                ],
              ]),
            )),
          ],

          // ── Attached documents ────────────────────────────────────────────
          if (audit.documents.isNotEmpty) ...[
            _SectionHeader(title: 'Attached Documents (${audit.documents.length})', icon: Icons.attach_file),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: audit.documents.map((d) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(d.isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
                      size: 16, color: d.isPdf ? const Color(0xFFC62828) : const Color(0xFF1565C0)),
                  const SizedBox(width: 6),
                  Text(d.fileName ?? 'file',
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis),
                ]),
              )).toList(),
            ),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String  title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Icon(icon, size: 15, color: const Color(0xFF006B5E)),
        const SizedBox(width: 6),
        Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF006B5E))),
      ]),
    );
  }
}
