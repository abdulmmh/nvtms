import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/vat_registration_notifier.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../../shared/widgets/app_snackbar.dart';

// Angular equivalent: VatRegistrationCreateComponent (3-step wizard)
// Simplified for mobile: single scrollable form with all required fields
class ApplyVatRegistrationScreen extends ConsumerStatefulWidget {
  const ApplyVatRegistrationScreen({super.key});

  @override
  ConsumerState<ApplyVatRegistrationScreen> createState() =>
      _ApplyVatRegistrationScreenState();
}

class _ApplyVatRegistrationScreenState
    extends ConsumerState<ApplyVatRegistrationScreen> {
  final _formKey       = GlobalKey<FormState>();
  final _turnoverCtrl  = TextEditingController();
  final _remarksCtrl   = TextEditingController();
  final _regDateCtrl   = TextEditingController();
  final _effDateCtrl   = TextEditingController();

  String? _vatCategory  = 'Standard';
  String? _returnPeriod = 'Monthly';

  // Angular vatCategoryOptions equivalents
  static const _categories = [
    ('Standard',   'Standard Rate (15%)'),
    ('Zero Rated', 'Zero Rated / Exempt'),
    ('Exempt',     'Exempt'),
    ('Special',    'Reduced Rate'),
  ];

  static const _periods = [
    ('Monthly',   'Monthly'),
    ('Quarterly', 'Quarterly'),
  ];

  @override
  void initState() {
    super.initState();
    // Default registration date = today
    final now = DateTime.now();
    _regDateCtrl.text =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _turnoverCtrl.dispose();
    _remarksCtrl.dispose();
    _regDateCtrl.dispose();
    _effDateCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final user       = ref.read(authNotifierProvider).user;
    final taxpayerId = user?.taxpayerId;
    if (taxpayerId == null) {
      AppSnackbar.error(context, 'Could not identify taxpayer. Please re-login.');
      return;
    }

    final double? turnover = double.tryParse(_turnoverCtrl.text.trim());
    final notifier = ref.read(vatRegistrationNotifierProvider.notifier);

    final ok = await notifier.apply(
      taxpayerId:       taxpayerId,
      vatCategory:      _vatCategory!,
      returnPeriod:     _returnPeriod!,
      registrationDate: _regDateCtrl.text.trim(),
      effectiveDate:    _effDateCtrl.text.trim().isEmpty ? null : _effDateCtrl.text.trim(),
      annualTurnover:   turnover,
      remarks:          _remarksCtrl.text.trim().isEmpty ? null : _remarksCtrl.text.trim(),
    );

    if (!mounted) return;
    if (ok) {
      AppSnackbar.success(context, 'VAT registration application submitted successfully');
      context.pop();
    } else {
      final err = ref.read(vatRegistrationNotifierProvider).error;
      AppSnackbar.error(context, err ?? 'Application failed. Please try again.');
      notifier.clearError();
    }
  }

  // Date picker helper
  Future<void> _pickDate(TextEditingController ctrl) async {
    final picked = await showDatePicker(
      context:     context,
      initialDate: DateTime.now(),
      firstDate:   DateTime(2000),
      lastDate:    DateTime(2040),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF1565C0)),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      ctrl.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting =
        ref.watch(vatRegistrationNotifierProvider.select((s) => s.isSubmitting));

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('Apply for VAT Registration'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 40),
          children: [
            // ── Info banner ────────────────────────────────────────────────
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0).withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: const Color(0xFF1565C0).withValues(alpha: 0.2)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline,
                      color: Color(0xFF1565C0), size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'After submission, a tax officer will review your application. '
                      'You will receive a notice with your BIN once approved. '
                      'Prepare your Trade License, TIN Certificate, and NID in advance.',
                      style: TextStyle(
                          color: Color(0xFF1565C0),
                          fontSize: 11,
                          height: 1.55),
                    ),
                  ),
                ],
              ),
            ),

            // ── VAT Classification ─────────────────────────────────────────
            _buildSection('VAT Classification', Icons.category_outlined, [
              _dropdown(
                label:   'VAT Category',
                value:   _vatCategory,
                items:   _categories,
                onChanged: (v) => setState(() => _vatCategory = v),
                required: true,
              ),
              const SizedBox(height: 14),
              _dropdown(
                label:   'Return Filing Period',
                value:   _returnPeriod,
                items:   _periods,
                onChanged: (v) => setState(() => _returnPeriod = v),
                required: true,
              ),
            ]),

            // ── Dates ──────────────────────────────────────────────────────
            _buildSection('Registration Dates', Icons.event_outlined, [
              _dateField(
                ctrl:     _regDateCtrl,
                label:    'Registration Date',
                required: true,
              ),
              const SizedBox(height: 14),
              _dateField(
                ctrl:  _effDateCtrl,
                label: 'Effective Date (optional)',
              ),
            ]),

            // ── Financial ─────────────────────────────────────────────────
            _buildSection('Financial Information', Icons.trending_up_outlined, [
              TextFormField(
                controller:   _turnoverCtrl,
                keyboardType: TextInputType.number,
                decoration: _inputDeco(
                  label: 'Annual Turnover (৳)',
                  icon:  Icons.account_balance_wallet_outlined,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null; // optional
                  if (double.tryParse(v.trim()) == null) return 'Enter a valid amount';
                  return null;
                },
              ),
            ]),

            // ── Remarks ───────────────────────────────────────────────────
            _buildSection('Additional Information', Icons.notes_outlined, [
              TextFormField(
                controller: _remarksCtrl,
                maxLines:   3,
                decoration: _inputDeco(
                  label: 'Remarks / Notes (optional)',
                  icon:  Icons.comment_outlined,
                ),
              ),
            ]),

            // ── Documents note ────────────────────────────────────────────
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.upload_file_outlined,
                      color: Colors.orange.shade700, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Documents Required',
                            style: TextStyle(
                                color: Colors.orange.shade700,
                                fontSize: 12,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(
                          'After approval, you will be asked to upload:\n'
                          '• Trade License\n'
                          '• TIN Certificate\n'
                          '• NID of Authorized Person',
                          style: TextStyle(
                              color: Colors.orange.shade700,
                              fontSize: 11,
                              height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Submit button ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: ElevatedButton.icon(
                icon: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.send_outlined),
                label: Text(isSubmitting
                    ? 'Submitting Application...'
                    : 'Submit Application'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: isSubmitting ? null : _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section wrapper ───────────────────────────────────────────────────────
  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(children: [
              Icon(icon, size: 15, color: const Color(0xFF1565C0)),
              const SizedBox(width: 7),
              Text(title,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1565C0))),
            ]),
          ),
          const Divider(height: 1),
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(children: children)),
        ],
      ),
    );
  }

  // ── Dropdown helper ───────────────────────────────────────────────────────
  Widget _dropdown({
    required String                label,
    required String?               value,
    required List<(String, String)> items,
    required ValueChanged<String?> onChanged,
    bool required = false,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: _inputDeco(label: label),
      items: items
          .map((t) => DropdownMenuItem(value: t.$1, child: Text(t.$2)))
          .toList(),
      onChanged: onChanged,
      validator: required
          ? (v) => v == null ? 'Please select a $label' : null
          : null,
    );
  }

  // ── Date field helper ─────────────────────────────────────────────────────
  Widget _dateField({
    required TextEditingController ctrl,
    required String label,
    bool required = false,
  }) {
    return TextFormField(
      controller: ctrl,
      readOnly:   true,
      onTap:      () => _pickDate(ctrl),
      decoration: _inputDeco(label: label, icon: Icons.calendar_today_outlined)
          .copyWith(suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18)),
      validator: required
          ? (v) => (v == null || v.isEmpty) ? '$label is required' : null
          : null,
    );
  }

  // ── Input decoration ──────────────────────────────────────────────────────
  InputDecoration _inputDeco({required String label, IconData? icon}) {
    return InputDecoration(
      labelText:  label,
      prefixIcon: icon != null ? Icon(icon, size: 18) : null,
      filled:     true,
      fillColor:  const Color(0xFFF4F6F9),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFDDE2E8))),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFDDE2E8))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: Color(0xFF1565C0), width: 1.5)),
    );
  }
}
