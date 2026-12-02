
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/timetable_screen.dart';
import 'screens/manage_schedules_screen.dart';
import 'theme_controller.dart';
import 'widgets/navigation_bar.dart';
import 'data/schedule_data.dart';
import 'services/notification_service.dart';
import 'services/schedule_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }

  await ScheduleService().seedInitialSchedulesIfEmpty(
    sampleSchedules,
  );

  await NotificationService.initialize();

  final themeController = ThemeController();
  await themeController.loadTheme();

  runApp(ClassScheduleApp(themeController: themeController));
}

class ClassScheduleApp extends StatelessWidget {
  final ThemeController themeController;

  const ClassScheduleApp({super.key, required this.themeController});

  static const Color maroon = Color(0xFF800000);
  static const Color darkMaroon = Color(0xFF240811);
  static const Color cardMaroon = Color(0xFF401522);
  static const Color gold = Color(0xFFD4AF37);
  static const Color lightGold = Color(0xFFF2D58A);
  static const Color cream = Color(0xFFFFF8ED);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeController,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Class Schedule Viewer',
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: maroon,
              brightness: Brightness.light,
            ).copyWith(
              primary: maroon,
              secondary: gold,
              surface: cream,
              onSurface: const Color(0xFF2B1A1A),
            ),
            scaffoldBackgroundColor: cream,
            appBarTheme: const AppBarTheme(
              backgroundColor: cream,
              foregroundColor: maroon,
              elevation: 0,
              centerTitle: true,
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: const Color(0xFFF0E5D5),
              indicatorColor: const Color(0xFFE4C9A8),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                return IconThemeData(
                  color: states.contains(WidgetState.selected)
                      ? maroon
                      : const Color(0xFF765B50),
                );
              }),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                return TextStyle(
                  color: states.contains(WidgetState.selected)
                      ? maroon
                      : const Color(0xFF765B50),
                  fontWeight: FontWeight.w600,
                );
              }),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: maroon,
              brightness: Brightness.dark,
            ).copyWith(
              primary: lightGold,
              secondary: gold,
              surface: cardMaroon,
              onSurface: cream,
            ),
            scaffoldBackgroundColor: darkMaroon,
            appBarTheme: const AppBarTheme(
              backgroundColor: darkMaroon,
              foregroundColor: cream,
              elevation: 0,
              centerTitle: true,
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: const Color(0xFF2B1A1A),
              indicatorColor: const Color(0xFF654047),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                return IconThemeData(
                  color: states.contains(WidgetState.selected)
                      ? lightGold
                      : const Color(0xFFD8C5C5),
                );
              }),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                return TextStyle(
                  color: states.contains(WidgetState.selected)
                      ? cream
                      : const Color(0xFFD8C5C5),
                  fontWeight: FontWeight.w600,
                );
              }),
            ),
          ),
          themeMode: themeController.themeMode,
          home: MainNavigation(themeController: themeController),
        );
      },
    );
  }
}

class MainNavigation extends StatefulWidget {
  final ThemeController themeController;

  const MainNavigation({super.key, required this.themeController});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setupNotifications();
    });
  }

  Future<void> _setupNotifications() async {
    final permissionGranted =
        await NotificationService.requestPermission();

    if (permissionGranted) {
      await NotificationService.scheduleWeeklyReminders(
        sampleSchedules,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(themeController: widget.themeController),
      const TimetableScreen(),
      const ManageSchedulesScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: AppNavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }
}
