import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/task_repository.dart';
import '../../../../services/gemini_service.dart';
import '../../../../core/utils/failures.dart';

// ─── EVENTS ────────────────────────────────────────────────────
abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

class LoadTasksEvent extends TaskEvent {}

class ProcessVoiceEvent extends TaskEvent {
  final String speechText;

  const ProcessVoiceEvent(this.speechText);

  @override
  List<Object?> get props => [speechText];
}

class AddManualTaskEvent extends TaskEvent {
  final String title;
  final String description;
  final DateTime? dueDate;

  const AddManualTaskEvent({
    required this.title,
    this.description = '',
    this.dueDate,
  });

  @override
  List<Object?> get props => [title, description, dueDate];
}

class UpdateTaskEvent extends TaskEvent {
  final TaskModel task;

  const UpdateTaskEvent(this.task);

  @override
  List<Object?> get props => [task];
}

class ToggleTaskStatusEvent extends TaskEvent {
  final String id;
  final TaskStatus status;

  const ToggleTaskStatusEvent(this.id, this.status);

  @override
  List<Object?> get props => [id, status];
}

class DeleteTaskEvent extends TaskEvent {
  final String id;

  const DeleteTaskEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class UndoDeleteEvent extends TaskEvent {
  final TaskModel task;

  const UndoDeleteEvent(this.task);

  @override
  List<Object?> get props => [task];
}

// ─── STATES ────────────────────────────────────────────────────
abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskModel> tasks;
  final bool isProcessingVoice;
  final String? voiceTranscript;

  const TaskLoaded({
    required this.tasks,
    this.isProcessingVoice = false,
    this.voiceTranscript,
  });

  TaskLoaded copyWith({
    List<TaskModel>? tasks,
    bool? isProcessingVoice,
    String? voiceTranscript,
  }) =>
      TaskLoaded(
        tasks: tasks ?? this.tasks,
        isProcessingVoice: isProcessingVoice ?? this.isProcessingVoice,
        voiceTranscript: voiceTranscript ?? this.voiceTranscript,
      );

  @override
  List<Object?> get props => [tasks, isProcessingVoice, voiceTranscript];
}

class TaskOperationSuccess extends TaskState {
  final String message;

  const TaskOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class TaskError extends TaskState {
  final String message;

  const TaskError(this.message);

  @override
  List<Object?> get props => [message];
}

// ─── BLOC ───────────────────────────────────────────────────────
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository repository;
  final GeminiService geminiService;
  final _uuid = const Uuid();
  List<TaskModel> _tasks = [];

  TaskBloc({required this.repository, required this.geminiService}) : super(TaskInitial()) {
    on<LoadTasksEvent>(_onLoad);
    on<ProcessVoiceEvent>(_onProcessVoice);
    on<AddManualTaskEvent>(_onAddManual);
    on<UpdateTaskEvent>(_onUpdate);
    on<ToggleTaskStatusEvent>(_onToggle);
    on<DeleteTaskEvent>(_onDelete);
    on<UndoDeleteEvent>(_onUndo);
  }

  // ── Load all tasks from local storage ──────────────────────
  Future<void> _onLoad(
    LoadTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());
    try {
      _tasks = await repository.getTasks();
      emit(TaskLoaded(tasks: _tasks));
    } on AppFailure catch (f) {
      emit(TaskError(f.message));
    }
  }

  // ── Voice → Gemini → extract → save ────────────────────────
  Future<void> _onProcessVoice(
    ProcessVoiceEvent event,
    Emitter<TaskState> emit,
  ) async {
    // Show processing overlay with transcript
    emit(TaskLoaded(
      tasks: _tasks,
      isProcessingVoice: true,
      voiceTranscript: event.speechText,
    ));

    try {
      final extracted = await geminiService.extractTasksFromSpeech(event.speechText);

      if (extracted.isEmpty) {
        emit(TaskLoaded(tasks: _tasks, isProcessingVoice: false));
        emit(const TaskError('No tasks found in speech. Please try again.'));
        return;
      }

      await repository.addTasks(extracted);
      _tasks = await repository.getTasks();
      emit(TaskLoaded(tasks: _tasks, isProcessingVoice: false));
      emit(TaskOperationSuccess('${extracted.length} task${extracted.length > 1 ? 's' : ''} created!'));
    } on AppFailure catch (f) {
      emit(TaskLoaded(tasks: _tasks, isProcessingVoice: false));
      emit(TaskError(f.message));
    } catch (_) {
      emit(TaskLoaded(tasks: _tasks, isProcessingVoice: false));
      emit(const TaskError('AI processing failed. Check your API key.'));
    }
  }

  // ── Add manual task ─────────────────────────────────────────
  Future<void> _onAddManual(
    AddManualTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final now = DateTime.now();
      final task = TaskModel(
        id: _uuid.v4(),
        title: event.title,
        description: event.description,
        dueDate: event.dueDate,
        createdAt: now,
        updatedAt: now,
      );
      await repository.addTask(task);
      _tasks = await repository.getTasks();
      emit(TaskLoaded(tasks: _tasks));
      emit(const TaskOperationSuccess('Task created!'));
    } on AppFailure catch (f) {
      emit(TaskError(f.message));
    }
  }

  // ── Update task ─────────────────────────────────────────────
  Future<void> _onUpdate(
    UpdateTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await repository.updateTask(event.task);
      _tasks = await repository.getTasks();
      emit(TaskLoaded(tasks: _tasks));
      emit(const TaskOperationSuccess('Task updated!'));
    } on AppFailure catch (f) {
      emit(TaskError(f.message));
    }
  }

  // ── Toggle status ───────────────────────────────────────────
  Future<void> _onToggle(
    ToggleTaskStatusEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await repository.toggleStatus(event.id, event.status);
      _tasks = await repository.getTasks();
      emit(TaskLoaded(tasks: _tasks));
    } on AppFailure catch (f) {
      emit(TaskError(f.message));
    }
  }

  // ── Delete task ─────────────────────────────────────────────
  Future<void> _onDelete(
    DeleteTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await repository.deleteTask(event.id);
      _tasks = await repository.getTasks();
      emit(TaskLoaded(tasks: _tasks));
    } on AppFailure catch (f) {
      emit(TaskError(f.message));
    }
  }

  // ── Undo delete — re-add the task ──────────────────────────
  Future<void> _onUndo(
    UndoDeleteEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await repository.addTask(event.task);
      _tasks = await repository.getTasks();
      emit(TaskLoaded(tasks: _tasks));
      emit(const TaskOperationSuccess('Task restored!'));
    } on AppFailure catch (f) {
      emit(TaskError(f.message));
    }
  }
}
