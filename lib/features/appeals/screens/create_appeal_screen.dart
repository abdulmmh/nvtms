import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/appeals_notifier.dart';
import '../../../shared/widgets/app_snackbar.dart';

class CreateAppealScreen extends ConsumerStatefulWidget {
  const CreateAppealScreen({super.key});

  @override
  ConsumerState<CreateAppealScreen> createState() => _CreateAppealScreenState();
}

class _CreateAppealScreenState extends ConsumerState<CreateAppealScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _descCtrl  = TextEditingController();
  String? _appealType;
  bool    _isSaving = false;

  static const _appealTypes = [
    ('ITR',        'Income Tax Return'),
    ('VAT_RETURN', 'VAT Return'),
    ('AIT',        'Advance Income Tax'),
    ('TIN',        'TIN Decision'),
    ('PENALTY',    'Penalty'),
  ];

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_appealType == null) {
      AppSnackbar.error(context, 'Please select an appeal type.');
      return;
    }
    setState(() => _isSaving = true);
    final ok = await ref
        .read(appealsNotifierProvider.notifier)
        .createAppeal(_appealType!, _descCtrl.text.trim());
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (ok) {
      AppSnackbar.success(context, 'Appeal filed successfully');
      context.pop();
    } else {
      AppSnackbar.error(context, 'Could not file appeal. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('File New Appeal'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info banner
              Container(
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
                    Icon(Icons.info_outline, color: Color(0xFF1565C0), size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Appeals are reviewed by the tax office within 15 business days. '
                        'Provide clear and accurate information to support your case.',
                        style: TextStyle(
                            color: Color(0xFF1565C0), fontSize: 12, height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Appeal type
              const Text('Appeal Type',
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(0xFF1A2E3B))),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _appealType,
                hint: const Text('Select what you are appealing'),
                items: _appealTypes
                    .map((t) => DropdownMenuItem(
                          value: t.$1,
                          child: Text(t.$2),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _appealType = v),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon:
                      const Icon(Icons.category_outlined, size: 18),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: Color(0xFFDDE2E8)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: Color(0xFFDDE2E8)),
                  ),
                ),
                validator: (v) =>
                    v == null ? 'Please select an appeal type' : null,
              ),
              const SizedBox(height: 20),

              // Description
              const Text('Description / Grounds for Appeal',
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(0xFF1A2E3B))),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descCtrl,
                maxLines:   6,
                decoration: InputDecoration(
                  hintText:
                      'Clearly explain the reason for your appeal and provide any supporting details...',
                  filled:    true,
                  fillColor: Colors.white,
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: Color(0xFFDDE2E8)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: Color(0xFFDDE2E8)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                        color: Color(0xFF006B5E), width: 1.5),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Description is required';
                  }
                  if (v.trim().length < 20) {
                    return 'Please provide at least 20 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 28),

              // Submit
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.gavel),
                  label: Text(_isSaving ? 'Filing...' : 'Submit Appeal'),
                  onPressed: _isSaving ? null : _submit,
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
