import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/lang/app_strings.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/theme/wasl_colors.dart';

import '../../../login/data/models/sign_up_request.dart';
import '../../../login/presentation/cubit/login_cubit.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/lang/ui_strings.dart';
import '../../../../core/di/dependencies.dart';

class OrgAddCaseView extends StatefulWidget {
  const OrgAddCaseView({super.key});

  @override
  State<OrgAddCaseView> createState() => _OrgAddCaseViewState();
}

class _OrgAddCaseViewState extends State<OrgAddCaseView> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  // Step 1 - owner
  final _ownerName = TextEditingController();
  final _nationalId = TextEditingController();
  final _phone = TextEditingController();
  Gender? _gender;
  DateTime? _dateOfBirth;
  final _dateOfBirthText = TextEditingController();
  String? _maritalStatus;

  // Step 2 - family
  final _familySize = TextEditingController();
  final _childrenCount = TextEditingController();
  final _workingMembers = TextEditingController();
  final _monthlyIncome = TextEditingController();
  String? _incomeSource;
  String? _governorateId;
  String? _areaId;
  final _address = TextEditingController();

  // Step 3 - case
  String? _caseType;
  final _caseTitle = TextEditingController();
  final _caseDescription = TextEditingController();
  String? _needLevel;

  // Step 4 - needs
  String? _aidType;
  final _needDescription = TextEditingController();
  final _requiredQuantity = TextEditingController();
  final _estimatedCost = TextEditingController();
  final _additionalNotes = TextEditingController();

  // Step 5 - documents
  XFile? _nationalIdImage;
  final List<XFile> _additionalDocs = <XFile>[];

  int _step = 0;
  static const int _totalSteps = 5;
  bool _submitting = false;

  @override
  void dispose() {
    _ownerName.dispose();
    _nationalId.dispose();
    _phone.dispose();
    _dateOfBirthText.dispose();
    _familySize.dispose();
    _childrenCount.dispose();
    _workingMembers.dispose();
    _monthlyIncome.dispose();
    _address.dispose();
    _caseTitle.dispose();
    _caseDescription.dispose();
    _needDescription.dispose();
    _requiredQuantity.dispose();
    _estimatedCost.dispose();
    _additionalNotes.dispose();
    super.dispose();
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 30),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null && mounted) {
      _dateOfBirth = picked;
      _dateOfBirthText.text =
          '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      setState(() {});
    }
  }

  Future<void> _pickNationalIdImage() async {
    final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file != null && mounted) {
      setState(() => _nationalIdImage = file);
    }
  }

  Future<void> _pickAdditionalDocs() async {
    final ui = context.uiNow;
    final remaining = 3 - _additionalDocs.length;
    if (remaining <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ui.caseMaxFilesError)),
      );
      return;
    }
    final files = await _picker.pickMultiImage(imageQuality: 85);
    if (files.isEmpty || !mounted) return;
    setState(() {
      for (final f in files) {
        if (_additionalDocs.length < 3) _additionalDocs.add(f);
      }
    });
    if (files.length > remaining && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ui.caseMaxFilesError)),
      );
    }
  }

  bool _validateCurrent() {
    if (!_formKey.currentState!.validate()) return false;
    final ui = context.uiNow;
    // Extra checks for chip/choice fields.
    switch (_step) {
      case 0:
        if (_gender == null) {
          _showError(ui.caseRequiredField);
          return false;
        }
        if (_dateOfBirth == null) {
          _showError(ui.caseRequiredField);
          return false;
        }
        if (_maritalStatus == null || _maritalStatus!.isEmpty) {
          _showError(ui.caseRequiredField);
          return false;
        }
        break;
      case 1:
        if (_incomeSource == null || _incomeSource!.isEmpty) {
          _showError(ui.caseRequiredField);
          return false;
        }
        if (_governorateId == null || _governorateId!.isEmpty) {
          _showError(ui.caseRequiredField);
          return false;
        }
        if (_areaId == null || _areaId!.isEmpty) {
          _showError(ui.caseRequiredField);
          return false;
        }
        break;
      case 2:
        if (_caseType == null || _caseType!.isEmpty) {
          _showError(ui.caseRequiredField);
          return false;
        }
        if (_needLevel == null || _needLevel!.isEmpty) {
          _showError(ui.caseRequiredField);
          return false;
        }
        break;
      case 3:
        if (_aidType == null || _aidType!.isEmpty) {
          _showError(ui.caseRequiredField);
          return false;
        }
        break;
      case 4:
        final ui2 = context.uiNow;
        if (_nationalIdImage == null) {
          _showError(ui2.caseRequiredImage);
          return false;
        }
        break;
    }
    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: WaslColors.error),
    );
  }

  void _next() {
    if (!_validateCurrent()) return;
    if (_step < _totalSteps - 1) {
      setState(() => _step++);
    }
  }

  void _back() {
    if (_step > 0) setState(() => _step--);
  }

  Future<void> _submit() async {
    if (!_validateCurrent()) return;
    final ui = context.uiNow;
    setState(() => _submitting = true);
    try {
      final authMode = context.read<AuthMode>();
      if (!authMode.useFirebase) {
        // Demo mode: keep the previous simulated persistence.
        await Future.delayed(const Duration(milliseconds: 600));
      } else {
        final user = context.read<LoginCubit>().state.user;
        final uid = user?.uid;
        // Fall back to the user's uid when no org claim is present, so cases
        // created in Firebase mode are still owned and visible to their creator.
        final orgId = user?.orgId ?? uid;

        // Upload attached documents. Prefer Cloudinary when configured; otherwise
        // fall back to embedding the bytes as a data URL so they still persist
        // in Firestore instead of being dropped.
        String? nationalIdImageUrl;
        String? nationalIdImagePublicId;
        final additionalDocUrls = <String>[];
        final additionalDocPublicIds = <String>[];
        if (_nationalIdImage != null) {
          if (AppConfig.cloudinaryConfigured) {
            final upload = await CloudinaryService().uploadImage(_nationalIdImage!);
            nationalIdImageUrl = upload.url;
            nationalIdImagePublicId = upload.publicId;
          } else {
            final bytes = await _nationalIdImage!.readAsBytes();
            nationalIdImageUrl =
                'data:image/jpeg;base64,${base64Encode(bytes)}';
          }
        }
        for (final file in _additionalDocs) {
          if (AppConfig.cloudinaryConfigured) {
            final upload = await CloudinaryService().uploadImage(file);
            additionalDocUrls.add(upload.url);
            additionalDocPublicIds.add(upload.publicId);
          } else {
            final bytes = await file.readAsBytes();
            additionalDocUrls.add('data:image/jpeg;base64,${base64Encode(bytes)}');
          }
        }

        final phoneDigits = _phone.text.replaceAll(RegExp(r'\D'), '');
        final phoneLast4 = phoneDigits.length >= 4
            ? phoneDigits.substring(phoneDigits.length - 4)
            : '';
        final phoneMasked = phoneLast4.isEmpty ? '' : '•••••••$phoneLast4';

        String dateOnly(DateTime date) =>
            '${date.year.toString().padLeft(4, '0')}-'
            '${date.month.toString().padLeft(2, '0')}-'
            '${date.day.toString().padLeft(2, '0')}';

        final estimatedCost = double.tryParse(_estimatedCost.text.trim()) ?? 0;

        // Arabic labels for stored choice values (for clarity in Firebase).
        String labelFor(List<_Option> options, String? id) {
          if (id == null) return '';
          for (final o in options) {
            if (o.id == id) return o.ar;
          }
          return id;
        }

        final needLevelLabel = switch (_needLevel) {
          'urgent' => 'عاجلة',
          'medium' => 'متوسطة',
          'normal' => 'عادية',
          _ => _needLevel ?? '',
        };
        final maritalStatusLabel = switch (_maritalStatus) {
          'married' => 'متزوج',
          'single' => 'أعزب',
          'widowed' => 'أرمل',
          'divorced' => 'مطلق',
          _ => _maritalStatus ?? '',
        };
        final genderLabel = _gender == Gender.male ? 'ذكر' : (_gender == Gender.female ? 'أنثى' : '');
        final governorateLabel = labelFor(_governorates, _governorateId);
        final areaLabel = _governorateId == null
            ? ''
            : labelFor(_areasByGovernorate[_governorateId] ?? const <_Option>[], _areaId);
        final caseTypeLabel = labelFor(_caseTypes, _caseType);
        final aidTypeLabel = labelFor(_aidTypes, _aidType);
        final incomeSourceLabel = labelFor(_incomeSources, _incomeSource);

        final householdData = <String, dynamic>{
          'ownerOrgId': orgId,
          'status': 'active',
          'familySize': int.tryParse(_familySize.text.trim()) ?? 0,
          'childrenCount': int.tryParse(_childrenCount.text.trim()) ?? 0,
          'workingMembers': int.tryParse(_workingMembers.text.trim()) ?? 0,
          'monthlyIncome': double.tryParse(_monthlyIncome.text.trim()) ?? 0,
          'incomeSource': _incomeSource,
          'address': <String, dynamic>{
            'governorate': _governorateId,
            'area': _areaId,
            'details': _address.text.trim(),
          },
          'owner': <String, dynamic>{
            'fullName': _ownerName.text.trim(),
            'nationalIdLast4': _nationalId.text.trim().length >= 4
                ? _nationalId.text.trim().substring(_nationalId.text.trim().length - 4)
                : null,
            'nationalIdMasked': _nationalId.text.trim().isEmpty
                ? null
                : '••••••••••${_nationalId.text.trim().length >= 4 ? _nationalId.text.trim().substring(_nationalId.text.trim().length - 4) : ''}',
            'phoneMasked': phoneMasked,
            'phoneLast4': phoneLast4,
            'gender': _gender?.backendValue,
            'dateOfBirth': _dateOfBirth == null ? null : dateOnly(_dateOfBirth!),
            'maritalStatus': _maritalStatus,
          },
          'case': <String, dynamic>{
            'type': _caseType,
            'title': _caseTitle.text.trim(),
            'description': _caseDescription.text.trim(),
            'needLevel': _needLevel,
          },
          'need': <String, dynamic>{
            'aidType': _aidType,
            'description': _needDescription.text.trim(),
            'requiredQuantity':
                double.tryParse(_requiredQuantity.text.trim()),
            'estimatedCost': estimatedCost,
            'additionalNotes': _additionalNotes.text.trim(),
          },
          'documents': <String, dynamic>{
            'nationalIdImage': nationalIdImageUrl,
            'nationalIdImagePublicId': nationalIdImagePublicId,
            'additionalDocs': additionalDocUrls,
            'additionalDocsPublicIds': additionalDocPublicIds,
          },
          'labels': <String, dynamic>{
            'gender': genderLabel,
            'maritalStatus': maritalStatusLabel,
            'governorate': governorateLabel,
            'area': areaLabel,
            'caseType': caseTypeLabel,
            'aidType': aidTypeLabel,
            'incomeSource': incomeSourceLabel,
            'needLevel': needLevelLabel,
          },
          'createdBy': uid,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };

        final db = FirebaseFirestore.instance;
        final householdRef = await db.collection('households').add(householdData);

        final publicCaseData = <String, dynamic>{
          'needId': householdRef.id,
          'title': _caseTitle.text.trim(),
          'category': _caseType,
          'categoryLabel': caseTypeLabel,
          'governorate': _governorateId,
          'governorateLabel': governorateLabel,
          'area': _areaId,
          'areaLabel': areaLabel,
          'needLevel': _needLevel,
          'needLevelLabel': needLevelLabel,
          'requiredAmount': estimatedCost,
          'collectedAmount': 0,
          'remainingAmount': estimatedCost,
          'acceptingDonations': true,
          'story': _caseDescription.text.trim(),
          'coverUrl': nationalIdImageUrl,
          'status': 'published',
          'publishedAt': FieldValue.serverTimestamp(),
          'publishedBy': uid,
          'orgId': orgId,
          'createdAt': FieldValue.serverTimestamp(),
        };
        await db.collection('publicCases').add(publicCaseData);
      }

      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ui.caseSuccess), backgroundColor: WaslColors.primary),
      );
      _resetForm();
    } catch (error) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          backgroundColor: WaslColors.error,
        ),
      );
    }
  }

  void _resetForm() {
    _ownerName.clear();
    _nationalId.clear();
    _phone.clear();
    _gender = null;
    _dateOfBirth = null;
    _dateOfBirthText.clear();
    _maritalStatus = null;
    _familySize.clear();
    _childrenCount.clear();
    _workingMembers.clear();
    _monthlyIncome.clear();
    _incomeSource = null;
    _governorateId = null;
    _areaId = null;
    _address.clear();
    _caseType = null;
    _caseTitle.clear();
    _caseDescription.clear();
    _needLevel = null;
    _aidType = null;
    _needDescription.clear();
    _requiredQuantity.clear();
    _estimatedCost.clear();
    _additionalNotes.clear();
    _nationalIdImage = null;
    _additionalDocs.clear();
    setState(() => _step = 0);
  }

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final strings = context.strings;
    final isArabic = strings.isArabic;

    final stepTitles = [
      ui.caseStepOwner,
      ui.caseStepFamily,
      ui.caseStepCase,
      ui.caseStepNeeds,
      ui.caseStepDocs,
    ];

    return Scaffold(
      backgroundColor: WaslColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    ui.orgAddCaseTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: WaslColors.text,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _StepIndicator(current: _step, total: _totalSteps, titles: stepTitles),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Form(
                  key: _formKey,
                  child: _buildStep(ui, strings, isArabic),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  if (_step > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _submitting ? null : _back,
                        child: Text(ui.caseBack),
                      ),
                    ),
                  if (_step > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _submitting
                          ? null
                          : (_step < _totalSteps - 1 ? _next : _submit),
                      child: _submitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(_step < _totalSteps - 1 ? ui.caseNext : ui.caseSubmit),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(UiStrings ui, AppStrings strings, bool isArabic) {
    switch (_step) {
      case 0:
        return _buildOwnerStep(ui, strings, isArabic);
      case 1:
        return _buildFamilyStep(ui, strings, isArabic);
      case 2:
        return _buildCaseStep(ui, strings, isArabic);
      case 3:
        return _buildNeedsStep(ui, strings, isArabic);
      default:
        return _buildDocsStep(ui, strings, isArabic);
    }
  }

  Widget _buildOwnerStep(UiStrings ui, AppStrings strings, bool isArabic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _label(ui.caseOwnerName),
        TextFormField(
          controller: _ownerName,
          decoration: const InputDecoration(),
          validator: _required,
        ),
        const SizedBox(height: 12),
        _label(ui.caseNationalId),
        TextFormField(
          controller: _nationalId,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(),
          validator: (v) {
            final digits = v?.replaceAll(RegExp(r'\D'), '') ?? '';
            if (digits.isEmpty) return ui.caseRequiredField;
            if (digits.length != 14) return ui.caseInvalidNationalId;
            return null;
          },
        ),
        const SizedBox(height: 12),
        _label(ui.casePhone),
        TextFormField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(),
          validator: (v) {
            final digits = v?.replaceAll(RegExp(r'\D'), '') ?? '';
            if (digits.isEmpty) return ui.caseRequiredField;
            if (digits.length < 9) return ui.caseInvalidPhone;
            return null;
          },
        ),
        const SizedBox(height: 12),
        _label(ui.caseGender),
        FormField<Gender>(
          validator: (_) => _gender == null ? ui.caseRequiredField : null,
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(strings.male),
                    selected: _gender == Gender.male,
                    onSelected: (_) => setState(() => _gender = Gender.male),
                  ),
                  ChoiceChip(
                    label: Text(strings.female),
                    selected: _gender == Gender.female,
                    onSelected: (_) => setState(() => _gender = Gender.female),
                  ),
                ],
              ),
              if (field.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(field.errorText ?? '', style: const TextStyle(color: WaslColors.error, fontSize: 12)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _label(ui.caseDateOfBirth),
        TextFormField(
          controller: _dateOfBirthText,
          readOnly: true,
          onTap: _pickDateOfBirth,
          decoration: InputDecoration(suffixIcon: const Icon(Icons.calendar_today_outlined)),
          validator: (_) => _dateOfBirth == null ? ui.caseRequiredField : null,
        ),
        const SizedBox(height: 12),
        _label(ui.caseMaritalStatus),
        DropdownButtonFormField<String>(
          initialValue: _maritalStatus,
          items: [
            DropdownMenuItem(value: 'married', child: Text(ui.caseMarried)),
            DropdownMenuItem(value: 'single', child: Text(ui.caseSingle)),
            DropdownMenuItem(value: 'widowed', child: Text(ui.caseWidowed)),
            DropdownMenuItem(value: 'divorced', child: Text(ui.caseDivorced)),
          ],
          onChanged: (v) => setState(() => _maritalStatus = v),
          validator: (v) => (v == null || v.isEmpty) ? ui.caseRequiredField : null,
        ),
      ],
    );
  }

  Widget _buildFamilyStep(UiStrings ui, AppStrings strings, bool isArabic) {
    final governorates = _governorates;
    final areas = _areasByGovernorate[_governorateId] ?? const <_Option>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _label(ui.caseFamilySize),
        TextFormField(
          controller: _familySize,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(),
          validator: _numberRequired,
        ),
        const SizedBox(height: 12),
        _label(ui.caseChildrenCount),
        TextFormField(
          controller: _childrenCount,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(),
          validator: _numberRequired,
        ),
        const SizedBox(height: 12),
        _label(ui.caseWorkingMembers),
        TextFormField(
          controller: _workingMembers,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(),
          validator: _numberRequired,
        ),
        const SizedBox(height: 12),
        _label(ui.caseMonthlyIncome),
        TextFormField(
          controller: _monthlyIncome,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(),
          validator: _numberRequired,
        ),
        const SizedBox(height: 12),
        _label(ui.caseIncomeSource),
        DropdownButtonFormField<String>(
          initialValue: _incomeSource,
          items: [
            for (final o in _incomeSources)
              DropdownMenuItem(value: o.id, child: Text(o.label(isArabic))),
          ],
          onChanged: (v) => setState(() => _incomeSource = v),
          validator: (v) => (v == null || v.isEmpty) ? ui.caseRequiredField : null,
        ),
        const SizedBox(height: 12),
        _label(ui.caseGovernorate),
        DropdownButtonFormField<String>(
          initialValue: _governorateId,
          items: [
            for (final o in governorates)
              DropdownMenuItem(value: o.id, child: Text(o.label(isArabic))),
          ],
          onChanged: (v) => setState(() {
            _governorateId = v;
            _areaId = null;
          }),
          validator: (v) => (v == null || v.isEmpty) ? ui.caseRequiredField : null,
        ),
        const SizedBox(height: 12),
        _label(ui.caseCity),
        DropdownButtonFormField<String>(
          initialValue: _areaId,
          items: [
            for (final o in areas)
              DropdownMenuItem(value: o.id, child: Text(o.label(isArabic))),
          ],
          onChanged: (v) => setState(() => _areaId = v),
          validator: (v) => (v == null || v.isEmpty) ? ui.caseRequiredField : null,
        ),
        const SizedBox(height: 12),
        _label(ui.caseAddress),
        TextFormField(
          controller: _address,
          maxLines: 2,
          decoration: const InputDecoration(),
          validator: _required,
        ),
      ],
    );
  }

  Widget _buildCaseStep(UiStrings ui, AppStrings strings, bool isArabic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _label(ui.caseType),
        DropdownButtonFormField<String>(
          initialValue: _caseType,
          items: [
            for (final o in _caseTypes)
              DropdownMenuItem(value: o.id, child: Text(o.label(isArabic))),
          ],
          onChanged: (v) => setState(() => _caseType = v),
          validator: (v) => (v == null || v.isEmpty) ? ui.caseRequiredField : null,
        ),
        const SizedBox(height: 12),
        _label(ui.caseTitle),
        TextFormField(
          controller: _caseTitle,
          decoration: const InputDecoration(),
          validator: _required,
        ),
        const SizedBox(height: 12),
        _label(ui.caseDescription),
        TextFormField(
          controller: _caseDescription,
          maxLines: 4,
          decoration: const InputDecoration(),
          validator: _required,
        ),
        const SizedBox(height: 12),
        _label(ui.caseNeedLevel),
        FormField<String>(
          validator: (_) => _needLevel == null ? ui.caseRequiredField : null,
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(ui.caseNeedUrgent),
                    selected: _needLevel == 'urgent',
                    onSelected: (_) => setState(() => _needLevel = 'urgent'),
                  ),
                  ChoiceChip(
                    label: Text(ui.caseNeedMedium),
                    selected: _needLevel == 'medium',
                    onSelected: (_) => setState(() => _needLevel = 'medium'),
                  ),
                  ChoiceChip(
                    label: Text(ui.caseNeedNormal),
                    selected: _needLevel == 'normal',
                    onSelected: (_) => setState(() => _needLevel = 'normal'),
                  ),
                ],
              ),
              if (field.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(field.errorText ?? '', style: const TextStyle(color: WaslColors.error, fontSize: 12)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNeedsStep(UiStrings ui, AppStrings strings, bool isArabic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _label(ui.caseAidType),
        DropdownButtonFormField<String>(
          initialValue: _aidType,
          items: [
            for (final o in _aidTypes)
              DropdownMenuItem(value: o.id, child: Text(o.label(isArabic))),
          ],
          onChanged: (v) => setState(() => _aidType = v),
          validator: (v) => (v == null || v.isEmpty) ? ui.caseRequiredField : null,
        ),
        const SizedBox(height: 12),
        _label(ui.caseNeedDescription),
        TextFormField(
          controller: _needDescription,
          maxLines: 3,
          decoration: const InputDecoration(),
          validator: _required,
        ),
        const SizedBox(height: 12),
        _label(ui.caseRequiredQuantity),
        TextFormField(
          controller: _requiredQuantity,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(),
          validator: _numberRequired,
        ),
        const SizedBox(height: 12),
        _label(ui.caseEstimatedCost),
        TextFormField(
          controller: _estimatedCost,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(),
          validator: _numberRequired,
        ),
        const SizedBox(height: 12),
        _label(ui.caseAdditionalNotes),
        TextFormField(
          controller: _additionalNotes,
          maxLines: 3,
          decoration: const InputDecoration(),
        ),
      ],
    );
  }

  Widget _buildDocsStep(UiStrings ui, AppStrings strings, bool isArabic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _label(ui.caseNationalIdImage),
        _ImagePickerBox(
          file: _nationalIdImage,
          label: ui.casePickImage,
          onPick: _pickNationalIdImage,
          onRemove: () => setState(() => _nationalIdImage = null),
          removeLabel: ui.caseRemove,
        ),
        const SizedBox(height: 6),
        if (_nationalIdImage == null)
          Text(ui.caseRequiredImage, style: const TextStyle(color: WaslColors.error, fontSize: 12)),
        const SizedBox(height: 16),
        _label(ui.caseAdditionalDocs),
        Text(ui.caseMaxFiles, style: const TextStyle(color: WaslColors.muted, fontSize: 12)),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _pickAdditionalDocs,
          icon: const Icon(Icons.attach_file),
          label: Text(ui.casePickDocs),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (int i = 0; i < _additionalDocs.length; i++)
              _DocChip(
                file: _additionalDocs[i],
                onRemove: () => setState(() => _additionalDocs.removeAt(i)),
              ),
          ],
        ),
      ],
    );
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? context.uiNow.caseRequiredField : null;

  String? _numberRequired(String? v) {
    final ui = context.uiNow;
    if (v == null || v.trim().isEmpty) return ui.caseRequiredField;
    if (double.tryParse(v.trim()) == null) return ui.caseInvalidNumber;
    return null;
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            color: WaslColors.text,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      );

  // Static option data.
  static const List<_Option> _governorates = [
    _Option('baghdad', 'بغداد', 'Baghdad'),
    _Option('basra', 'البصرة', 'Basra'),
    _Option('mosul', 'الموصل', 'Mosul'),
    _Option('erbil', 'أربيل', 'Erbil'),
    _Option('najaf', 'النجف', 'Najaf'),
    _Option('karbala', 'كربلاء', 'Karbala'),
  ];

  static const Map<String, List<_Option>> _areasByGovernorate = {
    'baghdad': [_Option('kadhimiya', 'الكاظمية', 'Kadhimiya'), _Option('mansour', 'المنصور', 'Mansour')],
    'basra': [_Option('ashar', 'العشار', 'Ashar')],
    'mosul': [_Option('left', 'الساحل الأيسر', 'Left bank')],
    'erbil': [_Option('center', 'المركز', 'Center')],
    'najaf': [_Option('old', 'البلدة القديمة', 'Old town')],
    'karbala': [_Option('center', 'المركز', 'Center')],
  };

  static const List<_Option> _caseTypes = [
    _Option('orphan', 'يتيم', 'Orphan'),
    _Option('medical', 'طبي', 'Medical'),
    _Option('housing', 'سكن', 'Housing'),
    _Option('education', 'تعليم', 'Education'),
    _Option('food', 'غذاء', 'Food'),
    _Option('emergency', 'طارئ', 'Emergency'),
    _Option('other', 'أخرى', 'Other'),
  ];

  static const List<_Option> _aidTypes = [
    _Option('financial', 'مالية', 'Financial'),
    _Option('food', 'غذائية', 'Food'),
    _Option('medical', 'علاج وأدوية', 'Medical'),
    _Option('education', 'تعليم', 'Education'),
    _Option('rent', 'إيجار وسكن', 'Rent & housing'),
    _Option('appliances', 'أجهزة منزلية', 'Appliances'),
    _Option('clothing', 'ملابس', 'Clothing'),
    _Option('emergency', 'طارئة', 'Emergency'),
    _Option('other', 'أخرى', 'Other'),
  ];

  static const List<_Option> _incomeSources = [
    _Option('salary', 'راتب', 'Salary'),
    _Option('trade', 'تجارة', 'Trade'),
    _Option('aid', 'مساعدة', 'Aid'),
    _Option('pension', 'تقاعد', 'Pension'),
    _Option('other', 'أخرى', 'Other'),
  ];
}

