import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../auth/providers/auth_notifier.dart';
import '../providers/profile_notifier.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../models/taxpayer.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // Individual fields
  final _fullNameCtrl    = TextEditingController();
  final _nidCtrl         = TextEditingController();
  final _dobCtrl         = TextEditingController();
  final _nationalityCtrl = TextEditingController();
  String? _gender;

  // Business / Organization fields
  final _companyNameCtrl       = TextEditingController();
  final _regNumberCtrl         = TextEditingController();
  final _incorporationDateCtrl = TextEditingController();

  // Shared fields
  final _phoneCtrl    = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _divisionCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _thanaCtrl    = TextEditingController();
  final _addressCtrl  = TextEditingController();

  File? _pickedPhoto;
  bool  _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // Load profile if not already loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final taxpayerId = ref.read(authNotifierProvider).user?.taxpayerId;
      if (taxpayerId != null) {
        ref.read(profileNotifierProvider.notifier).loadProfile(taxpayerId);
      }
    });
  }

  void _populateForm(Taxpayer taxpayer) {
    if (_isInitialized) return;
    _isInitialized = true;

    _fullNameCtrl.text          = taxpayer.fullName    ?? '';
    _nidCtrl.text               = taxpayer.nid         ?? '';
    _dobCtrl.text               = taxpayer.dateOfBirth ?? '';
    _nationalityCtrl.text       = taxpayer.nationality ?? '';
    _gender                     = taxpayer.gender;
    _companyNameCtrl.text       = taxpayer.companyName        ?? '';
    _regNumberCtrl.text         = taxpayer.registrationNumber ?? '';
    _incorporationDateCtrl.text = taxpayer.incorporationDate  ?? '';
    _phoneCtrl.text             = taxpayer.phone    ?? '';
    _emailCtrl.text             = taxpayer.email    ?? '';
    _divisionCtrl.text          = taxpayer.division ?? '';
    _districtCtrl.text          = taxpayer.district ?? '';
    _thanaCtrl.text             = taxpayer.thana    ?? '';
    _addressCtrl.text           = taxpayer.address  ?? '';
  }

  @override
  void dispose() {
    for (final c in [
      _fullNameCtrl, _nidCtrl, _dobCtrl, _nationalityCtrl,
      _companyNameCtrl, _regNumberCtrl, _incorporationDateCtrl,
      _phoneCtrl, _emailCtrl, _divisionCtrl, _districtCtrl,
      _thanaCtrl, _addressCtrl,
    ]) { c.dispose(); }
    super.dispose();
  }

  // ── Photo picker ──────────────────────────────────────────────────────────
  Future<void> _pickPhoto() async {
    final source = await _showPhotoSourceSheet();
    if (source == null) return;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source:       source,
        imageQuality: 80,
        maxWidth:     800,
      );
      if (picked != null) setState(() => _pickedPhoto = File(picked.path));
    } catch (_) {
      if (mounted) AppSnackbar.error(context, 'Could not access camera/gallery.');
    }
  }

  Future<ImageSource?> _showPhotoSourceSheet() {
    return showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading:  const Icon(Icons.camera_alt_outlined, color: Color(0xFF006B5E)),
              title:    const Text('Take Photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading:  const Icon(Icons.photo_library_outlined, color: Color(0xFF006B5E)),
              title:    const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  // ── Save ──────────────────────────────────────────────────────────────────
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final taxpayer   = ref.read(profileNotifierProvider).taxpayer;
    final notifier   = ref.read(profileNotifierProvider.notifier);
    final taxpayerId = taxpayer?.id;
    if (taxpayerId == null) return;

    // Upload photo first if changed
    if (_pickedPhoto != null) {
      final ok = await notifier.uploadPhoto(taxpayerId, _pickedPhoto!);
      if (!ok && mounted) {
        AppSnackbar.error(context, 'Photo upload failed, but profile will still save.');
      }
    }

    final category = taxpayer?.categoryLabel ?? 'Individual';
    final data     = _buildPayload(category);
    final success  = await notifier.updateProfile(taxpayerId, data);

    if (!mounted) return;
    if (success) {
      AppSnackbar.success(context, 'Profile updated successfully');
      context.pop();
    } else {
      final error = ref.read(profileNotifierProvider).error;
      AppSnackbar.error(context, error ?? 'Save failed.');
      notifier.clearError();
    }
  }

  Map<String, dynamic> _buildPayload(String category) {
    final common = {
      'phone':    _phoneCtrl.text.trim(),
      'email':    _emailCtrl.text.trim(),
      'division': _divisionCtrl.text.trim(),
      'district': _districtCtrl.text.trim(),
      'thana':    _thanaCtrl.text.trim(),
      'address':  _addressCtrl.text.trim(),
    };
    if (category == 'Individual') {
      return {
        ...common,
        'fullName':    _fullNameCtrl.text.trim(),
        'nid':         _nidCtrl.text.trim(),
        'dateOfBirth': _dobCtrl.text.trim(),
        'gender':      _gender,
        'nationality': _nationalityCtrl.text.trim(),
      };
    }
    return {
      ...common,
      'companyName':        _companyNameCtrl.text.trim(),
      'registrationNumber': _regNumberCtrl.text.trim(),
      'incorporationDate':  _incorporationDateCtrl.text.trim(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileNotifierProvider);

    // Populate form once taxpayer is loaded
    if (state.taxpayer != null) _populateForm(state.taxpayer!);

    final category = state.taxpayer?.categoryLabel ?? 'Individual';
    final isSaving = state.isSaving || state.isUploadingPhoto;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('Edit Profile'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: isSaving ? null : _save,
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Save',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E)))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 40),
                children: [
                  // ── Photo ─────────────────────────────────────────────────
                  _buildPhotoSection(state.taxpayer),
                  const SizedBox(height: 16),

                  // ── Personal / Company fields ──────────────────────────────
                  if (category == 'Individual') ...[
                    _buildSection('Personal Information', Icons.person_outlined, [
                      _field(_fullNameCtrl, 'Full Name',     required: true, icon: Icons.badge_outlined),
                      _field(_nidCtrl,      'NID Number',    required: true, icon: Icons.credit_card),
                      _field(_dobCtrl,      'Date of Birth', hint: 'YYYY-MM-DD', icon: Icons.calendar_today_outlined),
                      _genderDropdown(),
                      _field(_nationalityCtrl, 'Nationality', icon: Icons.flag_outlined),
                    ]),
                  ] else ...[
                    _buildSection(
                      category == 'Business' ? 'Business Information' : 'Organization Information',
                      Icons.business_outlined,
                      [
                        _field(_companyNameCtrl,       'Company Name',        required: true),
                        _field(_regNumberCtrl,          'Registration Number', required: true),
                        _field(_incorporationDateCtrl,  'Incorporation Date',  hint: 'YYYY-MM-DD', icon: Icons.calendar_today_outlined),
                      ],
                    ),
                  ],

                  // ── Contact ───────────────────────────────────────────────
                  _buildSection('Contact Information', Icons.contacts_outlined, [
                    _field(_emailCtrl, 'Email',       keyboardType: TextInputType.emailAddress, icon: Icons.email_outlined),
                    _field(_phoneCtrl, 'Phone Number', keyboardType: TextInputType.phone,       icon: Icons.phone_outlined),
                  ]),

                  // ── Address ───────────────────────────────────────────────
                  _buildSection('Address', Icons.location_on_outlined, [
                    _field(_divisionCtrl, 'Division'),
                    _field(_districtCtrl, 'District'),
                    _field(_thanaCtrl,    'Thana / Upazila'),
                    _field(_addressCtrl,  'Street Address', maxLines: 2),
                  ]),

                  // ── Save button ───────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: ElevatedButton(
                      onPressed: isSaving ? null : _save,
                      child: isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text('Save Changes'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // ── Photo section ─────────────────────────────────────────────────────────
  Widget _buildPhotoSection(dynamic taxpayer) {
    final hasPickedPhoto = _pickedPhoto != null;
    final hasServerPhoto = taxpayer?.photoPath != null &&
        (taxpayer!.photoPath as String).isNotEmpty;
    final initial = taxpayer?.displayName?.isNotEmpty == true
        ? (taxpayer!.displayName as String)[0].toUpperCase()
        : 'T';

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          GestureDetector(
            onTap: _pickPhoto,
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: const Color(0xFF006B5E).withValues(alpha: 0.12),
                  backgroundImage: hasPickedPhoto
                      ? FileImage(_pickedPhoto!) as ImageProvider
                      : hasServerPhoto
                          ? NetworkImage(
                              '${ApiEndpoints.baseUrl}/files/${taxpayer!.photoPath}',
                            )
                          : null,
                  child: (!hasPickedPhoto && !hasServerPhoto)
                      ? Text(
                          initial,
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF006B5E),
                          ),
                        )
                      : null,
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Color(0xFF006B5E),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: _pickPhoto,
            child: const Text(
              'Change Photo',
              style: TextStyle(color: Color(0xFF006B5E), fontSize: 13),
            ),
          ),
        ],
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
            child: Row(
              children: [
                Icon(icon, size: 15, color: const Color(0xFF006B5E)),
                const SizedBox(width: 7),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700,
                    color: Color(0xFF006B5E),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  // ── Text field helper ─────────────────────────────────────────────────────
  Widget _field(
    TextEditingController ctrl,
    String label, {
    bool          required    = false,
    String?       hint,
    IconData?     icon,
    TextInputType keyboardType = TextInputType.text,
    int           maxLines    = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller:   ctrl,
        keyboardType: keyboardType,
        maxLines:     maxLines,
        decoration: InputDecoration(
          labelText:  label,
          hintText:   hint,
          prefixIcon: icon != null ? Icon(icon, size: 18) : null,
        ),
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? '$label is required' : null
            : null,
      ),
    );
  }

  // ── Gender dropdown ───────────────────────────────────────────────────────
  Widget _genderDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: _gender,
        decoration: const InputDecoration(
          labelText:  'Gender',
          prefixIcon: Icon(Icons.wc_outlined, size: 18),
        ),
        items: ['Male', 'Female', 'Other']
            .map((g) => DropdownMenuItem(value: g, child: Text(g)))
            .toList(),
        onChanged: (v) => setState(() => _gender = v),
      ),
    );
  }
}
