// todo_checklist.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';

class TodoChecklistWidget extends StatefulWidget {
  final String babyId;

  const TodoChecklistWidget({super.key, required this.babyId});

  @override
  State<TodoChecklistWidget> createState() => _TodoChecklistWidgetState();
}

class _TodoChecklistWidgetState extends State<TodoChecklistWidget> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  final _taskController = TextEditingController();
  final _notesController = TextEditingController();

  // Categories for tasks
  final List<String> _categories = [
    'All',
    'Daily Care',
    'Doctor Visits',
    'Shopping',
    'Baby Activities',
    'Household',
    'Others',
  ];
  String _selectedCategory = 'All';

  // Priority levels
  final Map<String, Color> _priorityColors = {
    'Low': Colors.green,
    'Medium': Colors.orange,
    'High': Colors.red,
  };

  // Assigned to options
  final List<String> _assignedToOptions = ['Mom', 'Dad', 'Both'];

  // For creating/editing tasks
  bool _isAddingOrEditing = false;
  String? _editingTaskId;
  String _taskCategory = 'Daily Care';
  String _taskPriority = 'Medium';
  String _taskAssignedTo = 'Both';
  DateTime? _taskDueDate;

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  String get _currentUserName =>
      _auth.currentUser?.displayName ??
      _auth.currentUser?.email?.split('@')[0] ??
      'Parent';

  String get _parentName => _currentUserName;

  Future<void> _toggleTaskCompletion(String taskId, bool completed) async {
    try {
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('todo_tasks')
          .doc(taskId)
          .update({
            'completed': !completed,
            'completedAt': !completed ? FieldValue.serverTimestamp() : null,
            'completedBy': !completed ? _currentUserName : null,
            'updatedAt': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteTask(String taskId) async {
    try {
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('todo_tasks')
          .doc(taskId)
          .delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task deleted!'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _editTask(DocumentSnapshot task) {
    final data = task.data() as Map<String, dynamic>;
    _taskController.text = data['title'] ?? '';
    _notesController.text = data['notes'] ?? '';
    _taskCategory = data['category'] ?? 'Daily Care';
    _taskPriority = data['priority'] ?? 'Medium';
    _taskAssignedTo = data['assignedTo'] ?? 'Both';
    _taskDueDate = data['dueDate'] != null
        ? (data['dueDate'] as Timestamp).toDate()
        : null;
    _editingTaskId = task.id;

    setState(() {
      _isAddingOrEditing = true;
    });
  }

  void _resetForm() {
    _taskController.clear();
    _notesController.clear();
    _taskCategory = 'Daily Care';
    _taskPriority = 'Medium';
    _taskAssignedTo = 'Both';
    _taskDueDate = null;
  }

  Widget _buildTaskForm() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _editingTaskId != null ? 'Edit Task' : 'Add New Task',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Task Title
          TextField(
            controller: _taskController,
            decoration: const InputDecoration(
              labelText: 'Task Title',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          // Category and Priority Row
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _taskCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories.skip(1).map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _taskCategory = value!;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _taskPriority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                  ),
                  items: _priorityColors.keys.map((priority) {
                    return DropdownMenuItem(
                      value: priority,
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: _priorityColors[priority],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(priority),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _taskPriority = value!;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Assigned To and Due Date Row
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _taskAssignedTo,
                  decoration: const InputDecoration(
                    labelText: 'Assigned To',
                    border: OutlineInputBorder(),
                  ),
                  items: _assignedToOptions.map((option) {
                    return DropdownMenuItem(value: option, child: Text(option));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _taskAssignedTo = value!;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _taskDueDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() {
                        _taskDueDate = date;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          _taskDueDate != null
                              ? DateFormat('MMM dd, yyyy').format(_taskDueDate!)
                              : 'Due Date (Optional)',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _addOrUpdateTask,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    _editingTaskId != null ? 'Update Task' : 'Add Task',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () {
                  _resetForm();
                  setState(() {
                    _isAddingOrEditing = false;
                    _editingTaskId = null;
                  });
                },
                child: const Text('Cancel'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(DocumentSnapshot task) {
    final data = task.data() as Map<String, dynamic>;
    final title = data['title'] ?? '';
    final category = data['category'] ?? '';
    final priority = data['priority'] ?? 'Medium';
    final assignedTo = data['assignedTo'] ?? '';
    final completed = data['completed'] ?? false;
    final createdBy = data['createdBy'] ?? '';
    final dueDate = data['dueDate'] != null
        ? (data['dueDate'] as Timestamp).toDate()
        : null;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Checkbox(
          value: completed,
          onChanged: (value) {
            _toggleTaskCompletion(task.id, completed);
          },
          activeColor: Colors.pinkAccent,
        ),
        title: Text(
          title,
          style: TextStyle(
            decoration: completed ? TextDecoration.lineThrough : null,
            color: completed ? Colors.grey : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _priorityColors[priority],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text('$priority • $category'),
              ],
            ),
            if (assignedTo.isNotEmpty) Text('Assigned to: $assignedTo'),
            if (dueDate != null)
              Text(
                'Due: ${DateFormat('MMM dd, yyyy').format(dueDate)}',
                style: TextStyle(
                  color: dueDate.isBefore(DateTime.now()) ? Colors.red : null,
                ),
              ),
            if (createdBy.isNotEmpty) Text('Created by: $createdBy'),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'edit',
              child: const Row(
                children: [Icon(Icons.edit), SizedBox(width: 8), Text('Edit')],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: const Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete'),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'edit') {
              _editTask(task);
            } else if (value == 'delete') {
              _showDeleteConfirmation(task.id);
            }
          },
        ),
      ),
    );
  }

  void _showDeleteConfirmation(String taskId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteTask(taskId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _taskController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _initializeNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);
    await _notifications.initialize(initSettings);
  }

  Future<void> _scheduleNotification(
    String taskId,
    String taskTitle,
    DateTime dueDate,
  ) async {
    final androidDetails = AndroidNotificationDetails(
      'todo_reminder',
      'To-Do Reminders',
      importance: Importance.high,
      priority: Priority.high,
    );
    final details = NotificationDetails(android: androidDetails);

    await _notifications.zonedSchedule(
      taskId.hashCode,
      'Task Reminder',
      'Task "$taskTitle" is due now!',
      tz.TZDateTime.from(dueDate, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _addOrUpdateTask() async {
    final taskText = _taskController.text.trim();
    if (taskText.isEmpty) return;

    try {
      final data = {
        'title': taskText,
        'category': _taskCategory,
        'priority': _taskPriority,
        'assignedTo': _taskAssignedTo,
        'dueDate': _taskDueDate != null
            ? Timestamp.fromDate(_taskDueDate!)
            : null,
        'notes': _notesController.text.trim(),
        'completed': false,
        'createdBy': _parentName,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': _parentName,
      };

      if (_editingTaskId == null) {
        // Add new
        final docRef = await _firestore
            .collection('families')
            .doc(widget.babyId)
            .collection('todo_tasks')
            .add(data);

        if (_taskDueDate != null) {
          _scheduleNotification(docRef.id, taskText, _taskDueDate!);
        }
      } else {
        // Update existing
        final updateData = Map<String, dynamic>.from(data);
        updateData.remove(
          'createdAt',
        ); // Don't update createdAt for existing tasks
        await _firestore
            .collection('families')
            .doc(widget.babyId)
            .collection('todo_tasks')
            .doc(_editingTaskId)
            .update(updateData);

        if (_taskDueDate != null) {
          _scheduleNotification(_editingTaskId!, taskText, _taskDueDate!);
        }
      }

      final isEditing = _editingTaskId != null;

      setState(() {
        _isAddingOrEditing = false;
        _editingTaskId = null;
        _taskController.clear();
        _notesController.clear();
        _taskDueDate = null;
        _taskCategory = 'Daily Care';
        _taskPriority = 'Low';
        _taskAssignedTo = 'Both';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing ? 'Task updated!' : 'Task added!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Category Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: _categories.map((cat) {
              final isSelected = _selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = cat;
                    });
                  },
                  selectedColor: Colors.pink.shade200,
                  backgroundColor: Colors.grey.shade300,
                ),
              );
            }).toList(),
          ),
        ),

        // Add/Edit Task Form
        if (_isAddingOrEditing)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    TextField(
                      controller: _taskController,
                      decoration: const InputDecoration(
                        labelText: 'Task Title',
                        prefixIcon: Icon(Icons.task),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _taskCategory,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                            ),
                            items: _categories
                                .where((c) => c != 'All')
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _taskCategory = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _taskPriority,
                            decoration: const InputDecoration(
                              labelText: 'Priority',
                            ),
                            items: _priorityColors.keys
                                .map(
                                  (p) => DropdownMenuItem(
                                    value: p,
                                    child: Text(p),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _taskPriority = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _taskAssignedTo,
                            decoration: const InputDecoration(
                              labelText: 'Assign To',
                            ),
                            items: _assignedToOptions
                                .map(
                                  (a) => DropdownMenuItem(
                                    value: a,
                                    child: Text(a),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null)
                                setState(() => _taskAssignedTo = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final now = DateTime.now();
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _taskDueDate ?? now,
                                firstDate: now,
                                lastDate: DateTime(now.year + 2),
                              );
                              if (picked != null) {
                                setState(() {
                                  _taskDueDate = picked;
                                });
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Due Date',
                                prefixIcon: Icon(Icons.calendar_today),
                              ),
                              child: Text(
                                _taskDueDate != null
                                    ? '${_taskDueDate!.day}/${_taskDueDate!.month}/${_taskDueDate!.year}'
                                    : 'Select Date',
                                style: TextStyle(
                                  color: _taskDueDate != null
                                      ? Colors.black
                                      : Colors.grey.shade600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        prefixIcon: Icon(Icons.note),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            _resetForm();
                            setState(() {
                              _isAddingOrEditing = false;
                              _editingTaskId = null;
                            });
                          },
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: _addOrUpdateTask,
                          child: Text(
                            _editingTaskId == null ? 'Add' : 'Update',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

        // Tasks List
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _firestore
                .collection('families')
                .doc(widget.babyId)
                .collection('todo_tasks')
                .orderBy('dueDate')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError)
                return Center(child: Text('Error: ${snapshot.error}'));
              if (!snapshot.hasData)
                return const Center(child: CircularProgressIndicator());

              final allTasks = snapshot.data!.docs;
              final tasks = _selectedCategory == 'All'
                  ? allTasks
                  : allTasks.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return (data['category'] ?? '') == _selectedCategory;
                    }).toList();

              if (tasks.isEmpty) {
                return Center(
                  child: Text(
                    'No tasks found in "$_selectedCategory" category.',
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final doc = tasks[index];
                  final data = doc.data() as Map<String, dynamic>;
                  final completed = data['completed'] as bool? ?? false;

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: Checkbox(
                        value: completed,
                        onChanged: (_) =>
                            _toggleTaskCompletion(doc.id, completed),
                        activeColor: Colors.pinkAccent,
                      ),
                      title: Text(
                        data['title'] ?? '',
                        style: TextStyle(
                          decoration: completed
                              ? TextDecoration.lineThrough
                              : null,
                          fontWeight: FontWeight.w600,
                          color: completed ? Colors.grey : Colors.black,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Category: ${data['category']} | Priority: ${data['priority']} | Assigned to: ${data['assignedTo']}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          if (data['dueDate'] != null)
                            Text(
                              'Due: ${DateTime.fromMillisecondsSinceEpoch((data['dueDate'] as Timestamp).millisecondsSinceEpoch).toLocal().toString().split(' ')[0]}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          if ((data['notes'] ?? '').isNotEmpty)
                            Text(
                              'Notes: ${data['notes']}',
                              style: const TextStyle(fontSize: 12),
                            ),
                        ],
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            _editTask(doc);
                          } else if (value == 'delete') {
                            _showDeleteConfirmation(doc.id);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text('Edit'),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),

        // Add new task button
        if (!_isAddingOrEditing)
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add_task),
              label: const Text('Add New Task'),
              onPressed: () {
                setState(() {
                  _isAddingOrEditing = true;
                  _editingTaskId = null;
                  _taskController.clear();
                  _notesController.clear();
                  _taskDueDate = null;
                  _taskCategory = 'Daily Care';
                  _taskPriority = 'Low';
                  _taskAssignedTo = 'Both';
                });
              },
            ),
          ),
      ],
    );
  }
}
