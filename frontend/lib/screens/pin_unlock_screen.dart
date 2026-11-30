import 'dart:math' as math;
import 'package:flutter/material.dart';

class PinUnlockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;
  final VoidCallback onForgotPin;
  final String userName;
  final bool isBiometricsEnabled;

  const PinUnlockScreen({
    super.key,
    required this.onUnlocked,
    required this.onForgotPin,
    required this.userName,
    this.isBiometricsEnabled = false,
  });

  @override
  State<PinUnlockScreen> createState() => _PinUnlockScreenState();
}

class _PinUnlockScreenState extends State<PinUnlockScreen> with SingleTickerProviderStateMixin {
  String _currentEntry = '';
  int _attemptsLeft = 5;
  bool _hasError = false;
  bool _isLockedOut = false;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    // Sine wave for horizontal shaking
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(_shakeController)
      ..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _onKeyPress(String keyText) {
    if (_hasError || _isLockedOut) return;

    if (_currentEntry.length < 4) {
      setState(() {
        _currentEntry += keyText;
      });

      if (_currentEntry.length == 4) {
        // Brief delay to allow the 4th circle to visually fill
        Future.delayed(const Duration(milliseconds: 150), () {
          if (!mounted) return;
          _verifyPin();
        });
      }
    }
  }

  void _onBackspace() {
    if (_hasError || _isLockedOut) return;
    
    if (_currentEntry.isNotEmpty) {
      setState(() {
        _currentEntry = _currentEntry.substring(0, _currentEntry.length - 1);
      });
    }
  }

  void _verifyPin() {
    // TODO: verify PIN via POST /auth/pin/verify API
    if (_currentEntry == "1234") {
      widget.onUnlocked();
    } else {
      _attemptsLeft--;
      if (_attemptsLeft <= 0) {
        // Lockout scenario
        setState(() {
          _isLockedOut = true;
          _hasError = true;
        });
        
        _shakeController.forward(from: 0.0).then((_) {
          // TODO: wire lockout to backend flag
          // Redirect to login after 3 seconds
          Future.delayed(const Duration(seconds: 3), () {
            if (mounted) {
              // Redirecting to forgot pin which normally dumps the session and forces a login
              widget.onForgotPin(); 
            }
          });
        });
      } else {
        // Standard mismatch
        setState(() {
          _hasError = true;
        });
        
        _shakeController.forward(from: 0.0).then((_) {
          Future.delayed(const Duration(milliseconds: 300), () {
            if (!mounted) return;
            setState(() {
              _currentEntry = '';
              _hasError = false;
            });
          });
        });
      }
    }
  }

  Future<void> _triggerBiometrics() async {
    if (_isLockedOut) return;
    
    // TODO: implement local_auth authenticate()
    widget.onUnlocked();
  }

  Widget _buildPinCircles(ThemeData theme) {
    final double offset = math.sin(_shakeAnimation.value * math.pi * 4) * 8;
    return Transform.translate(
      offset: Offset(offset, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(4, (index) {
          bool isFilled = index < _currentEntry.length;
          Color dotColor = Colors.transparent;
          Color borderColor = theme.colorScheme.primary;

          if (_hasError) {
            borderColor = theme.colorScheme.error;
            dotColor = isFilled ? theme.colorScheme.error : Colors.transparent;
          } else if (isFilled) {
            dotColor = theme.colorScheme.primary;
          }

          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
              border: Border.all(
                color: borderColor,
                width: 2,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildKey(ThemeData theme, String keyText) {
    final isBackspace = keyText == 'backspace';

    return Ink(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: isBackspace 
            ? Colors.transparent 
            : theme.colorScheme.onSurface.withValues(alpha: 0.05),
        shape: BoxShape.circle,
      ),
      child: InkWell(
        onTap: () {
          if (isBackspace) {
            _onBackspace();
          } else {
            _onKeyPress(keyText);
          }
        },
        borderRadius: BorderRadius.circular(36),
        child: Center(
          child: isBackspace
              ? Icon(Icons.backspace_outlined, color: theme.colorScheme.onSurface, size: 28)
              : Text(
                  keyText,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildKeypadRow(ThemeData theme, List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((k) => _buildKey(theme, k)).toList(),
    );
  }

  Widget _buildKeypad(ThemeData theme) {
    return Column(
      children: [
        _buildKeypadRow(theme, ['1', '2', '3']),
        const SizedBox(height: 16),
        _buildKeypadRow(theme, ['4', '5', '6']),
        const SizedBox(height: 16),
        _buildKeypadRow(theme, ['7', '8', '9']),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildKey(theme, 'backspace'),
            _buildKey(theme, '0'),
            const SizedBox(width: 72), // Empty right space to maintain alignment
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center( // Full screen centered layout
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Top Section Logo
                const FlutterLogo(size: 64),
                const SizedBox(height: 32),

                // Headline
                Text(
                  "Welcome back, ${widget.userName}",
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                    letterSpacing: -0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // Subtext
                Text(
                  "Enter your PIN to continue",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 48),

                // PIN Interactive Display
                _buildPinCircles(theme),
                const SizedBox(height: 24),

                // Dynamic Error / Attempts Label
                SizedBox(
                  height: 48, // Fixed height to handle 2-line wraps without UI jumping
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _isLockedOut
                        ? Text(
                            "Too many attempts. Please login with password.",
                            key: const ValueKey("locked"),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : _hasError
                            ? Text(
                                "Incorrect PIN. $_attemptsLeft attempts remaining.",
                                key: ValueKey("error_$_attemptsLeft"),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              )
                            : const SizedBox.shrink(key: ValueKey("none")),
                  ),
                ),

                const SizedBox(height: 24),

                // Interactive Keypad (Fades & locks when user hits 0 attempts)
                AbsorbPointer(
                  absorbing: _isLockedOut,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: _isLockedOut ? 0.4 : 1.0,
                    child: _buildKeypad(theme),
                  ),
                ),

                const SizedBox(height: 40),

                // Biometrics Authentication
                if (widget.isBiometricsEnabled && !_isLockedOut)
                  Column(
                    children: [
                      InkWell(
                        onTap: _triggerBiometrics,
                        borderRadius: BorderRadius.circular(28),
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.dividerColor,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            Icons.fingerprint, 
                            size: 28,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Use Biometrics",
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 48),

                // Escape Hatch: Forgot PIN
                TextButton(
                  onPressed: widget.onForgotPin,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 44),
                  ),
                  child: Text(
                    "Forgot PIN?",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      decoration: TextDecoration.underline,
                      decorationColor: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/*
EXAMPLE USAGE:

Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (context) => PinUnlockScreen(
      userName: "Ramesh",
      isBiometricsEnabled: true,
      onUnlocked: () {
        print("App Unlocked!");
        // Navigate to Dashboard
      },
      onForgotPin: () {
        print("Navigating to re-authentication/login flow...");
      },
    ),
  ),
);
*/
