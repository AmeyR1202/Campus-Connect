import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:campus_connect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:campus_connect/features/timetable/domain/usecases/add_lecture_usecase.dart';
import 'package:campus_connect/features/timetable/domain/usecases/delete_lecture_usecase.dart';
import 'package:campus_connect/features/timetable/domain/usecases/sync_timetable_usecase.dart';
import 'package:campus_connect/features/timetable/domain/usecases/update_lecture_usecase.dart';
import 'package:campus_connect/features/timetable/domain/usecases/watch_lectures_usecase.dart';
import 'package:campus_connect/features/timetable/presentation/bloc/timetable_event.dart';
import 'package:campus_connect/features/timetable/presentation/bloc/timetable_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

class TimetableBloc extends Bloc<TimetableEvent, TimetableState> {
  final WatchLecturesUsecase _watchLecturesUsecase;
  final AddLectureUsecase _addLectureUsecase;
  final UpdateLectureUsecase _updateLectureUsecase;
  final DeleteLectureUsecase _deleteLectureUsecase;
  final SyncTimetableUsecase _syncTimetableUsecase;

  TimetableBloc({
    required this._addLectureUsecase,
    required this._deleteLectureUsecase,
    required this._syncTimetableUsecase,
    required this._updateLectureUsecase,
    required this._watchLecturesUsecase,
  }) : super(TimetableState.initial()) {
    on<Started>(_onStarted, transformer: restartable());
    on<DaySelected>(_onDaySelected);
    on<LectureAdded>(_onLectureAdded, transformer: droppable());
    on<LectureUpdated>(_onLectureUpdated, transformer: droppable());
    on<LectureDeleted>(_onLectureDeleted, transformer: droppable());
    on<SyncRequested>(_onSyncRequested, transformer: droppable());
  }

  Future<void> _onStarted(Started event, Emitter<TimetableState> emit) async {
    // Sync remote changes in the background while immediately watching local Drift
    add(TimetableEvent.syncRequested(event.userId));
    emit(state.copyWith(isLoading: true, failure: null));

    await emit.forEach(
      _watchLecturesUsecase(userId: event.userId),
      onData: (result) => result.fold(
        (failure) => state.copyWith(isLoading: false, failure: failure),
        (lectures) =>
            state.copyWith(lectures: lectures, isLoading: false, failure: null),
      ),
    );
  }

  void _onDaySelected(DaySelected event, Emitter<TimetableState> emit) {
    emit(state.copyWith(selectedDay: event.day, failure: null));
  }

  Future<void> _runAction(
    Future<Either<TimetableFailures, Unit>> Function() action,
    Emitter<TimetableState> emit,
  ) async {
    // Clear old failure first so repeating the same failure still triggers BlocListener
    emit(state.copyWith(isSubmitting: true, failure: null));
    final result = await action();
    result.fold(
      (failure) => emit(state.copyWith(isSubmitting: false, failure: failure)),
      (_) => emit(state.copyWith(isSubmitting: false)),
    );
  }

  Future<void> _onLectureAdded(
    LectureAdded event,
    Emitter<TimetableState> emit,
  ) {
    return _runAction(() => _addLectureUsecase(event.lecture), emit);
  }

  Future<void> _onLectureUpdated(
    LectureUpdated event,
    Emitter<TimetableState> emit,
  ) {
    return _runAction(() => _updateLectureUsecase(event.lecture), emit);
  }

  Future<void> _onLectureDeleted(
    LectureDeleted event,
    Emitter<TimetableState> emit,
  ) {
    return _runAction(
      () => _deleteLectureUsecase(
        lectureId: event.lectureId,
        userId: event.userId,
      ),
      emit,
    );
  }

  Future<void> _onSyncRequested(
    SyncRequested event,
    Emitter<TimetableState> emit,
  ) async {
    emit(state.copyWith(isSyncing: true, failure: null));
    final result = await _syncTimetableUsecase(userId: event.userId);
    result.fold(
      (failure) => emit(state.copyWith(isSyncing: false, failure: failure)),
      (_) => emit(state.copyWith(isSyncing: false)),
    );
  }
}
