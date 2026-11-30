import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../services/api_service.dart';

class NewsFeedWidget extends StatefulWidget {
  const NewsFeedWidget({super.key});

  @override
  State<NewsFeedWidget> createState() => _NewsFeedWidgetState();
}

class _NewsFeedWidgetState extends State<NewsFeedWidget> {
  static const String _apiKey = String.fromEnvironment('NEWS_API_KEY', defaultValue: '');
  List<dynamic> _articles = [];
  bool _isLoading = true;
  String _errorMessage = "";
  
  final List<Map<String, dynamic>> _categories = [
    {'name': 'Nation', 'query': 'India'},
    {'name': 'World', 'query': 'World'},
    {'name': 'Business', 'query': 'Business'},
    {'name': 'Sports', 'query': 'Sports'},
    {'name': 'Technology', 'query': 'Technology'},
    {'name': 'Entertainment', 'query': 'Entertainment'},
    {'name': 'Science', 'query': 'Science'},
    {'name': 'Automobile', 'query': 'Automobile'},
    {'name': 'Politics', 'query': 'Politics'},
  ];

  int _selectedCategoryIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchNews();
  }

  Future<void> _fetchNews() async {
    setState(() {
      _isLoading = true;
      _errorMessage = "";
    });

    final result = await ApiService().getNews();
    if (!mounted) return;
    
    if (result['success'] == true) {
      setState(() {
        _articles = result['news'];
        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = result['error'] ?? "Failed to load news";
        _isLoading = false;
      });
    }
  }



  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        const SizedBox(height: 24),
        
        const SizedBox(height: 16),
        // Live News Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Container(
                width: 8, height: 8,
                decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              const Text(
                'Live Financial News',
                style: TextStyle(color: Color(0xFF1A3C34), fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        
        // News Feed
        if (_isLoading)
          const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()))
        else if (_errorMessage.isNotEmpty)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)),
            child: Text(_errorMessage, style: TextStyle(color: Colors.red.shade800)),
          )
        else if (_articles.isEmpty)
           const SizedBox(height: 100, child: Center(child: Text("No news found.")))
        else
          SizedBox(
            height: 140,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _articles.length > 15 ? 15 : _articles.length,
              itemBuilder: (context, index) {
                final article = _articles[index];
                final title = article['title'] ?? 'No Title';
                
                return TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: Duration(milliseconds: 600 + (index * 100)),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Transform.translate(
                      offset: Offset(50 * (1 - value), 0),
                      child: Opacity(
                        opacity: value,
                        child: child,
                      ),
                    );
                  },
                  child: InkWell(
                    onTap: () => _launchUrl(article['link'] ?? ''),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 260,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE8E5DE), width: 0.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ]
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Reported by ${article['source'] ?? 'News'}',
                                  style: const TextStyle(color: Color(0xFF757575), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          if (article['corroborated_by'] != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.check_circle_outline, size: 12, color: Color(0xFF4CAF50)),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Also covered by ${article['corroborated_by']}',
                                    style: const TextStyle(color: Color(0xFF4CAF50), fontSize: 10, fontWeight: FontWeight.w600),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 8),
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.textPrimary, height: 1.3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
