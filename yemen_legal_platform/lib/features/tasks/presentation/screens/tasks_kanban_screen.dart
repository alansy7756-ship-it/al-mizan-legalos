import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../data/models/task_models.dart';
import '../providers/tasks_provider.dart';
import 'task_form_screen.dart';

class TasksKanbanScreen extends StatefulWidget {
  const TasksKanbanScreen({super.key});

  @override
  State<TasksKanbanScreen> createState() => _TasksKanbanScreenState();
}

class _TasksKanbanScreenState extends State<TasksKanbanScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TasksProvider>().fetchTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.tasksTitle),
        actions: [
          const AppHomeButton(), 
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppTheme.goldColor),
            tooltip: 'إضافة مهمة',
            onPressed: () async {
              final result = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const TaskFormScreen()));
              if (result == true && context.mounted) {
                context.read<TasksProvider>().fetchTasks();
              }
            },
          ),
        ],
      ),
      body: Container(
        decoration: isDark
            ? const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryDark, AppTheme.primaryDarker],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              )
            : null,
        child: Consumer<TasksProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading && provider.tasks.isEmpty) return const LoadingWidget();
            if (provider.error != null && provider.tasks.isEmpty) return ErrorDisplay(message: provider.error!, onRetry: () => provider.fetchTasks());

            return RefreshIndicator(
              onRefresh: () => provider.fetchTasks(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildColumn(context, l10n.tasksTodo, provider.todoTasks, TaskStatus.todo, Colors.blue, provider, l10n),
                    const SizedBox(width: 14),
                    _buildColumn(context, l10n.tasksInProgress, provider.inProgressTasks, TaskStatus.inProgress, Colors.orange, provider, l10n),
                    const SizedBox(width: 14),
                    _buildColumn(context, l10n.tasksInReview, provider.inReviewTasks, TaskStatus.inReview, Colors.purple, provider, l10n),
                    const SizedBox(width: 14),
                    _buildColumn(context, l10n.tasksDone, provider.doneTasks, TaskStatus.done, Colors.green, provider, l10n),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildColumn(BuildContext context, String title, List<TaskModel> tasks, TaskStatus status, Color color, TasksProvider provider, AppLocalizations l10n) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withAlpha(8), width: 0.8),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(bottom: BorderSide(color: color.withAlpha(40), width: 1.5)),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 10),
                Text(title, style: TextStyle(fontWeight: FontWeight.w800, color: color, fontSize: 14, fontFamily: 'Cairo')),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withAlpha(40),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withAlpha(60), width: 0.8),
                  ),
                  child: Text(
                    '${tasks.length}',
                    style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: DragTarget<TaskModel>(
              onAcceptWithDetails: (details) {
                provider.moveTaskToColumn(details.data.id, status);
              },
              builder: (context, candidateData, rejectedData) {
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) => _buildTaskCard(context, tasks[index], l10n),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, TaskModel task, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LongPressDraggable<TaskModel>(
        data: task,
        feedback: Material(
          color: Colors.transparent,
          elevation: 0,
          child: SizedBox(
            width: 250,
            child: _cardContent(context, task, l10n, isDragging: true),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.3, child: _cardContent(context, task, l10n)),
        child: _cardContent(context, task, l10n),
      ),
    );
  }

  Widget _cardContent(BuildContext context, TaskModel task, AppLocalizations l10n, {bool isDragging = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 14,
      shadows: isDragging
          ? [
              BoxShadow(
                color: AppTheme.goldColor.withAlpha(40),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ]
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  task.titleAr,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, height: 1.3),
                ),
              ),
              const SizedBox(width: 6),
              _priorityBadge(task.priority, l10n),
            ],
          ),
          if (task.descriptionAr != null && task.descriptionAr!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              task.descriptionAr!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey[400], fontSize: 11, height: 1.3),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(4),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withAlpha(6), width: 0.5),
            ),
            child: Column(
              children: [
                if (task.caseName != null) ...[
                  Row(
                    children: [
                      const Icon(Icons.gavel_rounded, size: 12, color: AppTheme.goldColor),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          task.caseName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppTheme.goldColor, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
                if (task.assignedToName != null) ...[
                  if (task.caseName != null) const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.person_rounded, size: 12, color: Colors.white54),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          task.assignedToName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white60, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (task.dueDate != null) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 11,
                  color: task.dueDate!.isBefore(DateTime.now()) ? Colors.red : Colors.grey[500],
                ),
                const SizedBox(width: 4),
                Text(
                  task.dueDate!.toString().substring(0, 10),
                  style: TextStyle(
                    color: task.dueDate!.isBefore(DateTime.now()) ? Colors.red : Colors.grey[500],
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _priorityBadge(TaskPriority priority, AppLocalizations l10n) {
    final (label, color) = switch (priority) {
      TaskPriority.low => (l10n.tasksPriorityLow, Colors.grey),
      TaskPriority.medium => (l10n.tasksPriorityMedium, Colors.orange),
      TaskPriority.high => (l10n.tasksPriorityHigh, Colors.red),
      TaskPriority.urgent => (l10n.tasksPriorityUrgent, Colors.redAccent),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(45), width: 0.8),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
      ),
    );
  }
}
