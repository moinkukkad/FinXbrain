import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/theme/app_theme.dart';
import 'package:intl/intl.dart';

class DailyReminderBanner extends StatefulWidget {
  const DailyReminderBanner({super.key});

  @override
  State<DailyReminderBanner> createState() => _DailyReminderBannerState();
}

class _DailyReminderBannerState extends State<DailyReminderBanner> {
  final _storage = const FlutterSecureStorage();
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    _checkReminderStatus();
  }

  Future<void> _checkReminderStatus() async {
    final lastLoggedDate = await _storage.read(key: 'last_expense_date');
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    if (lastLoggedDate != today) {
      if (mounted) setState(() => _isVisible = true);
    }
  }

  Future<void> _dismissReminder() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    await _storage.write(key: 'last_expense_date', value: today);
    if (mounted) setState(() => _isVisible = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: const Border(
            left: BorderSide(color: Color(0xFF1A3C34), width: 4),
            top: BorderSide(color: Color(0xFFE8E5DE)),
            right: BorderSide(color: Color(0xFFE8E5DE)),
            bottom: BorderSide(color: Color(0xFFE8E5DE)),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('📝 Log today\'s expenses', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const Spacer(),
                        InkWell(
                          onTap: _dismissReminder,
                          child: const Icon(Icons.close_rounded, size: 16, color: Color(0xFF757575)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'You haven\'t recorded anything today',
                      style: TextStyle(fontSize: 12, color: Color(0xFF757575)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () {
                  _dismissReminder();
                  // TODO: trigger POST /expenses via ExpenseScreen or bottom sheet
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A3C34),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Add', style: TextStyle(fontWeight: FontWeight.bold)),
              )
            ],
          ),
        ),
      ),
    );
  }
}
