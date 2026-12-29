import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'task.dart';

/// Filter options for viewing tasks.
enum TaskFilter { all, active, done }

/// Main screen displaying the to-do input bar, filters, and list of tasks.
class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  static const String _storageKey = 'tasks';

  final List<Task> _tasks = [];
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = true;
  TaskFilter _filter = TaskFilter.all;

  int get _remainingCount => _tasks.where((task) => !task.isDone).length;
  int get _completedCount => _tasks.where((task) => task.isDone).length;

  List<Task> get _filteredTasks {
    switch (_filter) {
      case TaskFilter.all:
        return _tasks;
      case TaskFilter.active:
        return _tasks.where((task) => !task.isDone).toList();
      case TaskFilter.done:
        return _tasks.where((task) => task.isDone).toList();
    }
  }

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        final loaded = decoded
            .map((item) => Task.fromJson(item as Map<String, dynamic>))
            .toList();
        if (!mounted) return;
        setState(() {
          _tasks
            ..clear()
            ..addAll(loaded);
          _isLoading = false;
        });
        return;
      } catch (_) {
        // Ignore corrupted stored data and start with an empty list.
      }
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_tasks.map((task) => task.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  void _addTask() {
    final title = _controller.text.trim();
    if (title.isEmpty) return;

    setState(() {
      _tasks.add(
        Task(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: title,
        ),
      );
      _controller.clear();
    });
    _saveTasks();
  }

  void _toggleTask(Task task) {
    setState(() {
      task.isDone = !task.isDone;
    });
    _saveTasks();
  }

  void _deleteTask(String id) {
    setState(() {
      _tasks.removeWhere((task) => task.id == id);
    });
    _saveTasks();
  }

  void _clearCompleted() {
    setState(() {
      _tasks.removeWhere((task) => task.isDone);
    });
    _saveTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: 'New task',
                      hintText: 'Add a new task...',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _addTask,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
          ),
          if (_tasks.isNotEmpty) _buildFilterBar(),
          Expanded(
            child: _buildTaskList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          spacing: 8,
          runSpacing: 4,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Wrap(
              spacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _filter == TaskFilter.all,
                  onSelected: (_) => setState(() => _filter = TaskFilter.all),
                ),
                ChoiceChip(
                  label: const Text('Active'),
                  selected: _filter == TaskFilter.active,
                  onSelected: (_) =>
                      setState(() => _filter = TaskFilter.active),
                ),
                ChoiceChip(
                  label: const Text('Done'),
                  selected: _filter == TaskFilter.done,
                  onSelected: (_) => setState(() => _filter = TaskFilter.done),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    '$_remainingCount left',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                if (_completedCount > 0) ...[
                  const SizedBox(width: 4),
                  TextButton(
                    onPressed: _clearCompleted,
                    child: const Text('Clear done'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyMessage(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildTaskList() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading tasks'),
      );
    }

    if (_tasks.isEmpty) {
      return _buildEmptyMessage('No tasks yet. Add one above!');
    }

    final visibleTasks = _filteredTasks;
    if (visibleTasks.isEmpty) {
      final message = _filter == TaskFilter.active
          ? 'No active tasks.'
          : 'No completed tasks yet.';
      return _buildEmptyMessage(message);
    }

    final mutedColor = Theme.of(context).colorScheme.onSurfaceVariant;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      itemCount: visibleTasks.length,
      itemBuilder: (context, index) {
        final task = visibleTasks[index];
        return Card(
          key: ValueKey(task.id),
          margin: const EdgeInsets.only(bottom: 8),
          child: CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            value: task.isDone,
            onChanged: (_) => _toggleTask(task),
            title: Text(
              task.title,
              style: task.isDone
                  ? TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: mutedColor,
                    )
                  : null,
            ),
            secondary: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete ${task.title}',
              onPressed: () => _deleteTask(task.id),
            ),
          ),
        );
      },
    );
  }
}
