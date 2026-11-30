import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:financial_advisory_app/widgets/index.dart';
import '../services/api_service.dart';
import '../core/theme/app_theme.dart';

enum ChatRole { user, ai }

class ChatMessage {
  final ChatRole role;
  final String content;
  final DateTime timestamp;

  ChatMessage({
    required this.role,
    required this.content,
    required this.timestamp,
  });
}

class NovaAiScreen extends StatefulWidget {
  final String userName;
  final String riskLabel;
  final int riskScore;
  final bool isRiskSet;

  const NovaAiScreen({
    super.key,
    required this.userName,
    required this.riskLabel,
    required this.riskScore,
    required this.isRiskSet,
  });

  @override
  State<NovaAiScreen> createState() => _NovaAiScreenState();
}

class _NovaAiScreenState extends State<NovaAiScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  
  bool _isTyping = false;
  bool _canSend = false;

  @override
  void initState() {
    super.initState();
    _textController.addListener(() {
      setState(() {
        _canSend = _textController.text.trim().isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      // Insert at 0 because ListView is reverse: true
      _messages.insert(0, ChatMessage(
        role: ChatRole.user,
        content: text.trim(),
        timestamp: DateTime.now(),
      ));
      _isTyping = true;
    });
    
    _textController.clear();
    _focusNode.unfocus();

    ApiService().chatWithAi(text.trim()).then((response) {
      if (!mounted) return;
      
      setState(() {
        _isTyping = false;
        _messages.insert(0, ChatMessage(
          role: ChatRole.ai,
          content: response,
          timestamp: DateTime.now(),
        ));
      });
    });
  }

  Widget _buildWelcomeState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFC9A84C), shape: BoxShape.circle)),
              const SizedBox(width: 4),
              Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFFC9A84C), shape: BoxShape.circle)),
              const SizedBox(width: 4),
              Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFC9A84C), shape: BoxShape.circle)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "Ask anything about your finances",
            style: AppTheme.bodySmall.copyWith(color: const Color(0xFFBBBBBB)),
          ),
        ],
      ),
    );
  }

  Widget _buildUserBubble(ThemeData theme, String text) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16, left: 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: Color(0xFF1A3C34),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
            bottomLeft: Radius.circular(12),
            bottomRight: Radius.circular(2),
          ),
        ),
        child: Text(text, style: AppTheme.bodyLarge.copyWith(color: Colors.white, height: 1.4)),
      ),
    );
  }

  Widget _buildAiBubble(ThemeData theme, String? text, {bool isTyping = false}) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16, right: 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE8E5DE), width: 0.5),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
            bottomLeft: Radius.circular(2),
            bottomRight: Radius.circular(12),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("FINBRAIN", style: AppTheme.labelSmall.copyWith(color: const Color(0xFFC9A84C))),
            const SizedBox(height: 4),
            isTyping
                ? const _TypingIndicator()
                : Text(text ?? '', style: AppTheme.bodyLarge.copyWith(color: const Color(0xFF1A1A1A), height: 1.4)),
          ],
        ),
      ),
    );
  }

  Widget _buildChatArea(ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      reverse: true, // Native auto-scroll to bottom behavior
      itemCount: _messages.length + (_isTyping ? 1 : 0),
      itemBuilder: (context, index) {
        if (_isTyping && index == 0) {
          return _buildAiBubble(theme, null, isTyping: true);
        }
        
        final msg = _messages[_isTyping ? index - 1 : index];
        if (msg.role == ChatRole.user) {
          return _buildUserBubble(theme, msg.content);
        } else {
          return _buildAiBubble(theme, msg.content);
        }
      },
    );
  }

  Widget _buildQuickChatPill(String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: InkWell(
        onTap: () => _sendMessage(text),
        borderRadius: BorderRadius.circular(100),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border.all(color: const Color(0xFFC8C4BC), width: 0.5),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(text, style: AppTheme.labelSmall.copyWith(color: const Color(0xFF555555))),
        ),
      ),
    );
  }

  Widget _buildBottomBar(ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_messages.isEmpty)
          Container(
            height: 32,
            margin: const EdgeInsets.only(bottom: 16, left: 16),
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: [
                _buildQuickChatPill("Analyse my budget"),
                _buildQuickChatPill("Am I saving enough?"),
                _buildQuickChatPill("Recommend a stock"),
              ],
            ),
          ),
        Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF8F7F4),
            border: Border(top: BorderSide(color: Color(0xFFE8E5DE), width: 0.5)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.mic_none, color: Color(0xFFAAAAAA), size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _textController,
                  focusNode: _focusNode,
                  style: AppTheme.bodyLarge.copyWith(color: const Color(0xFF1A1A1A)),
                  textInputAction: TextInputAction.send,
                  onSubmitted: _sendMessage,
                  decoration: InputDecoration(
                    hintText: "Type a message...",
                    hintStyle: AppTheme.bodyLarge.copyWith(color: const Color(0xFFBBBBBB)),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _canSend ? () => _sendMessage(_textController.text) : null,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _canSend ? const Color(0xFF1A3C34) : const Color(0xFFE8E5DE),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_upward, color: Colors.white, size: 16),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7F4),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Column(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome, color: Color(0xFFC9A84C), size: 14),
                const SizedBox(width: 6),
                Text(
                  "FinBrain AI",
                  style: AppTheme.titleLarge.copyWith(color: const Color(0xFF1A1A1A)),
                ),
              ],
            ),
            Text("Financial advisor", style: AppTheme.bodySmall.copyWith(color: const Color(0xFF999999))),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE8E5DE)),
              ),
              child: const Icon(Icons.info_outline, color: Color(0xFF1A1A1A), size: 16),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Expanded(
              child: _messages.isEmpty 
                  ? _buildWelcomeState(theme) 
                  : _buildChatArea(theme),
            ),
            _buildBottomBar(theme),
          ],
        ),
      ),
    );
  }
}

// Internal animated typing dots component
class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            double value = _controller.value * 2 * math.pi;
            double offset = math.sin(value + (index * 1.5)) * 4;
            return Transform.translate(
              offset: Offset(0, offset),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFFC9A84C),
                  shape: BoxShape.circle,
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

/*
EXAMPLE USAGE:

Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const NovaAiScreen(
      userName: "Ramesh",
      riskLabel: "Moderate",
      riskScore: 65,
      isRiskSet: true,
    ),
  ),
);
*/
