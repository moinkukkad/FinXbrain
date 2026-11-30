import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../core/theme/app_theme.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class AiChatWidget extends StatefulWidget {
  const AiChatWidget({super.key});

  @override
  State<AiChatWidget> createState() => _AiChatWidgetState();
}

class _AiChatWidgetState extends State<AiChatWidget> {
  final ApiService _apiService = ApiService();
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  final List<String> _suggestedPrompts = [
    "Am I overspending this month?",
    "How can I optimize my taxes?",
    "Analyze my portfolio risk.",
    "Give me a savings tip.",
  ];

  Future<void> _sendMessage([String? prompt]) async {
    final text = prompt ?? _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isLoading = true;
      _messages.add({'role': 'ai', 'text': '', 'is_typing': 'true'});
    });
    _controller.clear();

    try {
      final stream = _apiService.chatWithAiStream(text);
      await for (var chunk in stream) {
        if (!mounted) break;
        setState(() {
          _isLoading = false; // Hide spinner/status once data flows
          final lastMsgIndex = _messages.length - 1;
          final currentText = _messages[lastMsgIndex]['text'] as String;
          _messages[lastMsgIndex]['text'] = currentText + chunk;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          final lastMsgIndex = _messages.length - 1;
          _messages[lastMsgIndex]['text'] = 'I am currently offline or experiencing issues. Please try again later.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }



  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF8F7F4),
        borderRadius: BorderRadius.zero,
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        children: [
          SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: Color(0xFFC9A84C), size: 14),
                    SizedBox(width: 6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("FinBrain AI", style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w500, color: const Color(0xFF1A1A1A))),
                        Text("Financial advisor", style: AppTheme.bodySmall.copyWith(color: const Color(0xFF999999))),
                      ],
                    ),
                  ],
                ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE8E5DE)),
                  ),
                  child: const Icon(Icons.info_outline, color: Color(0xFF1A1A1A), size: 16),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFC9A84C), shape: BoxShape.circle)),
                            SizedBox(width: 4),
                            Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFFC9A84C), shape: BoxShape.circle)),
                            SizedBox(width: 4),
                            Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFC9A84C), shape: BoxShape.circle)),
                          ],
                        ),
                        SizedBox(height: 12),
                        Text(
                          "Ask anything about your finances",
                          style: AppTheme.bodySmall.copyWith(color: const Color(0xFFBBBBBB)),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      final isUser = msg['role'] == 'user';
                      
                      return Align(
                        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: isUser ? const Color(0xFF1A3C34) : Colors.transparent,
                            border: isUser ? null : Border.all(color: const Color(0xFF1A3C34), width: 0.5),
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(12),
                              topRight: const Radius.circular(12),
                              bottomLeft: Radius.circular(isUser ? 12 : 2),
                              bottomRight: Radius.circular(isUser ? 2 : 12),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              msg['is_typing'] == 'true' 
                                  ? TypewriterMarkdownText(
                                      text: msg['text']!,
                                      isUser: isUser,
                                      onComplete: () {
                                        if (mounted) {
                                          setState(() {
                                            _messages[index]['is_typing'] = 'false';
                                          });
                                        }
                                      },
                                    )
                                  : (isUser ? Text(
                                      msg['text']!,
                                      style: AppTheme.bodyLarge.copyWith(
                                        color: Colors.white,
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                    ) : MarkdownBody(
                                        data: msg['text']!,
                                        styleSheet: MarkdownStyleSheet(
                                          p: AppTheme.bodyLarge.copyWith(color: const Color(0xFF1A1A1A), fontSize: 14, height: 1.4),
                                        ),
                                    )),
                              if (!isUser && msg['is_typing'] != 'true') ...[
                                SizedBox(height: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Response copied!')));
                                      },
                                      child: const Icon(Icons.copy_rounded, size: 14, color: Colors.black54),
                                    ),
                                    SizedBox(width: 16),
                                    InkWell(
                                      onTap: () {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Share menu opened!')));
                                      },
                                      child: const Icon(Icons.share_rounded, size: 14, color: Colors.black54),
                                    ),
                                  ],
                                ),
                              ]
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_isLoading)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: CircularProgressIndicator(color: Color(0xFF0F172A), strokeWidth: 2),
            ),
          
          // Suggested Prompt Chips
          if (!_isLoading && _messages.isEmpty)
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _suggestedPrompts.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: InkWell(
                      onTap: () => _sendMessage(_suggestedPrompts[index]),
                      borderRadius: BorderRadius.circular(100),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          border: Border.all(color: const Color(0xFFC8C4BC), width: 0.5),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        alignment: Alignment.center,
                        child: Text(_suggestedPrompts[index], style: AppTheme.labelSmall.copyWith(color: const Color(0xFF555555))),
                      ),
                    ),
                  );
                },
              ),
            ),
            
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15, offset: const Offset(0, 5)),
                ],
                border: Border.all(color: const Color(0xFFE8E5DE), width: 1),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.mic_none, color: Color(0xFFAAAAAA), size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    style: AppTheme.bodyLarge.copyWith(color: const Color(0xFF1A1A1A)),
                    decoration: InputDecoration(
                      hintText: 'Type your message...',
                      hintStyle: AppTheme.bodyLarge.copyWith(color: const Color(0xFFBBBBBB)),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                InkWell(
                  onTap: _isLoading ? null : () => _sendMessage(),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _isLoading ? const Color(0xFFE8E5DE) : const Color(0xFF1A3C34),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_upward, color: Colors.white, size: 16),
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
}

class TypewriterMarkdownText extends StatefulWidget {
  final String text;
  final bool isUser;
  final VoidCallback onComplete;

  const TypewriterMarkdownText({super.key, required this.text, required this.isUser, required this.onComplete});

  @override
  State<TypewriterMarkdownText> createState() => _TypewriterMarkdownTextState();
}

class _TypewriterMarkdownTextState extends State<TypewriterMarkdownText> {
  String _displayedText = "";
  int _charIndex = 0;

  @override
  void initState() {
    super.initState();
    _typeChars();
  }

  void _typeChars() async {
    while (_charIndex < widget.text.length) {
      if (!mounted) return;
      setState(() {
        _charIndex++;
        _displayedText = widget.text.substring(0, _charIndex);
      });
      await Future.delayed(const Duration(milliseconds: 15));
    }
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isUser) {
      return Text(
        _displayedText,
        style: AppTheme.bodyLarge.copyWith(
          color: Colors.white,
          fontSize: 14,
          height: 1.4,
        ),
      );
    }
    return MarkdownBody(
      data: _displayedText,
      styleSheet: MarkdownStyleSheet(
        p: AppTheme.bodyLarge.copyWith(color: const Color(0xFF1A1A1A), fontSize: 14, height: 1.4),
      ),
    );
  }
}
