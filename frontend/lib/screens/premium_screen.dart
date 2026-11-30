import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  late Timer _timer;
  Duration _timeLeft = const Duration(hours: 23, minutes: 59, seconds: 59);

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft.inSeconds > 0) {
        setState(() => _timeLeft -= const Duration(seconds: 1));
      } else {
        _timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(duration.inHours)}:${twoDigits(duration.inMinutes.remainder(60))}:${twoDigits(duration.inSeconds.remainder(60))}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      appBar: AppBar(
        title: const Text('FinAdvisor Premium', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF1A3C34), letterSpacing: -0.5)),
        backgroundColor: const Color(0xFFF8F7F4),
        iconTheme: const IconThemeData(color: Color(0xFF1A3C34)),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              decoration: const BoxDecoration(
                color: Color(0xFF1A3C34),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppTheme.warning.withValues(alpha: 0.2), shape: BoxShape.circle),
                    child: const Icon(Icons.workspace_premium_rounded, size: 64, color: AppTheme.warning),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Unlock True Wealth',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Join 5,000+ Pro users who reach their goals 3x faster.',
                    style: TextStyle(fontSize: 16, color: Colors.blueGrey.shade300, height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // Social Proof Badges
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildAvatar('assets/avatar1.png'),
                      _buildAvatar('assets/avatar2.png', offset: -10),
                      _buildAvatar('assets/avatar3.png', offset: -20),
                      Transform.translate(
                        offset: const Offset(-30, 0),
                        child: Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(color: AppTheme.warning, shape: BoxShape.circle, border: Border.all(color: const Color(0xFF0F172A), width: 2)),
                          child: const Center(child: Text('+5k', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // FOMO Timer
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              decoration: BoxDecoration(
                color: AppTheme.danger.withValues(alpha: 0.1),
                borderRadius: AppTheme.radiusMedium,
                border: Border.all(color: AppTheme.danger.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.timer_outlined, color: AppTheme.danger),
                  const SizedBox(width: 8),
                  const Text(
                    'Introductory Offer Ends In: ',
                    style: TextStyle(color: AppTheme.danger, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    _formatDuration(_timeLeft),
                    style: const TextStyle(color: AppTheme.danger, fontWeight: FontWeight.w900, fontSize: 16),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Comparison Table
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.zero,
                  border: Border.all(color: const Color(0xFFE8E5DE)),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          const Expanded(flex: 2, child: Text('Features', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF757575)))),
                          Expanded(child: Center(child: Text('Free', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF757575))))),
                          const Expanded(child: Center(child: Text('PRO', style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.warning)))),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    _buildFeatureRow('Basic Expense Tracking', true, true),
                    const Divider(height: 1),
                    _buildFeatureRow('AI Actionable Insights', false, true),
                    const Divider(height: 1),
                    _buildFeatureRow('Unlimited Budgets', false, true),
                    const Divider(height: 1),
                    _buildFeatureRow('Real-time Market Sync', false, true),
                    const Divider(height: 1),
                    _buildFeatureRow('Export to CSV / PDF', false, true),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Subscription Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment gateway integration pending.')));
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 60),
                  backgroundColor: const Color(0xFF1A3C34),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('START 7-DAY FREE TRIAL', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1)),
              ),
            ),
            const SizedBox(height: 16),
            const Text('₹999/year after trial. Cancel anytime.', style: TextStyle(color: Color(0xFF757575), fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureRow(String feature, bool free, bool pro) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(feature, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          Expanded(child: Center(child: Icon(free ? Icons.check_circle_rounded : Icons.remove, color: free ? AppTheme.success : Colors.grey.shade300, size: 20))),
          Expanded(child: Center(child: Icon(pro ? Icons.check_circle_rounded : Icons.remove, color: pro ? AppTheme.warning : Colors.grey.shade300, size: 20))),
        ],
      ),
    );
  }

  Widget _buildAvatar(String asset, {double offset = 0}) {
    return Transform.translate(
      offset: Offset(offset, 0),
      child: Container(
        width: 32, height: 32,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF0F172A), width: 2),
        ),
        child: const Icon(Icons.person, size: 16, color: Colors.white),
      ),
    );
  }
}
