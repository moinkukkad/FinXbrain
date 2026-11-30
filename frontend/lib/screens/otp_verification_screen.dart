import 'dart:async';
import 'package:flutter/material.dart';
import 'package:financial_advisory_app/widgets/index.dart';

enum OtpChannel { mobile, email }

class OtpVerificationScreen extends StatefulWidget {
  final OtpChannel channel;
  final String phoneOrEmail;
  final VoidCallback onVerified;

  const OtpVerificationScreen({
    super.key,
    required this.channel,
    required this.phoneOrEmail,
    required this.onVerified,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  Timer? _timer;
  int _secondsLeft = 30;
  bool _isVerifying = false;
  bool _hasError = false;
  String _currentOtp = '';
  
  // Used to force OtpInputBox to rebuild and clear inputs on "Resend"
  Key _otpKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _secondsLeft = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_secondsLeft > 0) {
            _secondsLeft--;
          } else {
            _timer?.cancel();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    if (_currentOtp.length != 6) return;
    
    // Hide keyboard
    FocusScope.of(context).unfocus();

    setState(() {
      _isVerifying = true;
      _hasError = false;
    });

    // TODO: wire to backend OTP verify API
    await Future.delayed(const Duration(seconds: 1)); // Mock network delay

    if (!mounted) return;

    if (_currentOtp == "123456") {
      setState(() {
        _isVerifying = false;
      });
      widget.onVerified();
    } else {
      setState(() {
        _isVerifying = false;
        _hasError = true;
      });
    }
  }

  void _resendOtp() {
    setState(() {
      _otpKey = UniqueKey();
      _currentOtp = '';
      _hasError = false;
      _startTimer();
    });
    // TODO: wire to backend OTP resend API
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = widget.channel == OtpChannel.mobile;
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
          tooltip: "Back",
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 24),
                      
                      // Icon Header
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isMobile ? Icons.lock_outline : Icons.mark_email_read_outlined,
                          size: 40,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Headline
                      Text(
                        "Verify your ${isMobile ? 'Mobile' : 'Email'}",
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      // Subtext
                      Text(
                        "We sent a 6-digit code to\n${widget.phoneOrEmail}",
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 40),
                      
                      // OTP Input Component
                      OtpInputBox(
                        key: _otpKey,
                        hasError: _hasError,
                        onChanged: (val) {
                          setState(() {
                            _currentOtp = val;
                            if (_hasError) _hasError = false;
                          });
                        },
                        onCompleted: (val) {
                          setState(() => _currentOtp = val);
                          _verifyOtp();
                        },
                      ),
                      
                      // Dynamic Error Text Container
                      Container(
                        height: 32, // Reserved space to prevent UI jumping when error appears
                        alignment: Alignment.center,
                        child: _hasError 
                            ? Text(
                                "Invalid OTP. Please try again.",
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ) 
                            : null,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Resend Logic
                      if (_secondsLeft > 0)
                        Text(
                          "Resend OTP in 0:${_secondsLeft.toString().padLeft(2, '0')}",
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      else
                        TextButton(
                          onPressed: _resendOtp,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(44, 44),
                          ),
                          child: Text(
                            "Resend OTP",
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      
                      const SizedBox(height: 8),
                      
                      // Change Contact Info Link
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 44),
                        ),
                        child: Text(
                          "Change ${isMobile ? 'number' : 'email'}",
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            decoration: TextDecoration.underline,
                            decorationColor: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      
                      const Spacer(),
                      
                      // Primary Action Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 56), // Enforces > 44px touch target
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          onPressed: (_currentOtp.length == 6 && !_isVerifying) ? _verifyOtp : null,
                          child: _isVerifying
                              ? SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: theme.colorScheme.onPrimary,
                                  ),
                                )
                              : const Text(
                                  "Verify",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold, 
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ),
                      
                      // Safe area bottom padding + extra margin
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/*
EXAMPLE USAGE:

Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => OtpVerificationScreen(
      channel: OtpChannel.mobile,
      phoneOrEmail: "+91 98***1234",
      onVerified: () {
        print("Mobile verified!");
        // Navigate to the dashboard or next onboarding step
      },
    ),
  ),
);
*/
