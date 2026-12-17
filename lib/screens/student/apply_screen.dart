import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/application.dart';
import '../../models/student.dart';
import '../../services/app_exception.dart';
import '../../services/hostel_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/messages.dart';
import '../../utils/ui_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/common.dart';
import '../../widgets/section_header.dart';
import 'my_application_screen.dart';

/// Apply for Hostel (FR-02, FR-03). Only the Registration Number is
/// prefilled (read-only); the student fills in everything else.
class ApplyScreen extends StatefulWidget {
  final Student student;

  const ApplyScreen({super.key, required this.student});

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  // Text fields (all start empty)
  final _fullName = TextEditingController();
  final _fatherName = TextEditingController();
  final _cnic = TextEditingController();
  final _cgpa = TextEditingController();
  final _contact = TextEditingController();
  final _guardianName = TextEditingController();
  final _guardianContact = TextEditingController();
  final _homeCity = TextEditingController();
  final _address = TextEditingController();
  final _medical = TextEditingController();

  // Dropdowns (empty, except Room Type and Expected stay defaults)
  String? _gender;
  String? _department;
  int? _semester;
  String? _hostelPreference;
  String? _roomType = 'Shared';
  int? _expectedStay = 2;

  @override
  void dispose() {
    for (final c in [
      _fullName, _fatherName, _cnic, _cgpa, _contact, _guardianName,
      _guardianContact, _homeCity, _address, _medical,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final input = ApplicationInput(
      fullName: _fullName.text,
      fatherName: _fatherName.text,
      gender: _gender!,
      cnic: _cnic.text,
      department: _department!,
      semester: _semester!,
      cgpa: double.parse(_cgpa.text.trim()),
      hostelPreference: _hostelPreference!,
      roomType: _roomType!,
      expectedStay: _expectedStay!,
      contact: _contact.text,
      guardianName: _guardianName.text,
      guardianContact: _guardianContact.text,
      homeCity: _homeCity.text,
      permanentAddress: _address.text,
      medicalNeeds: _medical.text,
    );

    setState(() => _loading = true);
    try {
      await context
          .read<HostelService>()
          .submitApplication(studentId: widget.student.id, input: input);
      if (!mounted) return;
      showMessage(context, Messages.applicationSubmitted);
      // Show the new application (status Pending).
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => MyApplicationScreen(student: widget.student)));
    } on AppException catch (e) {
      if (mounted) showMessage(context, e.message);
    } catch (_) {
      if (mounted) showMessage(context, Messages.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ---- small builders to keep the form readable ----

  Widget _text(
    String key,
    String label,
    TextEditingController controller,
    String? Function(String?)? validator, {
    TextInputType? keyboard,
    String? hint,
    int maxLines = 1,
    bool optional = false,
  }) {
    return LabeledField(
      label: label,
      optional: optional,
      child: TextFormField(
        key: Key(key),
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        style: AppText.body,
        decoration: InputDecoration(hintText: hint),
        validator: validator,
      ),
    );
  }

  Widget _dropdown<T>(
    String key,
    String label,
    T? value,
    List<T> options,
    ValueChanged<T?> onChanged,
    String? Function(T?) validator, {
    String Function(T)? optionLabel,
    String hint = 'Select',
  }) {
    return LabeledField(
      label: label,
      child: DropdownButtonFormField<T>(
        key: Key(key),
        initialValue: value,
        isExpanded: true,
        style: AppText.body,
        dropdownColor: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        icon: const Icon(Icons.expand_more, color: AppColors.textMuted),
        hint: Text(hint, style: AppText.body.copyWith(color: AppColors.textMuted)),
        decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 11)),
        items: [
          for (final option in options)
            DropdownMenuItem(
              value: option,
              child: Text(optionLabel?.call(option) ?? '$option'),
            ),
        ],
        onChanged: onChanged,
        validator: validator,
      ),
    );
  }

  /// Two fields side by side.
  Widget _pair(Widget left, Widget right) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: AppSpacing.row),
          Expanded(child: right),
        ],
      );

  Widget _section(String title, List<Widget> fields) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title),
          Container(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.page, AppSpacing.page, 0),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: fields,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Apply for Hostel')),
      bottomNavigationBar: BottomActionBar(children: [
        FilledButton(
          key: const Key('submitButton'),
          onPressed: _loading ? null : _submit,
          child: _loading ? const ButtonSpinner() : const Text('Submit'),
        ),
      ]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.page),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PageHeader('Hostel application',
                  subtitle: 'All fields are required unless marked optional.'),
              _section('Personal', [
                LabeledField(
                  label: 'Registration Number',
                  child: TextFormField(
                    key: const Key('regNoField'),
                    initialValue: widget.student.regNo,
                    readOnly: true,
                    style: AppText.body.copyWith(color: AppColors.textSecondary),
                    decoration: const InputDecoration(
                      fillColor: AppColors.background,
                      suffixIcon: Icon(Icons.lock_outline, size: 18),
                    ),
                  ),
                ),
                _text('fullNameField', 'Full Name', _fullName,
                    requiredText(Messages.fullNameRequired)),
                _text('fatherNameField', "Father's Name", _fatherName,
                    requiredText(Messages.fatherNameRequired)),
                _dropdown<String>('genderField', 'Gender', _gender, genders,
                    (v) => setState(() => _gender = v),
                    requiredChoice(Messages.genderRequired)),
                _text('cnicField', 'CNIC', _cnic, validateCnic,
                    keyboard: TextInputType.number, hint: '12345-1234567-1'),
              ]),
              _section('Academic', [
                _dropdown<String>('departmentField', 'Department', _department,
                    departments, (v) => setState(() => _department = v),
                    requiredChoice(Messages.departmentRequired)),
                _pair(
                  _dropdown<int>('semesterField', 'Semester', _semester,
                      semesters, (v) => setState(() => _semester = v),
                      requiredChoice(Messages.semesterRequired)),
                  _text('cgpaField', 'CGPA', _cgpa, validateCgpa,
                      keyboard:
                          const TextInputType.numberWithOptions(decimal: true),
                      hint: '0.00 - 4.00'),
                ),
              ]),
              _section('Hostel', [
                _dropdown<String>('hostelPreferenceField', 'Hostel Preference',
                    _hostelPreference, hostelNames,
                    (v) => setState(() => _hostelPreference = v),
                    validateHostelPreference,
                    optionLabel: hostelLabel),
                _dropdown<String>('roomTypeField', 'Room Type', _roomType,
                    roomTypes, (v) => setState(() => _roomType = v),
                    requiredChoice(Messages.roomTypeRequired)),
                _dropdown<int>('expectedStayField',
                    'Expected stay (semesters)', _expectedStay, semesters,
                    (v) => setState(() => _expectedStay = v),
                    requiredChoice(Messages.expectedStayRequired)),
              ]),
              _section('Contact', [
                _text('contactField', 'Contact Number', _contact,
                    validateContactNumber,
                    keyboard: TextInputType.phone, hint: '03001234567'),
                _text('guardianNameField', 'Guardian Name', _guardianName,
                    requiredText(Messages.guardianNameRequired)),
                _text('guardianContactField', 'Guardian Contact',
                    _guardianContact,
                    requiredText(Messages.guardianContactRequired),
                    keyboard: TextInputType.phone),
                _text('homeCityField', 'Home City', _homeCity,
                    requiredText(Messages.homeCityRequired)),
                _text('addressField', 'Permanent Address', _address,
                    requiredText(Messages.addressRequired),
                    maxLines: 2),
              ]),
              _section('Other', [
                _text('medicalField', 'Medical / special needs', _medical, null,
                    maxLines: 3, optional: true),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
