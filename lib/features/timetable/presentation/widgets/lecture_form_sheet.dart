import 'package:campus_connect/core/entities/lecture_entity.dart';
import 'package:campus_connect/core/enums/day_of_week.dart';
import 'package:campus_connect/core/enums/lecture_type.dart';
import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
import 'package:campus_connect/core/widgets/app_button.dart';
import 'package:campus_connect/core/widgets/app_text_field.dart';
import 'package:campus_connect/features/timetable/presentation/bloc/timetable_bloc.dart';
import 'package:campus_connect/features/timetable/presentation/bloc/timetable_event.dart';
import 'package:campus_connect/features/timetable/presentation/bloc/timetable_state.dart';
import 'package:campus_connect/features/timetable/presentation/widgets/day_selector_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LectureFormSheet extends StatefulWidget {
  final String userId;
  final DayOfWeek initialDay;
  final LectureEntity? existingLecture;

  const LectureFormSheet({
    super.key,
    required this.userId,
    required this.initialDay,
    this.existingLecture,
  });

  static Future<void> show(
    BuildContext context, {
    required String userId,
    required DayOfWeek initialDay,
    LectureEntity? existingLecture,
  }) {
    final timetableBloc = context.read<TimetableBloc>();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: timetableBloc,
        child: LectureFormSheet(
          userId: userId,
          initialDay: initialDay,
          existingLecture: existingLecture,
        ),
      ),
    );
  }

  @override
  State<LectureFormSheet> createState() => _LectureFormSheetState();
}

class _LectureFormSheetState extends State<LectureFormSheet> {
  late final TextEditingController _subjectController;
  late final TextEditingController _roomController;
  late DayOfWeek _selectedDay;
  late LectureType _selectedType;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  bool _hasSubmitted = false;

  bool get _isEditing => widget.existingLecture != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingLecture;
    _subjectController = TextEditingController(
      text: existing?.subjectName ?? '',
    );
    _roomController = TextEditingController(text: existing?.room ?? '');
    _selectedDay = existing?.day ?? widget.initialDay;
    _selectedType = existing?.type ?? LectureType.lecture;
    _startTime = existing != null
        ? _fromMinutes(existing.startMinutes)
        : const TimeOfDay(hour: 9, minute: 0);
    _endTime = existing != null
        ? _fromMinutes(existing.endMinutes)
        : const TimeOfDay(hour: 10, minute: 0);
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  TimeOfDay _fromMinutes(int totalMinutes) =>
      TimeOfDay(hour: totalMinutes ~/ 60, minute: totalMinutes % 60);

  int _toMinutes(TimeOfDay time) => time.hour * 60 + time.minute;

  String _formatTimeOfDay(TimeOfDay time) {
    final period = time.hour >= 12 ? 'PM' : 'AM';
    final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    return '$hour12:${time.minute.toString().padLeft(2, '0')} $period';
  }

