import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:math';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata')); // Indian Standard Time

    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    
    await _notificationsPlugin.initialize(initSettings);

    await _scheduleDailyExpenseReminder();
    await _scheduleMonthlyBudgetReminder();
    await _scheduleRandomAdvices();
  }

  Future<void> _scheduleDailyExpenseReminder() async {
    try {
      await _notificationsPlugin.zonedSchedule(
        0,
        'Log Your Expenses',
        'Have you added your expenses for today? Keep your finances on track!',
        _nextInstanceOfTime(21, 0), // 9 PM
        const NotificationDetails(
          android: AndroidNotificationDetails('daily_expense', 'Daily Expense Reminders', channelDescription: 'Reminds to log expenses', importance: Importance.high),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time, // Repeats daily at same time
      );
    } catch (e) {
      print('Notification scheduling failed: $e');
    }
  }

  Future<void> _scheduleMonthlyBudgetReminder() async {
    try {
      await _notificationsPlugin.zonedSchedule(
        1,
        'New Month, New Budget!',
        'It\'s the 1st of the month! Set up your budget to stay ahead.',
        _nextInstanceOfFirstOfMonth(),
        const NotificationDetails(
          android: AndroidNotificationDetails('monthly_budget', 'Monthly Budget Reminders', importance: Importance.high),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfMonthAndTime,
      );
    } catch (e) {
      print('Notification scheduling failed: $e');
    }
  }

  Future<void> _scheduleRandomAdvices() async {
    final List<String> advices = [
      "Rule of 72: Divide 72 by your annual interest rate to see how many years it takes to double your money.",
      "Pay yourself first. Put aside a percentage of your income before paying any expenses.",
      "The 50/30/20 rule: 50% Needs, 30% Wants, 20% Savings.",
      "Don't buy what you don't need, or soon you will have to sell what you need.",
      "Time in the market beats timing the market.",
      "Compound interest is the eighth wonder of the world. He who understands it, earns it; he who doesn't, pays it.",
      "A budget is telling your money where to go instead of wondering where it went."
    ];

    // Cancel old randoms (ID 10-20) to reschedule fresh
    for (int i = 10; i < 20; i++) {
      await _notificationsPlugin.cancel(i);
    }

    final random = Random();
    final now = tz.TZDateTime.now(tz.local);
    
    // Schedule 5 random advices over the next 30 days
    for (int i = 0; i < 5; i++) {
      int randomDays = random.nextInt(30) + 1; // 1 to 30 days from now
      int randomHour = random.nextInt(10) + 10; // Between 10 AM and 8 PM
      
      final scheduledDate = now.add(Duration(days: randomDays));
      final finalDate = tz.TZDateTime(tz.local, scheduledDate.year, scheduledDate.month, scheduledDate.day, randomHour, 0);

      if (finalDate.isBefore(now)) continue;

      String selectedAdvice = advices[random.nextInt(advices.length)];

      try {
        await _notificationsPlugin.zonedSchedule(
          10 + i,
          'Financial Wisdom',
          selectedAdvice,
          finalDate,
          const NotificationDetails(
            android: AndroidNotificationDetails('random_advice', 'Financial Advice', importance: Importance.defaultImportance),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (e) {
        print('Notification scheduling failed: $e');
      }
    }
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  tz.TZDateTime _nextInstanceOfFirstOfMonth() {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, 1, 10, 0); // 10 AM on the 1st
    if (scheduledDate.isBefore(now)) {
      int nextMonth = now.month == 12 ? 1 : now.month + 1;
      int nextYear = now.month == 12 ? now.year + 1 : now.year;
      scheduledDate = tz.TZDateTime(tz.local, nextYear, nextMonth, 1, 10, 0);
    }
    return scheduledDate;
  }

  Future<void> requestPermissions(BuildContext context) async {
    const storage = FlutterSecureStorage();
    final hasAsked = await storage.read(key: 'has_asked_notifications');
    if (hasAsked == 'true') return;
    await storage.write(key: 'has_asked_notifications', value: 'true');

    if (!context.mounted) return;

    final bool? shouldRequest = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.notifications_active, color: Color(0xFF0F172A)),
              const SizedBox(width: 8),
              const Text('Stay on Track', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 20)),
            ],
          ),
          content: const Text(
            'We will send you a quick daily reminder to log your expenses, a monthly budget prompt, and random bits of financial wisdom to keep you growing. We promise not to spam you!',
            style: TextStyle(color: Colors.black87, fontSize: 15, height: 1.4),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Not Now', style: TextStyle(color: Color(0xFF757575), fontWeight: FontWeight.bold)),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text('Allow Notifications', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    if (shouldRequest == true) {
      await _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
      
      await _notificationsPlugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }
}
