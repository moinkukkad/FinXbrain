import 'package:flutter/material.dart';

class ProfileQuestionOption {
  final String label;
  final IconData? icon;
  final dynamic value;

  const ProfileQuestionOption({
    required this.label,
    required this.value,
    this.icon,
  });
}

class ProfileQuestion {
  final String field;
  final String title;
  final String subtitle;
  final String type; // 'multiple_choice', 'slider', 'text_input', 'number_input'
  final List<ProfileQuestionOption>? options;
  final double? minValue;
  final double? maxValue;

  const ProfileQuestion({
    required this.field,
    required this.title,
    required this.subtitle,
    required this.type,
    this.options,
    this.minValue,
    this.maxValue,
  });
}

class ProfileQuestionSheet extends StatefulWidget {
  final ProfileQuestion question;
  final void Function(String field, dynamic value) onAnswered;
  final VoidCallback onSkipped;
  final int currentIndex;
  final int totalQuestions;

  const ProfileQuestionSheet({
    super.key,
    required this.question,
    required this.onAnswered,
    required this.onSkipped,
    required this.currentIndex,
    required this.totalQuestions,
  });

  @override
  State<ProfileQuestionSheet> createState() => _ProfileQuestionSheetState();
}

class _ProfileQuestionSheetState extends State<ProfileQuestionSheet> {
  dynamic _currentValue;
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _textController.addListener(() {
      if (mounted) setState(() {});
    });
    _initValue();
  }

  @override
  void didUpdateWidget(covariant ProfileQuestionSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.question.field != widget.question.field) {
      _textController.clear();
      _initValue();
    }
  }

  void _initValue() {
    if (widget.question.type == 'slider') {
      _currentValue = widget.question.minValue ?? 0.0;
    } else {
      _currentValue = null;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _handleContinue() {
    if (widget.question.type == 'text_input' || widget.question.type == 'number_input') {
      widget.onAnswered(widget.question.field, _textController.text.trim());
    } else {
      if (_currentValue != null) {
        widget.onAnswered(widget.question.field, _currentValue);
      }
    }
  }

  bool get _canContinue {
    if (widget.question.type == 'text_input' || widget.question.type == 'number_input') {
      return _textController.text.trim().isNotEmpty;
    }
    return _currentValue != null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      // Smoothly animate padding when keyboard appears
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: bottomInset > 0 ? bottomInset + 16 : 24,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle & Progress Pill
          Stack(
            alignment: Alignment.center,
            children: [
              const SizedBox(width: double.infinity, height: 40),
              Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.dividerColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Positioned(
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    "Question ${widget.currentIndex} of ${widget.totalQuestions}",
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Question Text
          Text(
            widget.question.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.question.subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          
          // Dynamic Input Area
          Flexible(
            child: SingleChildScrollView(
              child: _buildInputArea(theme),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Actions
          Row(
            children: [
              Expanded(
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    foregroundColor: theme.colorScheme.onSurfaceVariant,
                  ),
                  onPressed: widget.onSkipped,
                  child: const Text(
                    "Skip for now",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _canContinue ? _handleContinue : null,
                  child: const Text(
                    "Continue",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(ThemeData theme) {
    switch (widget.question.type) {
      case 'multiple_choice':
        return Column(
          children: widget.question.options!.map((opt) {
            bool isSelected = _currentValue == opt.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _currentValue = opt.value;
                  });
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color ?? theme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? theme.colorScheme.primary : theme.dividerColor,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      if (opt.icon != null) ...[
                        Icon(
                          opt.icon,
                          color: isSelected ? theme.colorScheme.primary : theme.iconTheme.color,
                        ),
                        const SizedBox(width: 16),
                      ],
                      Expanded(
                        child: Text(
                          opt.label,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Icon(Icons.check_circle, color: theme.colorScheme.primary),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );

      case 'slider':
        double min = widget.question.minValue ?? 0.0;
        double max = widget.question.maxValue ?? 100.0;
        double val = _currentValue is double ? _currentValue : min;
        return Column(
          children: [
            const SizedBox(height: 16),
            Text(
              val.toStringAsFixed(0),
              style: theme.textTheme.displayMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: theme.colorScheme.primary,
                inactiveTrackColor: theme.colorScheme.primary.withValues(alpha: 0.2),
                thumbColor: theme.colorScheme.primary,
                overlayColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                trackHeight: 8,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
              ),
              child: Slider(
                value: val,
                min: min,
                max: max,
                onChanged: (newVal) {
                  setState(() {
                    _currentValue = newVal;
                  });
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(min.toStringAsFixed(0), style: theme.textTheme.bodySmall),
                  Text(max.toStringAsFixed(0), style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        );

      case 'number_input':
        return TextField(
          controller: _textController,
          keyboardType: TextInputType.number,
          style: theme.textTheme.titleLarge,
          decoration: InputDecoration(
            prefixText: '₹ ',
            prefixStyle: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
            hintText: 'e.g. 50000',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: theme.dividerColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: theme.dividerColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          ),
        );

      case 'text_input':
      default:
        return TextField(
          controller: _textController,
          keyboardType: TextInputType.text,
          style: theme.textTheme.titleMedium,
          decoration: InputDecoration(
            hintText: 'Your answer...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: theme.dividerColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: theme.dividerColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          ),
        );
    }
  }
}

/*
EXAMPLE USAGE:

showModalBottomSheet(
  context: context,
  isScrollControlled: true, // IMPORTANT: Allows the sheet to adjust for keyboard
  backgroundColor: Colors.transparent, // Background handled by the widget
  builder: (context) {
    return ProfileQuestionSheet(
      currentIndex: 2,
      totalQuestions: 7,
      question: const ProfileQuestion(
        field: 'risk_tolerance',
        title: 'What is your risk tolerance?',
        subtitle: 'This helps us suggest the right investments.',
        type: 'multiple_choice',
        options: [
          ProfileQuestionOption(label: 'Low', value: 'low', icon: Icons.shield),
          ProfileQuestionOption(label: 'Medium', value: 'medium', icon: Icons.balance),
          ProfileQuestionOption(label: 'High', value: 'high', icon: Icons.rocket_launch),
        ],
      ),
      onAnswered: (field, value) {
        print("Answered $field: $value");
        Navigator.pop(context);
      },
      onSkipped: () {
        print("Skipped");
        Navigator.pop(context);
      },
    );
  },
);
*/
