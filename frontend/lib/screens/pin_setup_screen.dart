import 'package:flutter/material.dart';
import 'dart:math' as math;

class PinSetupScreen extends StatefulWidget {
  final VoidCallback onPinSet;

  const PinSetupScreen({
    super.key,
    required this.onPinSet,
  });

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> with SingleTickerProviderStateMixin {
  String _firstPin = '';
  String _currentEntry = '';
  bool _isConfirming = false;
  bool _hasError = false;
  
  bool _enableBiometrics = true;
  // TODO: check biometric availability via local_auth
  final bool _biometricsAvailable = true; 

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    // Sine wave for left/right shaking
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
    if (_hasError) return; // Prevent typing while showing error animation

    if (_currentEntry.length < 4) {
      setState(() {
        _currentEntry += keyText;
      });

      if (_currentEntry.length == 4) {
        // Brief delay so user can visually see the 4th dot fill before moving on
        Future.delayed(const Duration(milliseconds: 150), () {
          if (!mounted) return;
          _handleCompleteEntry();
        });
      }
    }
  }

  void _onBackspace() {
    if (_hasError) return;
    
    if (_currentEntry.isNotEmpty) {
      setState(() {
        _currentEntry = _currentEntry.substring(0, _currentEntry.length - 1);
      });
    }
  }

  void _handleCompleteEntry() {
    if (!_isConfirming) {
      // Finished phase 1
      setState(() {
        _firstPin = _currentEntry;
        _currentEntry = '';
        _isConfirming = true;
      });
    } else {
      // Finished phase 2 - check match
      if (_currentEntry == _firstPin) {
        // TODO: POST to /auth/pin/set API
        // TODO: Save biometrics preference to flutter_secure_storage
        widget.onPinSet();
      } else {
        // Mismatch
        setState(() {
          _hasError = true;
        });
        
        _shakeController.forward(from: 0.0).then((_) {
          // Keep the error visible briefly after shaking, then reset everything
          Future.delayed(const Duration(milliseconds: 400), () {
            if (!mounted) return;
            setState(() {
              _firstPin = '';
              _currentEntry = '';
              _isConfirming = false;
              _hasError = false;
            });
          });
        });
      }
    }
  }

  Widget _buildPinCircles(ThemeData theme) {
    // 4 sine cycles across the 400ms duration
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
            const SizedBox(width: 72), // Empty right space to balance
          ],
        ),
      ],
    );
  }

  Widget _buildBiometricsToggle(ThemeData theme) {
    if (!_biometricsAvailable) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Switch(
          value: _enableBiometrics,
          onChanged: (val) {
            setState(() {
              _enableBiometrics = val;
            });
          },
          activeThumbColor: theme.colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Text(
          "Enable Face ID / Fingerprint",
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Set your PIN", style: TextStyle(fontSize: 18)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
          tooltip: "Back",
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Indicator Strip
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              alignment: Alignment.center,
              child: Text(
                "SECURITY SETUP",
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                child: Column(
                  children: [
                    // Icon
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.lock_outline,
                        size: 32,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Headline & Subtext
                    Text(
                      "Create a secure PIN",
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "You will use this to unlock the app every time",
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    
                    const SizedBox(height: 48),

                    // PIN Dots Display
                    _buildPinCircles(theme),
                    const SizedBox(height: 16),

                    // State / Error Label
                    SizedBox(
                      height: 24, // Keeps layout rigid so keypad doesn't jump
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          _hasError 
                              ? "PINs do not match. Try again." 
                              : (_isConfirming ? "Confirm PIN" : "Enter PIN"),
                          key: ValueKey<bool>(_hasError || _isConfirming),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: _hasError ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 48),

                    // Custom Keypad
                    _buildKeypad(theme),

                    const SizedBox(height: 40),

                    // Biometrics Toggle
                    _buildBiometricsToggle(theme),
                  ],
                ),
              ),
            ),
          ],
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
    builder: (context) => PinSetupScreen(
      onPinSet: () {
        print("PIN successfully captured & stored!");
        // Proceed to next onboarding screen (e.g. Risk Assessment)
      },
    ),
  ),
);
*/
