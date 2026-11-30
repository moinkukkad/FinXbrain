import 'package:flutter/material.dart';
import '../widgets/ai_chat_widget.dart';
import '../core/theme/app_theme.dart';

class AiInsightsScreen extends StatelessWidget {
  const AiInsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, color: Color(0xFF1A3C34), size: 24),
            SizedBox(width: 8),
            Text(
              'FinBrain AI', 
              style: AppTheme.titleLarge.copyWith(color: const Color(0xFF1A3C34))
            ),
          ],
        ),
        backgroundColor: const Color(0xFFF8F7F4),
        elevation: 0,
        centerTitle: false,
      ),
      body: const SafeArea(
        child: AiChatWidget(),
      ),
    );
  }
}
