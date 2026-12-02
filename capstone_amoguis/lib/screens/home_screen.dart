
import 'package:flutter/material.dart';

import '../theme_controller.dart';
import '../widgets/class_card.dart';
import '../services/schedule_service.dart';
import '../models/class_schedule.dart';

class HomeScreen extends StatelessWidget {
  final ThemeController themeController;

  const HomeScreen({super.key, required this.themeController});

  static const Color deepMaroon = Color(0xFF240811);
  static const Color cardMaroon = Color(0xFF401522);
  static const Color gold = Color(0xFFD4AF37);
  static const Color lightGold = Color(0xFFF2D58A);
  static const Color cream = Color(0xFFFFF5E6);
  static const Color lightBackground = Color(0xFFFFF8ED);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF2B1A1A);
  static const Color mutedLightText = Color(0xFF765B50);

  static final ScheduleService _scheduleService = ScheduleService();

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 600;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? deepMaroon : lightBackground;
    final cardColor = isDark ? cardMaroon : lightCard;
    final primaryTextColor = isDark ? cream : lightText;
    final secondaryTextColor =
        isDark ? const Color(0xFFE8D8C0) : mutedLightText;
    final accentColor = isDark ? lightGold : const Color(0xFF800000);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: primaryTextColor,
        elevation: 0,
        title: Text(
          'ClassSchedule',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: primaryTextColor,
          ),
        ),
        actions: [
          PopupMenuButton<ThemeMode>(
            tooltip: 'Change appearance',
            icon: Icon(Icons.palette_outlined, color: accentColor),
            onSelected: themeController.setThemeMode,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: ThemeMode.system,
                child: Text('System Default'),
              ),
              const PopupMenuItem(
                value: ThemeMode.light,
                child: Text('Light Mode'),
              ),
              const PopupMenuItem(
                value: ThemeMode.dark,
                child: Text('Dark Mode'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 750),
            child: StreamBuilder<DateTime>(
              stream: Stream.periodic(
                const Duration(seconds: 1),
                (_) => DateTime.now(),
              ),
              initialData: DateTime.now(),
              builder: (context, clockSnapshot) {
                final now = clockSnapshot.data ?? DateTime.now();

                return StreamBuilder<List<ClassSchedule>>(
                  stream: _scheduleService.getSchedules(),
                  builder: (context, scheduleSnapshot) {
                    final todaySchedules =
                        (scheduleSnapshot.data ?? [])
                            .where((schedule) =>
                                schedule.dayOfWeek == now.weekday)
                            .toList()
                          ..sort((a, b) =>
                              a.startMinutes.compareTo(b.startMinutes));

                    return ListView(
                      padding: EdgeInsets.all(isWide ? 28 : 20),
                      children: [
                        const SizedBox(height: 12),

                        Text(
                          '${_getGreeting(now)}, Teknoy! ✨',
                          style: TextStyle(
                            color: primaryTextColor,
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          "Here's your schedule for today.",
                          style: TextStyle(
                            color: secondaryTextColor,
                            fontSize: 15,
                          ),
                        ),

                        const SizedBox(height: 28),

                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: gold.withValues(alpha: 0.65),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: isDark ? 0.2 : 0.07,
                                ),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_month_outlined,
                                    color: accentColor,
                                  ),
                                  const SizedBox(width: 9),
                                  Text(
                                    'TODAY',
                                    style: TextStyle(
                                      color: accentColor,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              Text(
                                _formatDate(now),
                                style: TextStyle(
                                  color: primaryTextColor,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 22),

                              Divider(
                                color: gold.withValues(alpha: 0.35),
                              ),

                              const SizedBox(height: 18),

                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time_rounded,
                                    color: accentColor,
                                  ),
                                  const SizedBox(width: 9),
                                  Text(
                                    'LIVE TIME',
                                    style: TextStyle(
                                      color: accentColor,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  const Spacer(),
                                  const Icon(
                                    Icons.circle,
                                    color: Color(0xFF75D69C),
                                    size: 9,
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'LIVE',
                                    style: TextStyle(
                                      color: Color(0xFF75D69C),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  _formatTime(now),
                                  style: TextStyle(
                                    color: accentColor,
                                    fontSize: 38,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                'PHILIPPINE STANDARD TIME (PHT)',
                                style: TextStyle(
                                  color: secondaryTextColor,
                                  fontSize: 11,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        Row(
                          children: [
                            Icon(
                              Icons.school_outlined,
                              color: accentColor,
                              size: 25,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "Today's Classes",
                              style: TextStyle(
                                color: primaryTextColor,
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        if (scheduleSnapshot.connectionState ==
                                ConnectionState.waiting &&
                            !scheduleSnapshot.hasData)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(28),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (scheduleSnapshot.hasError)
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              'Unable to load schedules. Please check your internet connection and try again.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: primaryTextColor,
                                fontSize: 15,
                              ),
                            ),
                          )
                        else if (todaySchedules.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.event_available_outlined,
                                  color: accentColor,
                                  size: 48,
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'No classes scheduled for today.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: primaryTextColor,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...todaySchedules.map(
                            (schedule) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: ClassCard(schedule: schedule),
                            ),
                          ),

                        const SizedBox(height: 24),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  String _getGreeting(DateTime time) {
    if (time.hour < 12) {
      return 'Good morning';
    } else if (time.hour < 18) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }

  String _formatDate(DateTime date) {
    return '${_weekdayName(date.weekday)}, '
        '${_monthName(date.month)} ${date.day}, ${date.year}';
  }

  String _formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final second = time.second.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute:$second $period';
  }

  String _weekdayName(int day) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return days[day - 1];
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month - 1];
  }
}
