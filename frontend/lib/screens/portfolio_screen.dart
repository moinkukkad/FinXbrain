import '../utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/portfolio_provider.dart';
import '../models/portfolio_model.dart';
import '../widgets/chart_widget.dart';
import '../utils/warning_manager.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  String _selectedFilter = 'All';
  final List<String> _types = ['All', 'Stocks', 'MF', 'FD', 'Gold', 'Other'];
  final List<String> _addTypes = ['Stocks', 'MF', 'FD', 'Gold', 'Other'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PortfolioProvider>(context, listen: false).loadInvestments();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _refresh() async {
    Provider.of<PortfolioProvider>(context, listen: false).loadInvestments();
    await Future.delayed(const Duration(milliseconds: 500));
  }

  void _showAddInvestmentSheet() {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final returnController = TextEditingController();
    String selectedType = 'Stocks';
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          builder: (_, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 8, left: 16, right: 16),
              child: StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return ListView(
                    controller: scrollController,
                    children: [
                      Center(
                        child: Container(
                          width: 48, height: 6,
                          decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(3)),
                        )
                      ),
                      const SizedBox(height: 24),
                      const Text('Add Investment', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 24),
                      TextField(
                        controller: nameController,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          labelText: 'Investment Name',
                          hintText: 'e.g., Apple Stock',
                          border: const UnderlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: selectedType,
                        items: _addTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                        onChanged: (val) => setState(() => selectedType = val!),
                        decoration: InputDecoration(
                          labelText: 'Asset Class',
                          border: const UnderlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)
                        ),
                        icon: Icon(Icons.keyboard_arrow_down, color: Theme.of(context).primaryColor),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        decoration: InputDecoration(
                          labelText: 'Invested Amount',
                          prefixText: '₹ ',
                          border: const UnderlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)
                        ),
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: () async {
                          var date = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(1980),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) setState(() => selectedDate = date);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Color(0xFF757575)),
                            borderRadius: BorderRadius.circular(12)
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today, color: Theme.of(context).primaryColor),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Purchase Date', style: TextStyle(color: Color(0xFF757575), fontSize: 12, fontWeight: FontWeight.bold)),
                                  Text(DateFormat.yMMMd().format(selectedDate), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: returnController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          labelText: 'Expected Return % (Optional)',
                          suffixText: '%',
                          border: const UnderlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)
                        ),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: () async {
                          if (nameController.text.isNotEmpty && amountController.text.isNotEmpty) {
                            double amt = double.tryParse(amountController.text) ?? 0;
                            double ret = double.tryParse(returnController.text) ?? 0;
                            if (amt <= 0) {
                              WarningManager.showCategoryAlert(context, 'Please enter a valid amount greater than 0');
                              return;
                            }
                            
                            try {
                              await Provider.of<PortfolioProvider>(context, listen: false).addInvestment(
                                PortfolioModel(id: '', name: nameController.text, type: selectedType, amount: amt, purchaseDate: selectedDate, currentAmount: amt, expectedReturn: ret)
                              );
                              if (context.mounted) {
                                WarningManager.showSuccess(context, 'Investment added successfully');
                                Navigator.pop(context);
                              }
                            } catch (e) {
                              if (context.mounted) WarningManager.showGlobalAlert(context, 'Error saving investment: $e');
                            }
                          } else {
                            WarningManager.showCategoryAlert(context, 'Please enter an investment name and amount');
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        child: const Text('SAVE INVESTMENT', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }
              ),
            );
          }
        );
      }
    );
  }

  void _confirmDelete(PortfolioModel inv) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Investment?'),
        content: const Text('Are you sure you want to delete this investment?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await Provider.of<PortfolioProvider>(context, listen: false).deleteInvestment(inv.id);
              if (mounted) WarningManager.showSuccess(context, 'Investment deleted');
            },
            child: const Text('DELETE', style: TextStyle(color: Colors.red)),
          ),
        ],
      )
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'Stocks': return Colors.blue;
      case 'MF': return Colors.purple;
      case 'FD': return Colors.orange;
      case 'Gold': return Colors.amber;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PortfolioProvider>(context);
    final investments = provider.investments;

    var filteredInvestments = investments.where((inv) {
      if (_selectedFilter == 'All') return true;
      return inv.type == _selectedFilter;
    }).toList();

    double totalPortfolioValue = investments.fold(0, (sum, item) => sum + item.currentAmount);

    Map<String, double> chartData = {};
    for (var inv in investments) {
      chartData[inv.type] = (chartData[inv.type] ?? 0) + inv.currentAmount;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7F4),
        elevation: 0,
        title: const Text('Portfolio', style: TextStyle(color: Color(0xFF1A3C34), fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Color(0xFF1A3C34)),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  title: const Text('Investment Types', style: TextStyle(fontWeight: FontWeight.bold)),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('• Stocks: Buying shares of a company. High risk, high reward.', style: TextStyle(height: 1.5, fontSize: 14)),
                      SizedBox(height: 8),
                      Text('• MF (Mutual Funds): A pool of money managed by experts. Good for SIPs.', style: TextStyle(height: 1.5, fontSize: 14)),
                      SizedBox(height: 8),
                      Text('• FD (Fixed Deposit): Safe, guaranteed returns from a bank. Low risk.', style: TextStyle(height: 1.5, fontSize: 14)),
                      SizedBox(height: 8),
                      Text('• Gold: Safe haven asset, protects against inflation.', style: TextStyle(height: 1.5, fontSize: 14)),
                    ],
                  ),
                  actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('GOT IT'))],
                ),
              );
            },
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, val, child) {
                  return Transform.scale(
                    scale: 0.95 + (0.05 * val),
                    child: Opacity(
                      opacity: val,
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        padding: const EdgeInsets.all(24),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A3C34),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total Net Worth', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1)),
                            const SizedBox(height: 8),
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: totalPortfolioValue),
                              duration: const Duration(milliseconds: 1000),
                              curve: Curves.easeOutExpo,
                              builder: (context, value, _) {
                                return Text(AppFormatters.formatINR(value), style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w900));
                              }
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.trending_up, color: Colors.white, size: 16),
                                  const SizedBox(width: 6),
                                  Text('${investments.length} Active Assets', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  );
                }
              ),
            ),
            if (investments.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ChartWidget(data: chartData),
                ),
              ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _types.length,
                  itemBuilder: (ctx, index) {
                    String type = _types[index];
                    bool isSelected = _selectedFilter == type;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        label: Text(type, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.grey.shade700)),
                        selected: isSelected,
                        showCheckmark: false,
                        backgroundColor: Colors.grey.shade100,
                        selectedColor: Theme.of(context).primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade300)),
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedFilter = type);
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            if (filteredInvestments.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.account_balance_wallet_rounded, size: 64, color: Theme.of(context).primaryColor),
                      ),
                      const SizedBox(height: 24),
                      const Text('Your portfolio is empty', style: TextStyle(color: Color(0xFF1E293B), fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text('Tap + to add your first investment.', style: TextStyle(color: Color(0xFFA0AEC0), fontSize: 15)),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, index) {
                      final inv = filteredInvestments[index];
                      double returnPct = inv.amount > 0 ? ((inv.currentAmount - inv.amount) / inv.amount) * 100 : 0;
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: Duration(milliseconds: 400 + (index * 100).clamp(0, 600)),
                        curve: Curves.easeOutCubic,
                        builder: (context, val, child) {
                          return Transform.translate(
                            offset: Offset(0, 50 * (1 - val)),
                            child: Opacity(opacity: val, child: child),
                          );
                        },
                        child: Dismissible(
                          key: Key(inv.id),
                          background: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(20)),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 24),
                            child: const Icon(Icons.delete, color: Colors.white, size: 28),
                          ),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (direction) async {
                            _confirmDelete(inv);
                            return false;
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(20),
                            decoration: const BoxDecoration(
                              color: Colors.transparent,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: _getTypeColor(inv.type).withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(Icons.show_chart, color: _getTypeColor(inv.type), size: 28),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(inv.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(color: _getTypeColor(inv.type).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                                            child: Text(inv.type, style: TextStyle(color: _getTypeColor(inv.type), fontSize: 10, fontWeight: FontWeight.w800)),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(DateFormat.yMMMd().format(inv.purchaseDate), style: TextStyle(color: Color(0xFF757575), fontSize: 12, fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(AppFormatters.formatINR(inv.currentAmount), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                                    const SizedBox(height: 4),
                                    if (returnPct != 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: returnPct >= 0 ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(4)
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(returnPct >= 0 ? Icons.arrow_upward : Icons.arrow_downward, 
                                              size: 10, color: returnPct >= 0 ? Colors.green : Colors.red),
                                            const SizedBox(width: 2),
                                            Text('${returnPct.abs().toStringAsFixed(1)}%', 
                                              style: TextStyle(color: returnPct >= 0 ? Colors.green : Colors.red, fontWeight: FontWeight.w800, fontSize: 11)),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: filteredInvestments.length,
                  ),
                ),
              ),

            // Monetization UX: Advanced Analytics Paywall
            SliverToBoxAdapter(
              child: _buildAdvancedAnalyticsPaywall(context),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)), // Bottom padding
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddInvestmentSheet,
        backgroundColor: const Color(0xFF1A3C34),
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildAdvancedAnalyticsPaywall(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border.all(color: const Color(0xFFE8E5DE)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Fake Metrics (Blurred)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Advanced Analytics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildFakeMetric('Sharpe Ratio', '1.8', Colors.green),
                      _buildFakeMetric('Portfolio Beta', '0.85', Colors.blue),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildFakeMetric('Alpha', '+2.4%', Colors.green),
                      _buildFakeMetric('Max Drawdown', '-12%', Colors.red),
                    ],
                  ),
                ],
              ),
            ),
            
            // Simple semi-transparent overlay instead of heavy BackdropFilter blur
            Positioned.fill(
              child: Container(
                color: Colors.white.withValues(alpha: 0.85),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_rounded, size: 48, color: Colors.amber.shade600),
                        const SizedBox(height: 12),
                        const Text(
                          'Unlock Advanced Analytics',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 8),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            'Upgrade to Pro to view your risk metrics, sector heatmaps, and AI recommendations.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54, fontSize: 13),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => Navigator.pushNamed(context, '/premium'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber.shade600,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                          child: const Text('Upgrade Now', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildFakeMetric(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF757575), fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
