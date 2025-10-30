import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart'; // ✅ hive_flutter needed
import 'package:intl/intl.dart';
import '../models/task_model.dart';
import '../services/hive_service.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HiveService _hiveService = HiveService();
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _notificationService.initializeNotifications();
  }

  // Format time nicely
  String formatTime(DateTime time) {
    return DateFormat('EEE, MMM d • hh:mm a').format(time);
  }

  void _addTask(BuildContext context) {
    TextEditingController titleController = TextEditingController();
    TextEditingController descController = TextEditingController();
    DateTime? selectedDateTime;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: StatefulBuilder(
          builder: (context, setModalState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Task Title'),
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedDateTime == null
                          ? 'No Time Selected'
                          : 'Deadline: ${formatTime(selectedDateTime!)}',
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (date != null) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (time != null) {
                          setModalState(() {
                            selectedDateTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 15),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add Task'),
                onPressed: () async {
                  if (titleController.text.isNotEmpty &&
                      selectedDateTime != null) {
                    final task = TaskModel(
                      title: titleController.text,
                      description: descController.text,
                      dateTime: selectedDateTime!,
                    );
                    await _hiveService.addTask(task);

                    // Schedule notifications
                    await _notificationService.scheduleNotification(
                      task,
                      task.dateTime.subtract(const Duration(minutes: 10)),
                      'Upcoming Task: ${task.title}',
                      'You have a task in 10 minutes!',
                    );
                    await _notificationService.scheduleNotification(
                      task,
                      task.dateTime,
                      'Task Deadline Reached: ${task.title}',
                      'Time is up for this task!',
                    );

                    if (context.mounted) Navigator.pop(context);
                  }
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _editTask(TaskModel task, int index) {
    TextEditingController titleController =
    TextEditingController(text: task.title);
    TextEditingController descController =
    TextEditingController(text: task.description);
    DateTime selectedDateTime = task.dateTime;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: StatefulBuilder(
          builder: (context, setModalState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Edit Title'),
              ),
              TextField(
                controller: descController,
                decoration:
                const InputDecoration(labelText: 'Edit Description'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text('Deadline: ${formatTime(selectedDateTime)}'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDateTime,
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (date != null) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime:
                          TimeOfDay.fromDateTime(selectedDateTime),
                        );
                        if (time != null) {
                          setModalState(() {
                            selectedDateTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 15),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Save Changes'),
                onPressed: () async {
                  task.title = titleController.text;
                  task.description = descController.text;
                  task.dateTime = selectedDateTime;

                  await _hiveService.updateTask(index, task);
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📝 My ToDo List'),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),
      body: ValueListenableBuilder<Box<TaskModel>>(
        valueListenable: Hive.box<TaskModel>('tasksBox').listenable(),
        builder: (context, box, _) {
          if (box.isEmpty) {
            return const Center(child: Text('No tasks yet. Add some!'));
          }
          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              final task = box.getAt(index)!;
              return Card(
                margin:
                const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  title: Text(task.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 18)),
                  subtitle: Text(
                    "${task.description}\n${formatTime(task.dateTime)}",
                    style: const TextStyle(height: 1.5),
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'edit') {
                        _editTask(task, index);
                      } else if (value == 'delete') {
                        await _hiveService.deleteTask(index);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
        onPressed: () => _addTask(context),
      ),
    );
  }
}