class _Option {
  const _Option(this.id, this.ar, this.en);
  final String id;
  final String ar;
  final String en;
  String label(bool isArabic) => isArabic ? ar : en;
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.current, required this.total, required this.titles});
  final int current;
  final int total;
  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: List.generate(total, (i) {
            final done = i < current;
            final active = i == current;
            return Expanded(
              child: Container(
                height: 6,
                margin: EdgeInsetsDirectional.only(end: i == total - 1 ? 0 : 6),
                decoration: BoxDecoration(
                  color: done || active ? WaslColors.primary : WaslColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Text(
          titles[current],
          style: const TextStyle(
            color: WaslColors.primary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ImagePickerBox extends StatelessWidget {
  const _ImagePickerBox({
    required this.file,
    required this.label,
    required this.onPick,
    required this.onRemove,
    required this.removeLabel,
  });

  final XFile? file;
  final String label;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final String removeLabel;

  @override
  Widget build(BuildContext context) {
    Widget preview;
    if (file == null) {
      preview = const Icon(Icons.add_photo_alternate_outlined, color: WaslColors.primary, size: 32);
    } else if (kIsWeb) {
      preview = Image.network(file!.path, width: 88, height: 88, fit: BoxFit.cover);
    } else {
      preview = Image.file(File(file!.path), width: 88, height: 88, fit: BoxFit.cover);
    }
    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 116,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: WaslColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: WaslColors.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(width: 88, height: 88, child: preview),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label, style: const TextStyle(color: WaslColors.text, fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  if (file != null)
                    TextButton(onPressed: onRemove, child: Text(removeLabel))
                  else
                    Text(label, style: const TextStyle(color: WaslColors.primary, fontSize: 12, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocChip extends StatelessWidget {
  const _DocChip({required this.file, required this.onRemove});
  final XFile file;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    Widget thumb;
    if (kIsWeb) {
      thumb = Image.network(file.path, width: 40, height: 40, fit: BoxFit.cover);
    } else {
      thumb = Image.file(File(file.path), width: 40, height: 40, fit: BoxFit.cover);
    }
    return Chip(
      avatar: ClipRRect(borderRadius: BorderRadius.circular(6), child: thumb),
      label: Text(file.name, overflow: TextOverflow.ellipsis),
      onDeleted: onRemove,
      deleteIcon: const Icon(Icons.close, size: 16),
    );
  }
}