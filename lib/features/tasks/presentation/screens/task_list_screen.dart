import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/task_bloc.dart';
import '../widgets/task_card_widget.dart';
import '../../data/models/task_model.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../screens/add_task_screen.dart';
import '../../../voice/presentation/widgets/voice_input_sheet.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // ✅ Keep last known tasks — never show shimmer after first load
  List<TaskModel> _lastKnownTasks = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _confirmDelete(BuildContext ctx, TaskModel task) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Delete Task?'),
        content: Text('Delete "${task.title}"?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              ctx.read<TaskBloc>().add(DeleteTaskEvent(task.id));
              _showUndoSnackbar(ctx, task);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showUndoSnackbar(BuildContext ctx, TaskModel task) {
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: const Text('Task deleted'),
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () => ctx.read<TaskBloc>().add(UndoDeleteEvent(task)),
        ),
      ),
    );
  }

  void _openVoiceSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<TaskBloc>(),
        child: const VoiceInputSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Smart Task Manager',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add task manually',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddTaskScreen()),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All Tasks'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: BlocConsumer<TaskBloc, TaskState>(
        listener: (ctx, state) {
          // ✅ Show snackbar on success
          if (state is TaskOperationSuccess) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(
                content: Text(state.message),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            );
            // ✅ Reload tasks after any successful operation
            ctx.read<TaskBloc>().add(LoadTasksEvent());
          }
          if (state is TaskError) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(
                content: Text(state.message),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        },
        // ✅ buildWhen — only rebuild UI for TaskLoaded and TaskLoading
        // Ignore TaskOperationSuccess and TaskError — listener handles those
        buildWhen: (prev, curr) =>
        curr is TaskLoaded ||
            curr is TaskLoading ||
            curr is TaskInitial ||
            curr is TaskError,
        builder: (ctx, state) {
          // ✅ Cache tasks whenever we have them
          if (state is TaskLoaded) {
            _lastKnownTasks = state.tasks;
          }

          // ✅ Show shimmer ONLY on very first load (no tasks cached yet)
          if (state is TaskLoading && _lastKnownTasks.isEmpty) {
            return const LoadingShimmer();
          }

          // ✅ AI processing overlay
          if (state is TaskLoaded && state.isProcessingVoice) {
            return _buildProcessingOverlay(state.voiceTranscript);
          }

          // ✅ Error state
          if (state is TaskError && _lastKnownTasks.isEmpty) {
            return ErrorView(
              message: state.message,
              onRetry: () => ctx.read<TaskBloc>().add(LoadTasksEvent()),
            );
          }

          // ✅ Always show last known tasks — no more stuck shimmer
          final all       = _lastKnownTasks;
          final pending   = all.where((t) => !t.isCompleted).toList();
          final completed = all.where((t) =>  t.isCompleted).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildList(ctx, all),
              _buildList(ctx, completed),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openVoiceSheet,
        icon: const Icon(Icons.mic_rounded),
        label: const Text('Voice Task'),
      ),
    );
  }

  Widget _buildList(BuildContext ctx, List<TaskModel> tasks) {
    if (tasks.isEmpty) return const EmptyTasksView();

    return RefreshIndicator(
      onRefresh: () async => ctx.read<TaskBloc>().add(LoadTasksEvent()),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: tasks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => TaskCardWidget(
          task: tasks[i],
          onDelete: () => _confirmDelete(ctx, tasks[i]),
        ),
      ),
    );
  }

  Widget _buildProcessingOverlay(String? transcript) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 24),
            const Text('AI is processing your voice...',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            if (transcript != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '"$transcript"',
                  style: TextStyle(
                      color: Colors.grey.shade700,
                      fontStyle: FontStyle.italic),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}