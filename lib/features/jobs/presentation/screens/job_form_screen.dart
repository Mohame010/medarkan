import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/location/egypt_location_fields.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';
import 'package:medarkan/features/jobs/domain/entities/job_validation.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_form_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_form_state.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_form_body.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_form_helpers.dart';

class JobFormScreen extends StatefulWidget {
  const JobFormScreen({this.initialPharmacyId, super.key});
  final String? initialPharmacyId;

  @override
  State<JobFormScreen> createState() => _JobFormScreenState();
}

class _JobFormScreenState extends State<JobFormScreen> {
  late final Map<String, TextEditingController> _controllers;
  late final Map<String, FocusNode> _focusNodes;
  late final TextEditingController _customCenterController;
  late final TextEditingController _customAreaController;
  late final FocusNode _customCenterFocusNode;
  late final FocusNode _customAreaFocusNode;
  final Map<String, String> _errors = {};
  String? _pharmacyId;
  String _targetRole = 'pharmacist';
  String _employmentType = 'full_time';
  String? _salaryPeriod;
  bool _housing = false;
  bool _transport = false;
  int _durationDays = 14;
  bool _initialized = false;
  String? _centerCode;
  String? _areaCode;
  List<JobQuestion> _questions = const [];

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final key in [
        'title',
        'description',
        'area',
        'street',
        'salaryMin',
        'salaryMax',
      ])
        key: TextEditingController(),
    };
    _focusNodes = {for (final key in _controllers.keys) key: FocusNode()};
    _customCenterController = TextEditingController();
    _customAreaController = TextEditingController();
    _customCenterFocusNode = FocusNode();
    _customAreaFocusNode = FocusNode();
    for (final entry in _focusNodes.entries) {
      entry.value.addListener(() {
        if (!entry.value.hasFocus) _validateField(entry.key);
      });
    }
    context.read<JobFormCubit>().load();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final n in _focusNodes.values) {
      n.dispose();
    }
    _customCenterController.dispose();
    _customAreaController.dispose();
    _customCenterFocusNode.dispose();
    _customAreaFocusNode.dispose();
    super.dispose();
  }

  void _initialize(JobFormState state) {
    if (_initialized || state.status != JobFormStatus.ready) return;
    _initialized = true;
    final job = state.job;
    _pharmacyId = job?.pharmacyId ?? widget.initialPharmacyId;
    if (job != null) {
      _controllers['title']!.text = job.title;
      _controllers['description']!.text = job.description;
      _controllers['area']!.text = job.area ?? '';
      _controllers['street']!.text = job.streetOrNeighborhood ?? '';
      _centerCode = job.centerCode;
      _areaCode = job.areaCode;
      final parts = (job.area ?? '').split(' - ');
      if (_centerCode == EgyptLocationFields.customCenterCode && parts.isNotEmpty) {
        _customCenterController.text = parts.first;
      }
      if (_areaCode == EgyptLocationFields.customAreaCode && parts.isNotEmpty) {
        _customAreaController.text = parts.last;
      }
      _questions = job.questions;
      _controllers['salaryMin']!.text = JobValidation.piastersToEgp(job.salaryMinPiasters);
      _controllers['salaryMax']!.text = JobValidation.piastersToEgp(job.salaryMaxPiasters);
      _targetRole = job.targetRole;
      _employmentType = job.employmentType;
      _salaryPeriod = job.salaryPeriod;
      _housing = job.housingProvided;
      _transport = job.transportAllowance;
    } else {
      _applyPharmacyLocation(state, _pharmacyId);
    }
  }

  void _applyPharmacyLocation(JobFormState state, String? pharmacyId) {
    final (center, area, areaText) = JobFormHelpers.resolvePharmacyLocation(
      state: state,
      pharmacyId: pharmacyId,
      languageCode: Localizations.localeOf(context).languageCode,
    );
    _centerCode = center;
    _areaCode = area;
    _controllers['area']!.text = areaText;
  }

  void _validateField(String field) {
    final code = JobFormHelpers.validateField(
      field: field,
      value: _controllers[field]?.text ?? '',
      salaryMinText: _controllers['salaryMin']!.text,
      salaryMaxText: _controllers['salaryMax']!.text,
      salaryPeriod: _salaryPeriod,
    );
    if (!mounted) return;
    setState(() {
      final key = field.startsWith('salary') ? 'salary' : field;
      if (code == null) {
        _errors.remove(key);
      } else {
        _errors[key] = code;
      }
    });
  }

  void _revalidateIfInvalid(String field) {
    final key = field.startsWith('salary') ? 'salary' : field;
    if (_errors.containsKey(key)) _validateField(field);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final customCenter = _customCenterController.text.trim();
    final customArea = _customAreaController.text.trim();
    setState(() {
      if (_centerCode == EgyptLocationFields.customCenterCode &&
          (customCenter.length < 2 || customCenter.length > 38)) {
        _errors['customCenter'] = 'invalid_location_details';
      } else {
        _errors.remove('customCenter');
      }
      if (_areaCode == EgyptLocationFields.customAreaCode &&
          (customArea.length < 2 || customArea.length > 38)) {
        _errors['customArea'] = 'invalid_location_details';
      } else {
        _errors.remove('customArea');
      }
    });
    _controllers['area']!.text = JobFormHelpers.locationDisplayName(
      state: context.read<JobFormCubit>().state,
      centerCode: _centerCode,
      areaCode: _areaCode,
      customCenter: customCenter,
      customArea: customArea,
      language: Localizations.localeOf(context).languageCode,
    );
    for (final field in _controllers.keys) {
      _validateField(field);
    }
    if (_pharmacyId == null || _centerCode == null || _areaCode == null || _errors.isNotEmpty) {
      return;
    }
    await context.read<JobFormCubit>().submit(
      pharmacyId: _pharmacyId!,
      title: _controllers['title']!.text,
      description: _controllers['description']!.text,
      targetRole: _targetRole,
      employmentType: _employmentType,
      area: _controllers['area']!.text,
      centerCode: _centerCode ?? '',
      areaCode: _areaCode ?? '',
      streetOrNeighborhood: _controllers['street']!.text,
      questions: _questions,
      salaryMinimumEgp: _controllers['salaryMin']!.text,
      salaryMaximumEgp: '',
      salaryPeriod: _salaryPeriod,
      housingProvided: _housing,
      transportAllowance: _transport,
      durationDays: _durationDays,
    );
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<JobFormCubit, JobFormState>(
    listener: (context, state) {
      if (state.status == JobFormStatus.success) {
        AppSnackBar.success(
          context,
          state.isEditing ? context.l10n.jobUpdatedSuccess : context.l10n.jobCreatedSuccess,
        );
        final id = state.createdJobId;
        if (id != null) context.pushReplacement(AppRoutes.jobDetailsLocation(id));
      } else if (state.invalidStateReloaded && state.job != null) {
        AppSnackBar.error(context, jobErrorMessage(context.l10n, 'invalid_state'));
        context.pushReplacement(AppRoutes.jobDetailsLocation(state.job!.id));
      } else if (state.status == JobFormStatus.failure || state.status == JobFormStatus.offline) {
        AppSnackBar.error(context, jobErrorMessage(context.l10n, state.errorCode));
      }
    },
    builder: (context, state) {
      _initialize(state);
      final loading = state.status == JobFormStatus.initial || state.status == JobFormStatus.loading;
      final eligible = state.isEditing
          ? _pharmacyId != null
          : state.pharmacies.any((i) => i.id == _pharmacyId && i.status == 'verified' && i.locationSet);
      return ScreenWrapper(
        scrollable: false,
        appBar: AppBar(
          title: Text(state.isEditing ? context.l10n.jobEditTitle : context.l10n.jobCreateTitle),
        ),
        bottomNavigationBar: loading
            ? null
            : JobFormBottomBar(
                state: state,
                pharmacyId: _pharmacyId,
                eligible: eligible,
                onSubmit: _submit,
              ),
        child: JobFormBody(
          state: state,
          controllers: _controllers,
          focusNodes: _focusNodes,
          errors: _errors,
          selectedPharmacyId: _pharmacyId,
          targetRole: _targetRole,
          employmentType: _employmentType,
          salaryPeriod: _salaryPeriod,
          housingProvided: _housing,
          transportAllowance: _transport,
          durationDays: _durationDays,
          centerCode: _centerCode,
          areaCode: _areaCode,
          customCenterController: _customCenterController,
          customAreaController: _customAreaController,
          customCenterFocusNode: _customCenterFocusNode,
          customAreaFocusNode: _customAreaFocusNode,
          questions: _questions,
          onPharmacyChanged: (v) => setState(() {
            _pharmacyId = v;
            _customCenterController.clear();
            _customAreaController.clear();
            _applyPharmacyLocation(state, v);
          }),
          onTargetRoleChanged: (v) => setState(() => _targetRole = v),
          onEmploymentTypeChanged: (v) => setState(() => _employmentType = v),
          onFieldChanged: _revalidateIfInvalid,
          onSalaryPeriodChanged: (v) {
            setState(() => _salaryPeriod = v);
            _validateField('salaryMin');
          },
          onHousingChanged: (v) => setState(() => _housing = v),
          onTransportChanged: (v) => setState(() => _transport = v),
          onDurationChanged: (v) => setState(() => _durationDays = v),
          onCenterChanged: (v) => setState(() {
            _centerCode = v;
            _areaCode = null;
            _customAreaController.clear();
          }),
          onAreaChanged: (v) => setState(() {
            _areaCode = v;
            final center = state.centers.where((i) => i.code == _centerCode).firstOrNull;
            final area = center?.areas.where((i) => i.code == v).firstOrNull;
            _controllers['area']!.text =
                area?.localizedName(Localizations.localeOf(context).languageCode) ?? '';
          }),
          onQuestionToggled: (q) => setState(() {
            if (_questions.any((i) => i.id == q.id)) {
              _questions = _questions.where((i) => i.id != q.id).toList(growable: false);
            } else if (_questions.length < 5) {
              _questions = [..._questions, q];
            }
          }),
          onCustomQuestionAdded: (text) => setState(() {
            if (_questions.length < 5) {
              _questions = [
                ..._questions,
                JobQuestion(id: 'custom_${DateTime.now().microsecondsSinceEpoch}', text: text),
              ];
            }
          }),
          onQuestionRemoved: (id) => setState(() {
            _questions = _questions.where((i) => i.id != id).toList(growable: false);
          }),
        ),
      );
    },
  );
}
