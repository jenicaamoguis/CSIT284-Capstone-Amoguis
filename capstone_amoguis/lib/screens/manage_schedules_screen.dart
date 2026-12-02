
import 'package:flutter/material.dart';

import '../models/class_schedule.dart';
import '../services/schedule_service.dart';

class ManageSchedulesScreen extends StatefulWidget {
  const ManageSchedulesScreen({super.key});

  @override
  State<ManageSchedulesScreen> createState() =>
      _ManageSchedulesScreenState();
}

class _ManageSchedulesScreenState extends State<ManageSchedulesScreen> {
  final ScheduleService _scheduleService = ScheduleService();

  late final Stream<List<ClassSchedule>> _scheduleStream;

  static const List<String> _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _scheduleStream = _scheduleService.getSchedules();
  }

  String _dayName(int day) {
    if (day < 1 || day > 7) {
      return 'Unknown day';
    }

    return _days[day - 1];
  }

  Future<void> _showScheduleForm({ClassSchedule? schedule}) async {
    final formKey = GlobalKey<FormState>();

    final subjectCodeController =
        TextEditingController(text: schedule?.subjectCode ?? '');
    final titleController =
        TextEditingController(text: schedule?.descriptiveTitle ?? '');
    final sectionController =
        TextEditingController(text: schedule?.section ?? '');
    final roomController =
        TextEditingController(text: schedule?.room ?? '');
    final instructorController =
        TextEditingController(text: schedule?.instructor ?? '');

    int selectedDay = schedule?.dayOfWeek ?? DateTime.monday;
    String selectedClassType = schedule?.classType ?? 'LEC';
    bool isOnline = schedule?.isOnline ?? false;

    TimeOfDay startTime = TimeOfDay(
      hour: schedule?.startHour ?? 8,
      minute: schedule?.startMinute ?? 0,
    );

    TimeOfDay endTime = TimeOfDay(
      hour: schedule?.endHour ?? 9,
      minute: schedule?.endMinute ?? 0,
    );

    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              Future<void> pickStartTime() async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: startTime,
                );

                if (picked != null) {
                  setDialogState(() {
                    startTime = picked;
                  });
                }
              }

              Future<void> pickEndTime() async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: endTime,
                );

                if (picked != null) {
                  setDialogState(() {
                    endTime = picked;
                  });
                }
              }

              return AlertDialog(
                title: Text(
                  schedule == null ? 'Add Schedule' : 'Edit Schedule',
                ),
                content: SizedBox(
                  width: 420,
                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextFormField(
                            controller: subjectCodeController,
                            decoration: const InputDecoration(
                              labelText: 'Subject Code',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'Enter a subject code'
                                    : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: titleController,
                            decoration: const InputDecoration(
                              labelText: 'Descriptive Title',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'Enter a subject title'
                                    : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: sectionController,
                            decoration: const InputDecoration(
                              labelText: 'Section',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'Enter a section'
                                    : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: instructorController,
                            decoration: const InputDecoration(
                              labelText: 'Instructor',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'Enter an instructor'
                                    : null,
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int>(
                            initialValue: selectedDay,
                            decoration: const InputDecoration(
                              labelText: 'Day',
                              border: OutlineInputBorder(),
                            ),
                            items: List.generate(7, (index) {
                              return DropdownMenuItem(
                                value: index + 1,
                                child: Text(_days[index]),
                              );
                            }),
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() {
                                  selectedDay = value;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: selectedClassType,
                            decoration: const InputDecoration(
                              labelText: 'Class Type',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'LEC',
                                child: Text('Lecture (LEC)'),
                              ),
                              DropdownMenuItem(
                                value: 'LAB',
                                child: Text('Laboratory (LAB)'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() {
                                  selectedClassType = value;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Online Class'),
                            value: isOnline,
                            onChanged: (value) {
                              setDialogState(() {
                                isOnline = value;
                              });
                            },
                          ),
                          if (!isOnline) ...[
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: roomController,
                              decoration: const InputDecoration(
                                labelText: 'Room / Location',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) =>
                                  !isOnline &&
                                          (value == null ||
                                              value.trim().isEmpty)
                                      ? 'Enter a room or location'
                                      : null,
                            ),
                          ],
                          const SizedBox(height: 16),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Class Time',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: pickStartTime,
                              icon: const Icon(Icons.access_time),
                              label: Text(
                                'Start: ${startTime.format(context)}',
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: pickEndTime,
                              icon: const Icon(Icons.access_time),
                              label: Text(
                                'End: ${endTime.format(context)}',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) {
                        return;
                      }

                      final startMinutes =
                          startTime.hour * 60 + startTime.minute;
                      final endMinutes =
                          endTime.hour * 60 + endTime.minute;

                      if (endMinutes <= startMinutes) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'End time must be later than start time.',
                            ),
                          ),
                        );
                        return;
                      }

                      Navigator.pop(dialogContext, true);
                    },
                    child: Text(schedule == null ? 'Add' : 'Save'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (!mounted) return;

      if (result == true) {
        final newSchedule = ClassSchedule(
          documentId: schedule?.documentId,
          subjectCode: subjectCodeController.text.trim(),
          descriptiveTitle: titleController.text.trim(),
          section: sectionController.text.trim(),
          room: isOnline ? 'ONLINE' : roomController.text.trim(),
          instructor: instructorController.text.trim(),
          isOnline: isOnline,
          classType: selectedClassType,
          dayOfWeek: selectedDay,
          startTime: startTime.format(context),
          endTime: endTime.format(context),
          startHour: startTime.hour,
          startMinute: startTime.minute,
          endHour: endTime.hour,
          endMinute: endTime.minute,
        );

        try {
          if (schedule == null) {
            await _scheduleService.addSchedule(newSchedule);
          } else {
            await _scheduleService.updateSchedule(
              schedule.documentId!,
              newSchedule,
            );
          }

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                schedule == null
                    ? 'Schedule added successfully.'
                    : 'Schedule updated successfully.',
              ),
            ),
          );
        } catch (error) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Unable to save schedule: $error')),
          );
        }
      }
    } finally {
      subjectCodeController.dispose();
      titleController.dispose();
      sectionController.dispose();
      roomController.dispose();
      instructorController.dispose();
    }
  }

  Future<void> _deleteSchedule(ClassSchedule schedule) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Schedule?'),
          content: Text(
            'Are you sure you want to delete '
            '${schedule.subjectCode} - ${schedule.section}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    try {
      if (schedule.documentId == null) {
        throw Exception('Schedule document ID is missing.');
      }

      await _scheduleService.deleteSchedule(schedule.documentId!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Schedule deleted successfully.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete schedule: $error')),
      );
    }
  }

  Widget _buildScheduleCard(ClassSchedule schedule) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '${schedule.subjectCode} - ${schedule.section}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Edit schedule',
                  onPressed: () => _showScheduleForm(schedule: schedule),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete schedule',
                  onPressed: () => _deleteSchedule(schedule),
                  icon: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ),
            Text(
              schedule.descriptiveTitle,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Chip(
                  avatar: const Icon(Icons.calendar_today, size: 16),
                  label: Text(_dayName(schedule.dayOfWeek)),
                ),
                Chip(
                  avatar: const Icon(Icons.access_time, size: 16),
                  label: Text(
                    '${schedule.startTime} - ${schedule.endTime}',
                  ),
                ),
                Chip(
                  avatar: const Icon(Icons.location_on_outlined, size: 16),
                  label: Text(schedule.locationLabel),
                ),
                Chip(label: Text(schedule.classType)),
              ],
            ),
            Text(
              'Instructor: ${schedule.instructor}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Schedules'),
        centerTitle: true,
      ),
      body: StreamBuilder<List<ClassSchedule>>(
        stream: _scheduleStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Unable to load schedules: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final schedules = [...?snapshot.data];

          if (schedules.isEmpty) {
            return const Center(
              child: Text('No schedules found. Add your first schedule.'),
            );
          }

          schedules.sort((a, b) {
            final dayComparison = a.dayOfWeek.compareTo(b.dayOfWeek);

            if (dayComparison != 0) {
              return dayComparison;
            }

            return a.startMinutes.compareTo(b.startMinutes);
          });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: schedules.length,
            itemBuilder: (context, index) {
              return _buildScheduleCard(schedules[index]);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showScheduleForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Schedule'),
      ),
    );
  }
}
