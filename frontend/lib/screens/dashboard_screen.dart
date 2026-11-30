import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/budget_provider.dart';
import '../providers/portfolio_provider.dart';
import '../providers/goal_provider.dart';


import '../widgets/dashboard/dashboard_header.dart';
import '../widgets/dashboard/goal_snapshot_section.dart';
import '../widgets/dashboard/portfolio_summary_card.dart';
import '../widgets/news_feed_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  bool _isObscured = false;
  bool _hasShownWarnings = false;
  bool _isLoading = true;
  String? _errorMsg;
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMsg = null;
      });
    }
    try {
      await Provider.of<UserProvider>(context, listen: false).checkCurrentUser();
      Provider.of<ExpenseProvider>(context, listen: false).loadExpenses();
      Provider.of<BudgetProvider>(context, listen: false).loadBudgets();
      Provider.of<PortfolioProvider>(context, listen: false).loadInvestments();
      Provider.of<GoalProvider>(context, listen: false).loadGoals();
      
      _animController.forward(from: 0.0);
      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMsg = "Failed to load dashboard data. Please check your connection.";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _isLoading 
            ? const Center(child: CircularProgressIndicator()) 
            : _errorMsg != null
                ? ListView( 
                    padding: const EdgeInsets.all(32),
                    children: [
                      const SizedBox(height: 100),
                      const Icon(Icons.wifi_off_rounded, size: 64, color: Colors.redAccent),
                      const SizedBox(height: 16),
                      Text(_errorMsg!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 24),
                      Center(
                        child: ElevatedButton(
                          onPressed: _loadData,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E293B)),
                          child: const Text('Retry', style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ],
                  )
                : CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAnimatedItem(const DashboardHeader(), 0),
                  const SizedBox(height: 24),
                  _buildAnimatedItem(const PortfolioSummaryCard(), 1),
                  const SizedBox(height: 32),
                  _buildAnimatedItem(const GoalSnapshotSection(), 2),
                  const SizedBox(height: 32),
                  _buildAnimatedItem(const NewsFeedWidget(), 3),
                  const SizedBox(height: 80), // Bottom padding for FAB/Navbar
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text('Syncing your financial data...', style: TextStyle(color: Color(0xFF757575), fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 64, color: Colors.redAccent),
            const SizedBox(height: 16),
            const Text('Connection Failed', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(_errorMsg ?? 'Unknown error occurred.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF757575))),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry Connection'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedItem(Widget child, int index) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, childWidget) {
        final delay = index * 0.15;
        final progress = (_animController.value - delay) / (1.0 - delay);
        final clampedProgress = progress.clamp(0.0, 1.0);
        
        return Opacity(
          opacity: clampedProgress,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - clampedProgress)),
            child: childWidget,
          ),
        );
      },
      child: child,
    );
  }
}
