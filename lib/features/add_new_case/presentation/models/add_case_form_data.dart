import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/cases/data/models/case_documents.dart';
import 'package:wasl/core/validators/egypt_validators.dart';
import 'package:wasl/core/validators/input_validators.dart';
import 'package:wasl/features/add_new_case/data/models/case_draft.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/family_member.dart';
import 'package:wasl/core/cases/data/models/need.dart';

enum CaseImageSlot {
  idFront,
  idBack,
  personalPhoto,
  medicalDocument,
  socialResearch,
}

class FamilyMemberInput {
  FamilyMemberInput();

  final TextEditingController name = TextEditingController();
  final TextEditingController age = TextEditingController();
  MemberRelation? relation;
  EducationStatus? education;
  EmploymentStatus? employment;

  FamilyMember toDraft() {
    return FamilyMember(
      name: name.text.trim(),
      relation: relation ?? MemberRelation.other,
      age: parseCount(age.text) ?? 0,
      education: education,
      employment: employment,
    );
  }

  void dispose() {
    name.dispose();
    age.dispose();
  }
}

class NeedInput {
  NeedInput();

  final TextEditingController description = TextEditingController();
  final TextEditingController quantity = TextEditingController();
  String? typeId;
  NeedUnit? unit;
  NeedPriority? priority;

  Need toDraft() {
    return Need(
      type: NeedType.fromBackend(typeId),
      description: description.text.trim(),
      quantity: parseAmount(quantity.text) ?? 0,
      unit: unit ?? NeedUnit.piece,
      priority: priority ?? NeedPriority.normal,
    );
  }

  void dispose() {
    description.dispose();
    quantity.dispose();
  }
}

/// Controllers, selections and local images for the add-case wizard.
///
/// Kept in the screen state so values survive moving between stages. The raw
/// national ID is only turned into a [CaseDraft] when the case is saved.
class AddCaseFormData {
  AddCaseFormData({String employeeName = ''}) {
    this.employeeName.text = employeeName;
  }

  final TextEditingController fullName = TextEditingController();
  final TextEditingController nationalId = TextEditingController();
  final TextEditingController primaryPhone = TextEditingController();
  final TextEditingController alternatePhone = TextEditingController();
  final TextEditingController addressDetails = TextEditingController();
  final TextEditingController rentAmount = TextEditingController();
  final TextEditingController familySize = TextEditingController(text: '1');
  final TextEditingController workingCount = TextEditingController(text: '0');
  final TextEditingController childrenCount = TextEditingController(text: '0');
  final TextEditingController elderlyCount = TextEditingController(text: '0');
  final TextEditingController disabledCount = TextEditingController(text: '0');
  final TextEditingController studentsCount = TextEditingController(text: '0');
  final TextEditingController socialStatusDetails = TextEditingController();
  final TextEditingController incomeSource = TextEditingController();
  final TextEditingController monthlyIncome = TextEditingController();
  final TextEditingController monthlyExpenses = TextEditingController();
  final TextEditingController debtsAmount = TextEditingController();
  final TextEditingController healthDetails = TextEditingController();
  final TextEditingController researcherNotes = TextEditingController();
  final TextEditingController visitResult = TextEditingController();
  final TextEditingController lastAidValue = TextEditingController();
  final TextEditingController lastAidDescription = TextEditingController();
  final TextEditingController employeeName = TextEditingController();

  MaritalStatus? maritalStatus;
  DateTime? dateOfBirth;
  bool dateOfBirthExtracted = false;

  String? governorate;
  String? city;
  HousingType? housingType;

  CaseClassification? classification;

  bool hasDebts = false;
  bool hasBreadwinner = true;
  bool hasHealthIssues = false;
  bool receivedAidBefore = false;
  bool reviewConfirmed = false;

  DateTime? visitDate;
  DateTime? lastAidDate;

  final List<FamilyMemberInput> members = <FamilyMemberInput>[];
  final List<NeedInput> needs = <NeedInput>[NeedInput()];

  XFile? idCardFront;
  XFile? idCardBack;
  XFile? personalPhoto;
  XFile? medicalDocument;
  XFile? socialResearch;

  XFile? imageFor(CaseImageSlot slot) => switch (slot) {
    CaseImageSlot.idFront => idCardFront,
    CaseImageSlot.idBack => idCardBack,
    CaseImageSlot.personalPhoto => personalPhoto,
    CaseImageSlot.medicalDocument => medicalDocument,
    CaseImageSlot.socialResearch => socialResearch,
  };

  void setImage(CaseImageSlot slot, XFile? file) {
    switch (slot) {
      case CaseImageSlot.idFront:
        idCardFront = file;
      case CaseImageSlot.idBack:
        idCardBack = file;
      case CaseImageSlot.personalPhoto:
        personalPhoto = file;
      case CaseImageSlot.medicalDocument:
        medicalDocument = file;
      case CaseImageSlot.socialResearch:
        socialResearch = file;
    }
  }

  /// Updates the extracted birth date when a valid national ID is entered.
  void updateNationalId(String value) {
    final extracted = dateOfBirthFromNationalId(value);
    if (extracted != null) {
      dateOfBirth = extracted;
      dateOfBirthExtracted = true;
    }
  }