  Future<void> _pickTime({required bool isStart}) async {
    final initial = isStart ? _startTime : _endTime;
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.inkBlack,
              onPrimary: AppColors.pureWhite,
              surface: AppColors.pureWhite,
              onSurface: AppColors.inkBlack,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
    });
  }

  void _handleSubmit() {
    FocusScope.of(context).unfocus();
    setState(() => _hasSubmitted = true);

    final existing = widget.existingLecture;
    final lecture = LectureEntity(
      lectureId:
          existing?.lectureId ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      userId: existing?.userId ?? widget.userId,
      subjectName: _subjectController.text.trim(),
      day: _selectedDay,
      type: _selectedType,
      startMinutes: _toMinutes(_startTime),
      endMinutes: _toMinutes(_endTime),
      room: _roomController.text.trim(),
      updatedAt: DateTime.now(),
    );

    final bloc = context.read<TimetableBloc>();
    if (_isEditing) {
      bloc.add(TimetableEvent.lectureUpdated(lecture));
    } else {
      bloc.add(TimetableEvent.lectureAdded(lecture));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final typo = context.typo;

    return BlocConsumer<TimetableBloc, TimetableState>(
      listenWhen: (previous, current) =>
          previous.isSubmitting &&
          !current.isSubmitting &&
          current.failure == null,
      listener: (context, _) => Navigator.of(context).pop(),
      builder: (context, state) {
        final errorMessage = _hasSubmitted ? state.failure?.message : null;

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: tokens.formMaxWidth),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.pureWhite,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      tokens.horizontalPadding,
                      12,
                      tokens.horizontalPadding,
                      tokens.gapMd,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.outlineGrey,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        SizedBox(height: tokens.gapMd),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _isEditing ? 'Edit class' : 'Add class',
                              style: typo.displayHero.copyWith(
                                fontSize: 28,
                                color: AppColors.inkBlack,
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 22,
                                color: AppColors.stoneGrey,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: tokens.gapMd),

                        AppTextField(
                          label: 'Subject name',
                          hintText: 'e.g. Operating Systems',
                          controller: _subjectController,
                          textInputAction: TextInputAction.next,
                        ),
                        SizedBox(height: tokens.gapMd),

                        AppTextField(
                          label: 'Room (optional)',
                          hintText: 'e.g. Lab 204',
                          controller: _roomController,
                          textInputAction: TextInputAction.done,
                        ),
                        SizedBox(height: tokens.gapMd),

                        Text(
                          'Day',
                          style: typo.label.copyWith(color: AppColors.inkBlack),
                        ),
                        SizedBox(height: tokens.gapXs),
                        DaySelectorBar(
                          selectedDay: _selectedDay,
                          onDaySelected: (day) {
                            setState(() => _selectedDay = day);
                          },
                        ),
                        SizedBox(height: tokens.gapMd),

                        Text(
                          'Class type',
                          style: typo.label.copyWith(color: AppColors.inkBlack),
                        ),
                        SizedBox(height: tokens.gapXs),
                        Row(
                          children: LectureType.values.map((type) {
                            final isSelected = type == _selectedType;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: type == LectureType.values.last
                                      ? 0
                                      : AppSpacing.microMd,
                                ),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () =>
                                      setState(() => _selectedType = type),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.inkBlack
                                          : AppColors.softSurface,
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusMd,
                                      ),
                                    ),
                                    child: Text(
                                      type.label,
                                      style: typo.bodyMuted.copyWith(
                                        color: isSelected
                                            ? AppColors.pureWhite
                                            : AppColors.stoneGrey,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: tokens.gapMd),

                        Row(
                          children: [
                            Expanded(
                              child: _TimePickerField(
                                label: 'FROM',
                                formattedTime: _formatTimeOfDay(_startTime),
                                onTap: () => _pickTime(isStart: true),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.microMd),
                            Expanded(
                              child: _TimePickerField(
                                label: 'TO',
                                formattedTime: _formatTimeOfDay(_endTime),
                                onTap: () => _pickTime(isStart: false),
                              ),
                            ),
                          ],
                        ),

                        if (errorMessage != null) ...[
                          SizedBox(height: tokens.gapSm),
                          Text(
                            errorMessage,
                            style: typo.caption.copyWith(
                              color: AppColors.errorRed,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        SizedBox(height: tokens.gapMd),

                        AppButton(
                          text: _isEditing ? 'Save changes' : 'Add class',
                          variant: AppButtonVariant.dark,
                          isLoading: state.isSubmitting,
                          onPressed: _handleSubmit,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TimePickerField extends StatelessWidget {
  final String label;
  final String formattedTime;
  final VoidCallback onTap;

  const _TimePickerField({
    required this.label,
    required this.formattedTime,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final typo = context.typo;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.ivorySurface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: AppColors.cardBorderLight,
            width: AppSpacing.borderThin,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: typo.overline.copyWith(
                fontSize: 10,
                color: AppColors.pebbleGrey,
              ),
            ),
            const SizedBox(height: AppSpacing.microXs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formattedTime,
                  style: typo.bodyMedium.copyWith(
                    fontSize: 15,
                    color: AppColors.inkBlack,
                  ),
                ),
                const Icon(
                  Icons.access_time_rounded,
                  size: 16,
                  color: AppColors.stoneGrey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
