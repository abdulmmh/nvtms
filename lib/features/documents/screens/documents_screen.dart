import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../models/tax_document.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/app_snackbar.dart';

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  List<TaxDocument> _docs      = [];
  bool              _isLoading = true;
  bool              _isUploading = false;
  String? _selectedType;

  static const _docTypes = [
    ('NID',            'National ID (NID)'),
    ('TRADE_LICENSE',  'Trade License'),
    ('TAX_CERT',       'Tax Certificate'),
    ('BANK_STATEMENT', 'Bank Statement'),
    ('PASSPORT',       'Passport'),
    ('OTHER',          'Other'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final taxpayerId = ref.read(authNotifierProvider).user?.taxpayerId;
      if (taxpayerId == null) return;
      final dio      = ref.read(dioClientProvider);
      final response = await dio.get(
        '${ApiEndpoints.baseUrl}/documents',
        queryParameters: {'taxpayerId': taxpayerId},
      );
      final data = response.data;
      final list = data is List
          ? data
          : (data is Map && data['content'] is List ? data['content'] as List : []);
      setState(() {
        _docs      = list.map((e) => TaxDocument.fromJson(e as Map<String, dynamic>)).toList();
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _showUploadSheet() async {
    _selectedType = null;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) => _UploadSheet(
        docTypes: _docTypes,
        onUpload: _upload,
      ),
    );
  }

  Future<void> _upload(String docType, File file) async {
    setState(() => _isUploading = true);
    try {
      final taxpayerId = ref.read(authNotifierProvider).user?.taxpayerId;
      final dio        = ref.read(dioClientProvider);
      final formData   = FormData.fromMap({
        'file':         await MultipartFile.fromFile(file.path),
        'documentType': docType,
        'taxpayerId':   taxpayerId,
      });
      await dio.post('${ApiEndpoints.baseUrl}/documents/upload', data: formData);
      if (mounted) AppSnackbar.success(context, 'Document uploaded successfully');
      await _load();
    } catch (_) {
      if (mounted) AppSnackbar.error(context, 'Upload failed. Please try again.');
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('My Documents'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        icon: _isUploading
            ? const SizedBox(width: 18, height: 18,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : const Icon(Icons.upload_file),
        label: const Text('Upload'),
        onPressed: _isUploading ? null : _showUploadSheet,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E)))
          : RefreshIndicator(
              color: const Color(0xFF006B5E),
              onRefresh: _load,
              child: _docs.isEmpty
                  ? _EmptyState(onUpload: _showUploadSheet)
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      itemCount: _docs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _DocCard(doc: _docs[i]),
                    ),
            ),
    );
  }
}

// ── Upload Bottom Sheet ───────────────────────────────────────────────────────
class _UploadSheet extends StatefulWidget {
  final List<(String, String)> docTypes;
  final Future<void> Function(String, File) onUpload;
  const _UploadSheet({required this.docTypes, required this.onUpload});

  @override
  State<_UploadSheet> createState() => _UploadSheetState();
}

class _UploadSheetState extends State<_UploadSheet> {
  String? _selectedType;
  File?   _file;

  Future<void> _pick(ImageSource src) async {
    final picked = await ImagePicker().pickImage(source: src, imageQuality: 80);
    if (picked != null) setState(() => _file = File(picked.path));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          left: 20, right: 20, top: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Text('Upload Document', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const Spacer(),
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _selectedType,
            hint: const Text('Select document type'),
            items: widget.docTypes
                .map((t) => DropdownMenuItem(value: t.$1, child: Text(t.$2)))
                .toList(),
            onChanged: (v) => setState(() => _selectedType = v),
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFDDE2E8))),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 14),
          // File picker buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Camera'),
                  onPressed: () => _pick(ImageSource.camera),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Gallery'),
                  onPressed: () => _pick(ImageSource.gallery),
                ),
              ),
            ],
          ),
          if (_file != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: kGreen.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: kGreen.withValues(alpha: 0.3)),
              ),
              child: Row(children: [
                Icon(Icons.check_circle_outline, color: kGreen, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_file!.path.split('/').last,
                      style: TextStyle(color: kGreen, fontSize: 12),
                      overflow: TextOverflow.ellipsis),
                ),
              ]),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: (_selectedType == null || _file == null)
                  ? null
                  : () async {
                      Navigator.pop(context);
                      await widget.onUpload(_selectedType!, _file!);
                    },
              child: const Text('Upload'),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ── Document Card ─────────────────────────────────────────────────────────────
class _DocCard extends StatelessWidget {
  final TaxDocument doc;
  const _DocCard({required this.doc});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: (doc.isPdf ? kRed : kBlue).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              doc.isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
              color: doc.isPdf ? kRed : kBlue,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doc.fileName ?? 'Document',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1A2E3B)),
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 3),
                Text(doc.documentTypeLabel, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                const SizedBox(height: 3),
                Text(
                  '${doc.formattedDate}${doc.fileSizeLabel.isNotEmpty ? ' • ${doc.fileSizeLabel}' : ''}',
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                ),
              ],
            ),
          ),
          StatusBadge(status: doc.status ?? 'ACTIVE', small: true),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onUpload;
  const _EmptyState({required this.onUpload});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 14),
          Text('No documents uploaded yet', style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            icon: const Icon(Icons.upload_file),
            label: const Text('Upload Document'),
            onPressed: onUpload,
          ),
        ],
      ),
    );
  }
}
