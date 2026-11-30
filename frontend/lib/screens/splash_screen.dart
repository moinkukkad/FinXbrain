import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _introController;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _taglineFadeAnimation;
  late Animation<double> _pulseAnimation;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    
    // Intro animation
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _introController, curve: Curves.easeOutBack),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _introController, curve: const Interval(0.0, 0.6, curve: Curves.easeIn)),
    );

    _taglineFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _introController, curve: const Interval(0.6, 1.0, curve: Curves.easeIn)),
    );

    // Pulse animation (breathing effect)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _introController.forward().then((_) {
      _pulseController.repeat(reverse: true);
    });

    _checkAuth();
  }

  void _checkAuth() async {
    if (mounted) setState(() => _hasError = false);
    
    var userProvider = Provider.of<UserProvider>(context, listen: false);
    
    try {
      await userProvider.checkCurrentUser().timeout(const Duration(seconds: 8));
    } catch (e) {
      if (mounted) setState(() => _hasError = true);
      return;
    }
    
    if (!mounted) return;

    if (userProvider.user != null) {
      // Quick jump for logged-in users
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      if (userProvider.user!.monthlyIncome > 0) {
        _navigateTo('/dashboard');
      } else {
        _navigateTo('/onboarding');
      }
    } else {
      // Show full splash for new/logged-out users
      await Future.delayed(const Duration(milliseconds: 2500));
      if (!mounted) return;
      _navigateTo('/login');
    }
  }

  void _navigateTo(String routeName) {
    Navigator.pushNamedAndRemoveUntil(context, routeName, (route) => false);
  }

  @override
  void dispose() {
    _introController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      body: Container(
        width: double.infinity,
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: Listenable.merge([_introController, _pulseController]),
                    builder: (context, child) {
                      return FadeTransition(
                        opacity: _fadeAnimation,
                        child: Transform.scale(
                          scale: _scaleAnimation.value * _pulseAnimation.value,
                          child: Column(
                            children: [
                              // Minimalist logo
                              const Icon(
                                Icons.show_chart_rounded,
                                size: 64,
                                color: Color(0xFF1A3C34),
                              ),
                              const SizedBox(height: 32),
                              const Text(
                                'FinAdvisor',
                                style: TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1A3C34),
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  FadeTransition(
                    opacity: _taglineFadeAnimation,
                    child: Text(
                      'Your Personal AI Wealth Guide',
                      style: TextStyle(
                        fontSize: 16,
                        color: const Color(0xFF1A3C34).withOpacity(0.6),
                        letterSpacing: 2.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (_hasError) ...[
                    const SizedBox(height: 32),
                    const Text(
                      'Network Error',
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _checkAuth,
                      icon: const Icon(Icons.refresh_rounded, color: Color(0xFF1A3C34)),
                      label: const Text('Retry Connection', style: TextStyle(color: Color(0xFF1A3C34))),
                    ),
                  ],
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 32.0),
                child: FadeTransition(
                  opacity: _taglineFadeAnimation,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_outline_rounded, color: Colors.greenAccent.shade400, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Secured by 256-bit Encryption',
                        style: TextStyle(
                          color: Colors.greenAccent.shade400,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
