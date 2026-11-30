import 'package:flutter/material.dart';
import '../widgets/news_feed_widget.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Feed')),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: NewsFeedWidget(),
      ),
    );
  }
}
