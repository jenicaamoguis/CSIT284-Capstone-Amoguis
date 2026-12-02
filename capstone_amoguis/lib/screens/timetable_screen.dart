
import 'package:flutter/material.dart';

import '../models/class_schedule.dart';
import '../services/schedule_service.dart';

class TimetableScreen extends StatelessWidget {
  const TimetableScreen({super.key});

  static final Stream<List<ClassSchedule>> _scheduleStream =
      ScheduleService().getSchedules();

  static const double hourHeight = 60;
  static const double halfHourHeight = 30;
  static const double startHour = 6;
  static const double endHour = 21;

  static const List<String> weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> shortWeekdays = [
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
    'SUN',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    final today = DateTime.now().weekday;

    final headerColor = isDark
        ? const Color(0xFF401522)
        : const Color(0xFFEBD5B3);

    final headerText = isDark
        ? const Color(0xFFFFF5E6)
        : const Color(0xFF401522);

    final gridColor = isDark
        ? Colors.white.withValues(alpha: 0.15)
        : const Color(0xFF800000).withValues(alpha: 0.13);

    final totalHeight = (endHour - startHour) * hourHeight;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: const Text(
          'Weekly Timetable',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: StreamBuilder<List<ClassSchedule>>(
          stream: _scheduleStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 42,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Unable to load your timetable.',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }

            final schedules = snapshot.data ?? [];

            if (schedules.isEmpty) {
              return const Center(
                child: Text('No class schedules found.'),
              );
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = constraints.maxWidth;
                final horizontalPadding =
                    screenWidth < 400 ? 8.0 : 16.0;

                return ListView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    16,
                    horizontalPadding,
                    20,
                  ),
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_month_rounded,
                          color: colors.primary,
                          size: 25,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Your Weekly Schedule',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'View your classes from Monday to Sunday.',
                      style: TextStyle(
                        color: colors.onSurface.withValues(alpha: 0.65),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // RESPONSIVE WEEKLY TIMETABLE
                    LayoutBuilder(
                      builder: (context, tableConstraints) {
                        final tableWidth = tableConstraints.maxWidth;
                        final isPhone = tableWidth < 500;

                        final timeColumnWidth =
                            isPhone ? 47.0 : 68.0;

                        final dayWidth =
                            (tableWidth - timeColumnWidth) / 7;

                        return Column(
                          children: [
                            // DAY HEADERS
                            Row(
                              children: [
                                _headerCell(
                                  'TIME',
                                  timeColumnWidth,
                                  headerColor,
                                  headerText,
                                  fontSize: isPhone ? 8 : 10,
                                ),
                                ...List.generate(7, (index) {
                                  final isToday = today == index + 1;

                                  return _headerCell(
                                    shortWeekdays[index],
                                    dayWidth,
                                    headerColor,
                                    headerText,
                                    isToday: isToday,
                                    fontSize: isPhone ? 8 : 11,
                                  );
                                }),
                              ],
                            ),

                            // TIME LABELS AND CLASS COLUMNS
                            Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                // TIME COLUMN
                                Container(
                                  width: timeColumnWidth,
                                  height: totalHeight,
                                  color: isDark
                                      ? const Color(0xFF401522)
                                      : const Color(0xFFF2E7D8),
                                  child: Column(
                                    children: List.generate(
                                      15,
                                      (index) {
                                        final hour =
                                            startHour.toInt() + index;

                                        return SizedBox(
                                          height: hourHeight,
                                          child: Align(
                                            alignment: Alignment.topCenter,
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.only(
                                                top: 5,
                                              ),
                                              child: Text(
                                                _formatHour(hour),
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize:
                                                      isPhone ? 8 : 10,
                                                  fontWeight:
                                                      FontWeight.w500,
                                                  color: colors.onSurface
                                                      .withValues(
                                                    alpha: 0.75,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),

                                // MONDAY TO SUNDAY
                                ...List.generate(
                                  7,
                                  (index) {
                                    return SizedBox(
                                      width: dayWidth,
                                      height: totalHeight,
                                      child: _buildDayColumn(
                                        context,
                                        index + 1,
                                        dayWidth,
                                        totalHeight,
                                        gridColor,
                                        isDark,
                                        isPhone,
                                        schedules,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 18),

                    // LEGEND
                    Wrap(
                      spacing: 18,
                      runSpacing: 10,
                      children: [
                        _legendItem(
                          const Color(0xFFD4AF37),
                          'Onsite',
                          isDark,
                        ),
                        _legendItem(
                          const Color(0xFFB77B91),
                          'Online',
                          isDark,
                        ),
                      ],
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _headerCell(
    String label,
    double width,
    Color background,
    Color foreground, {
    bool isToday = false,
    double fontSize = 11,
  }) {
    return Container(
      width: width,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isToday
            ? const Color(0xFFD4AF37)
            : background,
        border: Border.all(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.55),
          width: 0.7,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isToday
                ? const Color(0xFF32101B)
                : foreground,
            fontWeight: FontWeight.bold,
            fontSize: fontSize,
          ),
        ),
      ),
    );
  }

  Widget _buildDayColumn(
    BuildContext context,
    int day,
    double width,
    double totalHeight,
    Color gridColor,
    bool isDark,
    bool isPhone,
    List<ClassSchedule> schedules,
  ) {
    final daySchedules = schedules
        .where((schedule) => schedule.dayOfWeek == day)
        .toList()
      ..sort(
        (a, b) => a.startMinutes.compareTo(b.startMinutes),
      );

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF190810)
            : const Color(0xFFFFFCF7),
        border: Border(
          right: BorderSide(
            color: gridColor,
            width: 0.7,
          ),
        ),
      ),
      child: Stack(
        children: [
          // GRID LINES
          Positioned.fill(
            child: CustomPaint(
              painter: TimetableGridPainter(
                lineColor: gridColor,
                halfHourHeight: halfHourHeight,
                totalHeight: totalHeight,
              ),
            ),
          ),

          // CLASS BLOCKS
          ...daySchedules.map((schedule) {
            final top =
                (schedule.startMinutes - startHour * 60) /
                    30 *
                    halfHourHeight;

            final height =
                (schedule.endMinutes - schedule.startMinutes) /
                    30 *
                    halfHourHeight;

            return Positioned(
              left: isPhone ? 1 : 3,
              right: isPhone ? 1 : 3,
              top: top,
              height: height,
              child: _classBlock(
                context,
                schedule,
                isPhone,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _classBlock(
    BuildContext context,
    ClassSchedule schedule,
    bool isPhone,
  ) {
    final blockColor = schedule.isOnline
        ? const Color(0xFFB77B91)
        : const Color(0xFFD4AF37);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: blockColor,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => _showClassDetails(
            context,
            schedule,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isPhone ? 1 : 3,
              vertical: 3,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  schedule.subjectCode,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF32101B),
                    fontWeight: FontWeight.bold,
                    fontSize: isPhone ? 7 : 10,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  schedule.locationLabel,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF32101B),
                    fontSize: isPhone ? 6 : 8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showClassDetails(
    BuildContext context,
    ClassSchedule schedule,
  ) {
    final colors = Theme.of(context).colorScheme;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                schedule.timetableLabel,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                schedule.descriptiveTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Divider(height: 28),
              _detailRow(
                context,
                Icons.calendar_today_outlined,
                _dayName(schedule.dayOfWeek),
              ),
              _detailRow(
                context,
                Icons.access_time,
                '${schedule.startTime} - ${schedule.endTime}',
              ),
              _detailRow(
                context,
                Icons.location_on_outlined,
                schedule.locationLabel,
              ),
              _detailRow(
                context,
                Icons.person_outline,
                schedule.instructor,
              ),
              _detailRow(
                context,
                Icons.menu_book_outlined,
                schedule.classType,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(
    BuildContext context,
    IconData icon,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _legendItem(
    Color color,
    String label,
    bool isDark,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 13,
          height: 13,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark
                ? const Color(0xFFFFF5E6)
                : const Color(0xFF401522),
          ),
        ),
      ],
    );
  }

  String _formatHour(int hour) {
    final displayHour = hour > 12 ? hour - 12 : hour;
    final period = hour >= 12 ? 'PM' : 'AM';

    return '$displayHour $period';
  }

  String _dayName(int day) {
    return weekdays[day - 1];
  }
}

class TimetableGridPainter extends CustomPainter {
  final Color lineColor;
  final double halfHourHeight;
  final double totalHeight;

  const TimetableGridPainter({
    required this.lineColor,
    required this.halfHourHeight,
    required this.totalHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.7;

    for (
      double y = 0;
      y <= totalHeight;
      y += halfHourHeight
    ) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant TimetableGridPainter oldDelegate,
  ) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.halfHourHeight != halfHourHeight ||
        oldDelegate.totalHeight != totalHeight;
  }
}
