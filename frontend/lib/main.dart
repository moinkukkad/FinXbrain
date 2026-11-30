import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'providers/user_provider.dart';
import 'providers/expense_provider.dart';
import 'providers/portfolio_provider.dart';
import 'providers/budget_provider.dart';
import 'providers/goal_provider.dart';
import 'providers/stock_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/verify_email_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_wrapper.dart';
import 'screens/expense_tracker_screen.dart';
import 'screens/budget_planner_screen.dart';
import 'screens/sip_calculator_screen.dart';
import 'screens/goal_planning_screen.dart';
import 'screens/portfolio_screen.dart';
import 'screens/ai_insights_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/loan_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/premium_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }
  
  if (!kIsWeb && !kDebugMode) {
    await FirebaseAppCheck.instance.activate(
      // ignore: deprecated_member_use
      androidProvider: AndroidProvider.playIntegrity,
      // ignore: deprecated_member_use
      appleProvider: AppleProvider.deviceCheck,
    );
  }
  
  if (kIsWeb) {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
    );
  } else {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }
  
  runApp(const MyApp());
  
  if (!kIsWeb) {
    Future.delayed(const Duration(seconds: 2), () {
      NotificationService().init();
    });
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => PortfolioProvider()),
        ChangeNotifierProvider(create: (_) => BudgetProvider()),
        ChangeNotifierProvider(create: (_) => GoalProvider()),
        ChangeNotifierProvider(create: (_) => StockProvider()),
      ],
      child: MaterialApp(
        title: 'Financial Advisor',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: '/splash',
        onGenerateRoute: (settings) {
          Widget page;
          switch (settings.name) {
            case '/splash': page = const SplashScreen(); break;
            case '/login': page = const LoginScreen(); break;
            case '/signup': page = const SignupScreen(); break;
            case '/verify-email': page = const VerifyEmailScreen(); break;
            case '/onboarding': page = const OnboardingScreen(); break;
            case '/dashboard': page = const MainWrapper(); break;
            case '/expenses': page = const ExpenseTrackerScreen(); break;
            case '/budget': page = const BudgetPlannerScreen(); break;
            case '/sip': page = const SipCalculatorScreen(); break;
            case '/goals': page = const GoalPlanningScreen(userName: "User", currentNetWorth: 5000000.0, riskLabel: "Moderate", riskScore: 70, isRiskSet: true); break;
            case '/portfolio': page = const PortfolioScreen(); break;
            case '/ai_insights': page = const AiInsightsScreen(); break;
            case '/profile': page = const ProfileScreen(); break;
            case '/loan': page = const LoanScreen(); break;
            case '/feed': page = const FeedScreen(); break;
            case '/premium': page = const PremiumScreen(); break;
            default: page = const SplashScreen();
          }

          return MaterialPageRoute(
            settings: settings,
            builder: (context) => page,
          );
        },
      ),
    );
  }
}