  void setDateOfBirth(DateTime? value) {
    dateOfBirth = value;
    dateOfBirthExtracted = false;
  }

  void setGovernorate(String? value) {
    if (governorate == value) return;
    governorate = value;
    city = null;
  }

  void addMember() {
    members.add(FamilyMemberInput());
  }

  void removeMember(int index) {
    if (index < 0 || index >= members.length) return;
    members.removeAt(index).dispose();
  }

  void addNeed() {
    needs.add(NeedInput());
  }

  void removeNeed(int index) {
    if (needs.length <= 1 || index < 0 || index >= needs.length) return;
    needs.removeAt(index).dispose();
  }

  bool get hasIdCardImages => idCardFront != null && idCardBack != null;

  CaseDraft toDraft({required CaseDocumentUrls documents}) {
    return CaseDraft(
      fullName: fullName.text.trim(),
      nationalId: digitsOnly(nationalId.text),
      primaryPhone: primaryPhone.text.trim(),
      alternatePhone: alternatePhone.text.trim().isEmpty
          ? null
          : alternatePhone.text.trim(),
      dateOfBirth: dateOfBirth ?? DateTime(1900),
      maritalStatus: maritalStatus ?? MaritalStatus.single,
      governorate: governorate ?? '',
      area: city ?? '',
      addressDetails: addressDetails.text.trim().isEmpty
          ? null
          : addressDetails.text.trim(),
      housingType: housingType ?? HousingType.other,
      rentAmount: housingType == HousingType.rented
          ? parseAmount(rentAmount.text)
          : null,
      familySize: parseCount(familySize.text) ?? 1,
      workingCount: parseCount(workingCount.text) ?? 0,
      childrenCount: parseCount(childrenCount.text) ?? 0,
      elderlyCount: parseCount(elderlyCount.text) ?? 0,
      disabledCount: parseCount(disabledCount.text) ?? 0,
      studentsCount: parseCount(studentsCount.text) ?? 0,
      familyMembers: members
          .map((member) => member.toDraft())
          .toList(growable: false),
      classification: classification ?? CaseClassification.poor,
      detailedSocialStatus: socialStatusDetails.text.trim(),
      incomeSource: incomeSource.text.trim(),
      monthlyIncome: parseAmount(monthlyIncome.text) ?? 0,
      monthlyExpenses: parseAmount(monthlyExpenses.text) ?? 0,
      hasDebts: hasDebts,
      debtsAmount: hasDebts ? parseAmount(debtsAmount.text) : null,
      hasBreadwinner: hasBreadwinner,
      hasHealthIssues: hasHealthIssues,
      healthDetails: hasHealthIssues ? healthDetails.text.trim() : null,
      researcherNotes: researcherNotes.text.trim().isEmpty
          ? null
          : researcherNotes.text.trim(),
      visitDate: visitDate,
      visitResult: visitResult.text.trim().isEmpty
          ? null
          : visitResult.text.trim(),
      needs: needs.map((need) => need.toDraft()).toList(growable: false),
      receivedAidBefore: receivedAidBefore,
      lastAidDate: receivedAidBefore ? lastAidDate : null,
      lastAidValue: receivedAidBefore ? parseAmount(lastAidValue.text) : null,
      lastAidDescription: receivedAidBefore
          ? lastAidDescription.text.trim()
          : null,
      documents: documents,
      employeeName: employeeName.text.trim(),
    );
  }

  void reset() {
    for (final controller in _controllers) {
      controller.clear();
    }
    familySize.text = '1';
    workingCount.text = '0';
    childrenCount.text = '0';
    elderlyCount.text = '0';
    disabledCount.text = '0';
    studentsCount.text = '0';

    maritalStatus = null;
    dateOfBirth = null;
    dateOfBirthExtracted = false;
    governorate = null;
    city = null;
    housingType = null;
    classification = null;
    hasDebts = false;
    hasBreadwinner = true;
    hasHealthIssues = false;
    receivedAidBefore = false;
    reviewConfirmed = false;
    visitDate = null;
    lastAidDate = null;

    for (final member in members) {
      member.dispose();
    }
    members.clear();

    for (var index = needs.length - 1; index >= 0; index--) {
      needs.removeAt(index).dispose();
    }
    needs.add(NeedInput());

    idCardFront = null;
    idCardBack = null;
    personalPhoto = null;
    medicalDocument = null;
    socialResearch = null;
  }

  List<TextEditingController> get _controllers => <TextEditingController>[
    fullName,
    nationalId,
    primaryPhone,
    alternatePhone,
    addressDetails,
    rentAmount,
    familySize,
    workingCount,
    childrenCount,
    elderlyCount,
    disabledCount,
    studentsCount,
    socialStatusDetails,
    incomeSource,
    monthlyIncome,
    monthlyExpenses,
    debtsAmount,
    healthDetails,
    researcherNotes,
    visitResult,
    lastAidValue,
    lastAidDescription,
    employeeName,
  ];

  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final member in members) {
      member.dispose();
    }
    for (final need in needs) {
      need.dispose();
    }
  }
}
