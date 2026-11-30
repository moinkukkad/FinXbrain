import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import '../core/theme/app_theme.dart';

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue.copyWith(text: '');
    final int value = int.parse(newValue.text.replaceAll(RegExp(r'\D'), ''));
    final String newText = NumberFormat.decimalPattern('en_IN').format(value);
    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isLoading = false;

  // Step 1
  DateTime? _dob;

  // Step 2
  String? _selectedIncomeRange;
  final Map<String, double> _incomeMap = {
    'Under ₹50k': 40000,
    '₹50k - ₹2L': 120000,
    '₹2L - ₹5L': 300000,
    'Above ₹5L': 600000,
  };

  // Step 3 (Phone Verification)
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _pageController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _nextPage() {
    // Validation
    if (_currentPage == 0) {
      if (_dob == null) {
        _showError('Please select your Date of Birth');
        return;
      }
    } else if (_currentPage == 1) {
      if (_selectedIncomeRange == null) {
        _showError('Please select a monthly income range');
        return;
      }
    } else if (_currentPage == 2) {
      if (_phoneController.text.trim().isEmpty) {
        _showError('Please enter your phone number');
        return;
      }
    }

    if (_currentPage < 2) {
      _pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
    } else {
      _finishOnboarding();
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusSmall),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _finishOnboarding() async {
    setState(() => _isLoading = true);

    int age = _dob != null ? DateTime.now().year - _dob!.year : 30;
    double income = _selectedIncomeRange != null ? _incomeMap[_selectedIncomeRange!] ?? 0 : 0;

    try {
      // Send defaults (0) for skipped fields to get an initial risk profile
      String predictedRisk = await ApiService().predictRiskProfile({
        'age': age,
        'income': income,
        'fixed_expenses': 0,
        'dependents': 0,
        'existing_emi': 0,
      });

      if (!mounted) return;

      await Provider.of<UserProvider>(context, listen: false).updateProfile(
        dob: _dob != null ? "${_dob!.toLocal()}".split(' ')[0] : '',
        income: income,
        dependents: 0,
        riskTolerance: predictedRisk, 
      );
      
      if (mounted) {
        await NotificationService().requestPermissions(context);
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
        }
      }
    } catch (e) {
      _showError("Something went wrong. Please try again.");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      body: SafeArea(
        child: Column(
          children: [
            // Minimalist Header with Progress Line
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (_currentPage + 1) / 3,
                        backgroundColor: const Color(0xFFF8F7F4),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1A3C34)),
                        minHeight: 2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${_currentPage + 1} of 3',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF718096)),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(), // Prevent manual swipe
                onPageChanged: (index) => setState(() => _currentPage = index),
                children: [
                  _buildStep1(),
                  _buildStep2(),
                  _buildStep3(),
                ],
              ),
            ),

            // Bottom Navigation
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    InkWell(
                      onTap: () => _pageController.previousPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic),
                      borderRadius: BorderRadius.zero,
                      child: Container(
                        height: 56,
                        width: 56,
                        alignment: Alignment.center,
                        child: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1A3C34), size: 20),
                      ),
                    ),
                  if (_currentPage > 0) const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _nextPage,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 56),
                        backgroundColor: const Color(0xFF1A3C34),
                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                          : Text(
                              _currentPage == 2 ? 'Complete Setup' : 'Continue',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Color(0xFF1A3C34), height: 1.2),
        ),
        const SizedBox(height: 12),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 16, color: Color(0xFF718096), height: 1.5),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader('When were you born?', 'We use your age to calculate your investment horizon and tailor your wealth plan.'),
          GestureDetector(
            onTap: () async {
              DateTime? picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: AppTheme.primary,
                        onPrimary: Colors.white,
                        onSurface: AppTheme.primaryDark,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null) setState(() => _dob = picked);
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Icon(Icons.cake_rounded, size: 48, color: _dob == null ? const Color(0xFFA0AEC0) : const Color(0xFF1A3C34)),
                  const SizedBox(height: 16),
                  Text(
                    _dob == null ? 'Tap to select date' : "${_dob!.day} / ${_dob!.month} / ${_dob!.year}",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _dob == null ? const Color(0xFFA0AEC0) : const Color(0xFF1A3C34),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader('What is your monthly income?', 'This helps us structure your budget and project your future net worth.'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _incomeMap.keys.map((range) {
              final isSelected = _selectedIncomeRange == range;
              return GestureDetector(
                onTap: () => setState(() => _selectedIncomeRange = range),
                child: Container(
                  width: (MediaQuery.of(context).size.width - 48 - 12) / 2, // 2 columns
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF1A3C34) : Colors.transparent,
                    border: Border(bottom: BorderSide(color: isSelected ? Colors.transparent : const Color(0xFFE2E8F0), width: 1)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    range,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : const Color(0xFF1A3C34).withOpacity(0.6),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.shield_rounded, size: 20, color: Color(0xFF1A3C34)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Your data is securely encrypted and never shared. We only use this to personalize your budget.',
                  style: TextStyle(color: Color(0xFF757575), fontSize: 13, height: 1.4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader('Secure your account', 'Please verify your mobile number to keep your financial data safe.'),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Mobile Number',
                labelStyle: TextStyle(color: Color(0xFF1A3C34)),
                hintText: '+91 9999999999',
                prefixIcon: Icon(Icons.phone_android_rounded, color: Color(0xFF1A3C34)),
                border: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFE2E8F0))),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF1A3C34), width: 2)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
