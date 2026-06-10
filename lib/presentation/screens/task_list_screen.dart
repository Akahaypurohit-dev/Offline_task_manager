import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/task_entity.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';
import '../cubit/theme_cubit.dart';
import '../theme/app_theme.dart';
import 'task_form_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSortSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return BlocBuilder<TaskCubit, TaskState>(
          builder: (context, state) {
            final currentSort = state is TaskLoaded ? state.sort : TaskSort.none;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sort Tasks By',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    _buildSortTile(
                      context,
                      title: 'Default (Date Created)',
                      icon: Icons.calendar_today_outlined,
                      isSelected: currentSort == TaskSort.none,
                      onTap: () {
                        context.read<TaskCubit>().setSort(TaskSort.none);
                        Navigator.pop(context);
                      },
                    ),
                    _buildSortTile(
                      context,
                      title: 'Priority (High to Low)',
                      icon: Icons.priority_high_rounded,
                      isSelected: currentSort == TaskSort.priority,
                      onTap: () {
                        context.read<TaskCubit>().setSort(TaskSort.priority);
                        Navigator.pop(context);
                      },
                    ),
                    _buildSortTile(
                      context,
                      title: 'Due Date',
                      icon: Icons.schedule_rounded,
                      isSelected: currentSort == TaskSort.dueDate,
                      onTap: () {
                        context.read<TaskCubit>().setSort(TaskSort.dueDate);
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSortTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;

    return ListTile(
      leading: Icon(icon, color: isSelected ? primaryColor : null),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? primaryColor : null,
        ),
      ),
      trailing: isSelected ? Icon(Icons.check_circle_rounded, color: primaryColor) : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: primaryColor,
            ),
            onPressed: () {
              context.read<ThemeCubit>().toggleTheme();
            },
          ),
          IconButton(
            icon: const Icon(Icons.sort_rounded),
            onPressed: () => _showSortSheet(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const TaskDashboard(),
            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search tasks by title...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            context.read<TaskCubit>().setSearchQuery('');
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onChanged: (query) {
                  setState(() {});
                  context.read<TaskCubit>().setSearchQuery(query);
                },
              ),
            ),

            // Tabs / Filters
            const SizedBox(height: 8),
            const TaskFilterSelector(),
            const SizedBox(height: 12),

            // Task List View
            Expanded(
              child: BlocBuilder<TaskCubit, TaskState>(
                builder: (context, state) {
                  if (state is TaskLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (state is TaskError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline_rounded, size: 60, color: AppTheme.priorityHigh),
                            const SizedBox(height: 16),
                            Text('Something went wrong', style: textTheme.titleLarge),
                            const SizedBox(height: 8),
                            Text(state.message, textAlign: TextAlign.center, style: textTheme.bodyMedium),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => context.read<TaskCubit>().loadTasks(),
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (state is TaskLoaded) {
                    final tasks = state.filteredTasks;

                    if (tasks.isEmpty) {
                      return _buildEmptyState(
                        context,
                        hasSearch: state.searchQuery.isNotEmpty,
                        filter: state.filter,
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 80.0),
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0.0, end: 1.0),
                          duration: Duration(milliseconds: 200 + (index * 40).clamp(0, 200)),
                          curve: Curves.easeOut,
                          builder: (context, value, child) {
                            return Transform.translate(
                              offset: Offset(0, 16 * (1 - value)),
                              child: Opacity(
                                opacity: value,
                                child: child,
                              ),
                            );
                          },
                          child: _buildDismissibleTask(context, task),
                        );
                      },
                    );
                  }

                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton(
          elevation: 0,
          highlightElevation: 0,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const TaskFormScreen(),
              ),
            );
          },
          child: const Icon(Icons.add, size: 28),
        ),
      ),
    );
  }

  Widget _buildDismissibleTask(BuildContext context, TaskEntity task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: Key(task.id),
        direction: DismissDirection.endToStart,
        onDismissed: (direction) {
          final taskCubit = context.read<TaskCubit>();
          taskCubit.deleteTask(task.id);

          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Task "${task.title}" deleted'),
              action: SnackBarAction(
                label: 'Undo',
                textColor: Theme.of(context).brightness == Brightness.dark
                    ? AppTheme.primaryDark
                    : AppTheme.primaryLight,
                onPressed: () {
                  taskCubit.addTask(task);
                },
              ),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        },
        background: Container(
          decoration: BoxDecoration(
            color: AppTheme.priorityHigh,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Delete',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              SizedBox(width: 8),
              Icon(Icons.delete_sweep_rounded, color: Colors.white),
            ],
          ),
        ),
        child: TaskTile(task: task),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context, {
    required bool hasSearch,
    required TaskFilter filter,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    IconData icon;
    String title;
    String subtitle;

    if (hasSearch) {
      icon = Icons.search_off_rounded;
      title = 'No Results Found';
      subtitle = 'Try refining your search query.';
    } else {
      switch (filter) {
        case TaskFilter.completed:
          icon = Icons.playlist_add_check_rounded;
          title = 'No Completed Tasks';
          subtitle = 'Complete some tasks to see them here!';
          break;
        case TaskFilter.pending:
          icon = Icons.done_all_rounded;
          title = 'All Tasks Completed!';
          subtitle = 'You have no pending tasks. Great job!';
          break;
        case TaskFilter.all:
          icon = Icons.task_alt_rounded;
          title = 'No Tasks Yet';
          subtitle = 'Add tasks to organize your day.';
          break;
      }
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.surfaceDark : AppTheme.cardLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: (isDark ? AppTheme.primaryDark : AppTheme.primaryLight).withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (!hasSearch && filter == TaskFilter.all) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const TaskFormScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Task'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}

// Custom Selector widget for Filtering
class TaskFilterSelector extends StatelessWidget {
  const TaskFilterSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskCubit, TaskState>(
      builder: (context, state) {
        if (state is! TaskLoaded) return const SizedBox();

        final currentFilter = state.filter;
        final totalCount = state.allTasks.length;
        final pendingCount = state.allTasks.where((t) => !t.isCompleted).length;
        final completedCount = state.allTasks.where((t) => t.isCompleted).length;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              _buildFilterTab(
                context,
                title: 'All',
                count: totalCount,
                isSelected: currentFilter == TaskFilter.all,
                onTap: () => context.read<TaskCubit>().setFilter(TaskFilter.all),
              ),
              const SizedBox(width: 8),
              _buildFilterTab(
                context,
                title: 'Pending',
                count: pendingCount,
                isSelected: currentFilter == TaskFilter.pending,
                onTap: () => context.read<TaskCubit>().setFilter(TaskFilter.pending),
              ),
              const SizedBox(width: 8),
              _buildFilterTab(
                context,
                title: 'Completed',
                count: completedCount,
                isSelected: currentFilter == TaskFilter.completed,
                onTap: () => context.read<TaskCubit>().setFilter(TaskFilter.completed),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterTab(
    BuildContext context, {
    required String title,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected ? primaryColor : (isDark ? AppTheme.surfaceDark : AppTheme.cardLight),
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.white : (isDark ? AppTheme.textDark : AppTheme.textLight),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withOpacity(0.2)
                      : (isDark ? AppTheme.cardLight.withOpacity(0.15) : Colors.black.withOpacity(0.08)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: isSelected ? Colors.white : (isDark ? AppTheme.textMutedDark : AppTheme.textMutedLight),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Reusable Task Tile with Animated Checkbox and Strike-through completion animation
class TaskTile extends StatefulWidget {
  final TaskEntity task;

  const TaskTile({super.key, required this.task});

  @override
  State<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<TaskTile> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.bounceOut),
    );

    if (widget.task.isCompleted) {
      _animationController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant TaskTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.task.isCompleted != oldWidget.task.isCompleted) {
      if (widget.task.isCompleted) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final textTheme = Theme.of(context).textTheme;

    // Calculate priority colors
    Color priorityColor;
    Color priorityBg;
    String priorityLabel;
    switch (task.priority) {
      case TaskPriority.low:
        priorityColor = AppTheme.priorityLow;
        priorityBg = isDark ? AppTheme.priorityLowBgDark : AppTheme.priorityLowBg;
        priorityLabel = 'Low';
        break;
      case TaskPriority.medium:
        priorityColor = AppTheme.priorityMedium;
        priorityBg = isDark ? AppTheme.priorityMediumBgDark : AppTheme.priorityMediumBg;
        priorityLabel = 'Medium';
        break;
      case TaskPriority.high:
        priorityColor = AppTheme.priorityHigh;
        priorityBg = isDark ? AppTheme.priorityHighBgDark : AppTheme.priorityHighBg;
        priorityLabel = 'High';
        break;
    }

    // Due date styling
    Color? dueDateColor;
    IconData? dueDateIcon;
    bool isOverdue = false;

    if (task.dueDate != null && !task.isCompleted) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final taskDate = DateTime(task.dueDate!.year, task.dueDate!.month, task.dueDate!.day);

      if (taskDate.isBefore(today)) {
        isOverdue = true;
        dueDateColor = AppTheme.priorityHigh;
        dueDateIcon = Icons.error_outline_rounded;
      } else if (taskDate.isAtSameMomentAs(today)) {
        dueDateColor = AppTheme.priorityMedium;
        dueDateIcon = Icons.access_time_rounded;
      } else {
        dueDateColor = isDark ? AppTheme.textMutedDark : AppTheme.textMutedLight;
        dueDateIcon = Icons.calendar_today_rounded;
      }
    } else {
      dueDateColor = isDark ? AppTheme.textMutedDark : AppTheme.textMutedLight;
      dueDateIcon = Icons.calendar_today_rounded;
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: task.isCompleted
              ? Colors.transparent
              : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          width: 1,
        ),
      ),
      color: task.isCompleted
          ? (isDark ? AppTheme.surfaceDark.withOpacity(0.4) : AppTheme.cardLight.withOpacity(0.4))
          : (isDark ? AppTheme.surfaceDark : Colors.white),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => TaskFormScreen(task: task),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Custom Animated Checkbox
              GestureDetector(
                onTap: () {
                  context.read<TaskCubit>().toggleTaskCompletion(task.id);
                },
                child: Padding(
                  padding: const EdgeInsets.only(top: 2.0, right: 12.0),
                  child: AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return ScaleTransition(
                        scale: _scaleAnimation,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: task.isCompleted
                                ? primaryColor
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: task.isCompleted
                                  ? primaryColor
                                  : (isDark ? AppTheme.textMutedDark : AppTheme.textMutedLight),
                              width: 1.5,
                            ),
                          ),
                          child: task.isCompleted
                              ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Title and Description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: textTheme.titleLarge!.copyWith(
                        color: task.isCompleted
                            ? (isDark ? AppTheme.textMutedDark : AppTheme.textMutedLight)
                            : (isDark ? AppTheme.textDark : AppTheme.textLight),
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                      child: Text(task.title),
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: isDark ? AppTheme.textMutedDark : AppTheme.textMutedLight,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),

                    // Metadata Row (Due date & Priority)
                    Row(
                      children: [
                        // Due date
                        if (task.dueDate != null)
                          Row(
                            children: [
                              Icon(
                                dueDateIcon,
                                size: 14,
                                color: dueDateColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isOverdue
                                    ? 'Overdue: ${DateFormat('MMM d').format(task.dueDate!)}'
                                    : DateFormat('MMM d, yyyy').format(task.dueDate!),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: dueDateColor,
                                  fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
                                ),
                              ),
                            ],
                          )
                        else
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 14,
                                color: isDark ? AppTheme.textMutedDark : AppTheme.textMutedLight,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'No due date',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? AppTheme.textMutedDark : AppTheme.textMutedLight,
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(width: 16),

                        // Priority Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: priorityBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            priorityLabel,
                            style: TextStyle(
                              color: priorityColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TaskDashboard extends StatelessWidget {
  const TaskDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final primaryColor = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;

    return BlocBuilder<TaskCubit, TaskState>(
      builder: (context, state) {
        if (state is! TaskLoaded) return const SizedBox();

        final totalCount = state.allTasks.length;
        final completedCount = state.allTasks.where((t) => t.isCompleted).length;
        final completionRate = totalCount == 0 ? 0.0 : completedCount / totalCount;

        String greetingTitle = 'Organize Your Day';
        String greetingSub = 'Stay focused, stay productive.';

        if (totalCount > 0) {
          if (completionRate == 1.0) {
            greetingTitle = 'All Done! 🎉';
            greetingSub = 'Amazing! You\'ve completed all tasks.';
          } else if (completionRate >= 0.5) {
            greetingTitle = 'Halfway There! 💪';
            greetingSub = 'Keep going, you\'re doing great!';
          } else {
            greetingTitle = 'Let\'s Make Progress!';
            greetingSub = '$completedCount of $totalCount tasks completed.';
          }
        }

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [AppTheme.surfaceDark, const Color(0xFF1E293B)]
                  : [Colors.white, const Color(0xFFF1F5F9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : const Color(0xFFE2E8F0)).withOpacity(isDark ? 0.25 : 0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('EEEE, MMM d').format(DateTime.now()),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                          fontSize: 12,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        greetingTitle,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${(completionRate * 100).toInt()}% Done',
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                greetingSub,
                style: textTheme.bodyMedium?.copyWith(
                  color: isDark ? AppTheme.textMutedDark : AppTheme.textMutedLight,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 14),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: completionRate),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                builder: (context, value, child) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: value,
                      backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                      minHeight: 6,
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
