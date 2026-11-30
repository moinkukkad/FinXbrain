import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OtpInputBox extends StatefulWidget {
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;
  final bool hasError;

  const OtpInputBox({
    super.key,
    this.onCompleted,
    this.onChanged,
    this.hasError = false,
  });

  @override
  State<OtpInputBox> createState() => _OtpInputBoxState();
}

class _OtpInputBoxState extends State<OtpInputBox> with SingleTickerProviderStateMixin {
  late List<FocusNode> _focusNodes;
  late List<TextEditingController> _controllers;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    
    _controllers = List.generate(6, (index) => TextEditingController());
    _focusNodes = List.generate(6, (index) {
      final node = FocusNode();
      node.addListener(() {
        if (mounted) setState(() {});
      });
      // Handle backspace when empty to auto-focus previous box
      node.onKeyEvent = (node, event) {
        if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.backspace) {
          if (_controllers[index].text.isEmpty && index > 0) {
            _focusNodes[index - 1].requestFocus();
            _controllers[index - 1].clear();
            _triggerCallbacks();
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      };
      return node;
    });
    
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // Sine wave shake
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(_shakeController)
      ..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void didUpdateWidget(covariant OtpInputBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hasError && !oldWidget.hasError) {
      _shakeController.forward(from: 0.0).then((_) => _shakeController.reset());
    }
  }

  @override
  void dispose() {
    for (var node in _focusNodes) {
      node.dispose();
    }
    for (var controller in _controllers) {
      controller.dispose();
    }
    _shakeController.dispose();
    super.dispose();
  }

  void _onChanged(int index, String value) {
    if (value.isEmpty) {
      _triggerCallbacks();
      return;
    }
    
    if (value.length > 1) {
      // Handle paste or multiple digits in one box
      final digits = value.replaceAll(RegExp(r'[^0-9]'), '').split('');
      for (int i = 0; i < digits.length && (index + i) < 6; i++) {
        _controllers[index + i].text = digits[i];
        if (index + i < 5) {
          _focusNodes[index + i + 1].requestFocus();
        } else {
          _focusNodes[5].unfocus();
        }
      }
      _triggerCallbacks();
      return;
    }

    // Normal single digit entry
    if (index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else {
      _focusNodes[index].unfocus();
    }
    _triggerCallbacks();
  }

  void _triggerCallbacks() {
    String currentOtp = _controllers.map((c) => c.text).join();
    if (widget.onChanged != null) {
      widget.onChanged!(currentOtp);
    }
    if (currentOtp.length == 6 && widget.onCompleted != null) {
      widget.onCompleted!(currentOtp);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double offset = math.sin(_shakeAnimation.value * math.pi * 4) * 8;

    return Transform.translate(
      offset: Offset(offset, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(6, (index) {
          return _buildDigitBox(index);
        }),
      ),
    );
  }

  Widget _buildDigitBox(int index) {
    final theme = Theme.of(context);
    final isError = widget.hasError;
    final isFocused = _focusNodes[index].hasFocus;

    Color borderColor = theme.dividerColor;
    if (isError) {
      borderColor = theme.colorScheme.error;
    } else if (isFocused) {
      borderColor = theme.colorScheme.primary;
    }

    return Container(
      width: 48,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: borderColor,
          width: isFocused || isError ? 2 : 1,
        ),
        color: theme.scaffoldBackgroundColor,
      ),
      child: Center(
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            border: InputBorder.none,
            focusedBorder: InputBorder.none,
            enabledBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: (value) => _onChanged(index, value),
          onTap: () {
            if (_controllers[index].text.isNotEmpty) {
              _controllers[index].selection = TextSelection(
                baseOffset: 0,
                extentOffset: _controllers[index].text.length,
              );
            }
          },
        ),
      ),
    );
  }
}

/*
EXAMPLE USAGE:

OtpInputBox(
  hasError: _isOtpInvalid,
  onChanged: (otp) {
    print("Current OTP: $otp");
  },
  onCompleted: (otp) {
    print("OTP Completed: $otp");
    // Trigger verification here
  },
)
*/
