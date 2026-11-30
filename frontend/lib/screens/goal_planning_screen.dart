import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/goal_provider.dart';
import '../providers/user_provider.dart';
import '../providers/expense_provider.dart';
import '../models/goal_model.dart';
import '../widgets/goal_card.dart';
import '../widgets/custom_event_calendar.dart';
import 'package:intl/intl.dart';
import '../utils/formatters.dart';

class GoalPlanningScreen extends StatefulWidget {
  final String userName;
  final double currentNetWorth;
  final String riskLabel;
  final int riskScore;
  final bool isRiskSet;

  const GoalPlanningScreen({
    super.key,
    required this.userName,
    required this.currentNetWorth,
    required this.riskLabel,
    required this.riskScore,
    required this.isRiskSet,
  });

  @override
  State<GoalPlanningScreen> createState() => _GoalPlanningScreenState();
}

class _GoalPlanningScreenState extends State<GoalPlanningScreen> with SingleTickerProviderStateMixin {
  late AnimationController _chartAnimController;
  late Animation<double> _chartAnimation;
  
  List<GoalModel> _aiGoals = [];
  GoalModel? _completedGoalOverlay;

  @override
  void initState() {
    super.initState();
    _chartAnimController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _chartAnimation = CurvedAnimation(parent: _chartAnimController, curve: Curves.easeInOut);
    _chartAnimController.value = 1.0;

    _aiGoals = [
      GoalModel(
        id: "ai_mock_1",
        name: "Emergency Fund",
        targetAmount: 500000,
        currentAmount: 0,
        deadline: DateTime.now().add(const Duration(days: 365)),
      ),
      GoalModel(
        id: "ai_mock_2",
        name: "Retirement Booster",
        targetAmount: 10000000,
        currentAmount: 0,
        deadline: DateTime.now().add(const Duration(days: 365 * 10)),
      ),
    ];
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GoalProvider>(context, listen: false).loadGoals();
    });
  }

  @override
  void dispose() {
    _chartAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF8F7F4),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text('Goal Planning', style: TextStyle(color: Color(0xFF1A1A1A), fontSize: 13, fontWeight: FontWeight.w500)),
            centerTitle: true,
            iconTheme: const IconThemeData(color: Color(0xFF1A1A1A)),
          ),
          body: Consumer3<GoalProvider, UserProvider, ExpenseProvider>(
            builder: (context, goalProvider, userProvider, expenseProvider, child) {
              final goals = goalProvider.goals;
              final activeGoals = goals.where((g) => g.currentAmount < g.targetAmount).toList();
              final completedGoals = goals.where((g) => g.currentAmount >= g.targetAmount).toList();
              final savingsRate = userProvider.user!.monthlyIncome - expenseProvider.getTotalSpent();

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: _buildHeader(widget.riskLabel, widget.riskScore),
                  ),
                  SliverToBoxAdapter(
                    child: _buildGraph(activeGoals, savingsRate, widget.currentNetWorth, widget.riskLabel),
                  ),
                  SliverToBoxAdapter(
                    child: _buildInsights(activeGoals, savingsRate),
                  ),
                  
                  if (_aiGoals.isNotEmpty) ...[
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final aiGoal = _aiGoals[index];
                          return Padding(
                            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 8),
                            child: InkWell(
                              onTap: () {
                                goalProvider.addGoal(aiGoal);
                                setState(() => _aiGoals.removeAt(index));
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                  content: Text('Added ${aiGoal.name}!', style: const TextStyle(color: Colors.white)),
                                  backgroundColor: const Color(0xFF1A3C34),
                                  behavior: SnackBarBehavior.floating,
                                ));
                              },
                              borderRadius: BorderRadius.circular(100),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(100),
                                  border: Border.all(color: const Color(0xFFC9A84C).withValues(alpha: 0.3)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.auto_awesome, size: 16, color: Color(0xFFC9A84C)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text('AI Suggests: ${aiGoal.name} (${AppFormatters.formatINR(aiGoal.targetAmount)})', 
                                        style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A1A))),
                                    ),
                                    const Icon(Icons.add_circle_outline, size: 20, color: Color(0xFF1A3C34)),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: _aiGoals.length,
                      ),
                    ),
                  ],

                  if (activeGoals.isNotEmpty) ...[
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    SliverToBoxAdapter(child: _buildSectionTitle('ACTIVE GOALS')),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final goal = activeGoals[index];
                          return GoalCard(
                            goal: goal,
                            onDelete: () => goalProvider.deleteGoal(goal.id),
                            onAddFunds: (amount) {
                              final updatedGoal = goal.copyWith(currentAmount: goal.currentAmount + amount);
                              goalProvider.updateGoal(updatedGoal);
                            },
                          );
                        },
                        childCount: activeGoals.length,
                      ),
                    ),
                  ],

                  if (completedGoals.isNotEmpty) ...[
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    SliverToBoxAdapter(child: _buildSectionTitle('COMPLETED GOALS')),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final goal = completedGoals[index];
                          return GoalCard(
                            goal: goal,
                            isCompleted: true,
                            onDelete: () => goalProvider.deleteGoal(goal.id),
                          );
                        },
                        childCount: completedGoals.length,
                      ),
                    ),
                  ],
                  const SliverToBoxAdapter(child: SizedBox(height: 60)),
                ],
              );
            },
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddGoalSheet(context),
            backgroundColor: const Color(0xFF1A3C34),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
        if (_completedGoalOverlay != null)
          _buildConfettiOverlay(),
      ],
    );
  }

  Widget _buildConfettiOverlay() {
    return Positioned.fill(
      child: Container(
        color: const Color(0xFFF8F7F4),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: Color(0xFF1A3C34),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 24),
              Text('${_completedGoalOverlay!.name} achieved', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: Color(0xFF1A1A1A))),
              const SizedBox(height: 8),
              Text('You saved ${AppFormatters.formatINR(_completedGoalOverlay!.targetAmount)} towards this goal', style: const TextStyle(fontSize: 13, color: Color(0xFFAAAAAA))),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  setState(() => _completedGoalOverlay = null);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A3C34),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Continue', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 9, color: Color(0xFFBBBBBB), letterSpacing: 0.08, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildHeader(String riskLabel, int riskScore) {
    Color riskColor = const Color(0xFFE07B39); // Amber for Moderate
    if (riskLabel.toLowerCase() == 'conservative') riskColor = const Color(0xFF1A3C34);
    if (riskLabel.toLowerCase() == 'aggressive') riskColor = const Color(0xFFC0392B);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          const Text('Wealth Projection', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: Color(0xFF1A1A1A))),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: riskColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text('$riskScore · $riskLabel', style: TextStyle(fontSize: 9, color: riskColor, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _buildGraph(List<GoalModel> activeGoals, double savingsRate, double netWorth, String riskLabel) {
    return Container(
      height: 250,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
      child: AnimatedBuilder(
        animation: _chartAnimation,
        builder: (context, child) {
          return CustomPaint(
            painter: _ProjectionChartPainter(
              activeGoals: activeGoals,
              aiGoals: _aiGoals,
              savingsRate: savingsRate,
              netWorth: netWorth,
              riskLabel: riskLabel,
              animationValue: _chartAnimation.value,
            ),
          );
        },
      ),
    );
  }

  Widget _buildInsights(List<GoalModel> activeGoals, double savingsRate) {
    List<String> insights = [];
    if (activeGoals.isEmpty) {
      insights.add("You have no active goals. Add a goal to see insights.");
    } else if (savingsRate <= 0) {
      insights.add("Your savings rate is negative or zero. Goals are at risk.");
    } else {
      GoalModel? closestGoal;
      int minDays = 999999;
      for (var g in activeGoals) {
        int days = g.deadline.difference(DateTime.now()).inDays;
        if (days >= 0 && days < minDays) {
          minDays = days;
          closestGoal = g;
        }
      }

      if (closestGoal != null) {
        double monthsLeft = minDays / 30;
        double neededPerMonth = (closestGoal.targetAmount - closestGoal.currentAmount) / (monthsLeft > 0 ? monthsLeft : 1);
        
        if (neededPerMonth > savingsRate) {
          insights.add("Your ${closestGoal.name} deadline is at risk — you need ${AppFormatters.formatINR(neededPerMonth - savingsRate)} more per month to stay on track.");
        } else {
          int monthsToReach = ((closestGoal.targetAmount - closestGoal.currentAmount) / savingsRate).ceil();
          insights.add("At your current saving rate of ${AppFormatters.formatINR(savingsRate)}/month, you'll reach ${closestGoal.name} in $monthsToReach months.");
        }
      }

      double totalNeeded = 0;
      for (var g in activeGoals) {
        int days = g.deadline.difference(DateTime.now()).inDays;
        double monthsLeft = days / 30;
        if (monthsLeft > 0) {
          totalNeeded += (g.targetAmount - g.currentAmount) / monthsLeft;
        }
      }

      if (activeGoals.length > 1 && totalNeeded > savingsRate) {
        insights.add("You have ${activeGoals.length} goals competing for ${AppFormatters.formatINR(savingsRate)} savings — consider prioritizing ${closestGoal?.name ?? 'one'}.");
      }
    }

    if (insights.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 80,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: PageView(
        controller: PageController(viewportFraction: 0.9),
        children: insights.take(3).map((insight) => Container(
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8E5DE), width: 0.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2, right: 12),
                child: Icon(Icons.auto_awesome, size: 16, color: Color(0xFFC9A84C)),
              ),
              Expanded(
                child: Text(insight, style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A1A), height: 1.4)),
              ),
            ],
          ),
        )).toList(),
      ),
    );
  }

  void _showAddGoalSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 365));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF8F7F4),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 24, right: 24, top: 24, ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('New Goal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Color(0xFF1A1A1A))),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Goal Name', border: UnderlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Target Amount (₹)', border: UnderlineInputBorder()),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Target Date', style: TextStyle(fontSize: 14, color: Color(0xFF888888))),
                    TextButton(
                      onPressed: () async {
                        final goalProvider = Provider.of<GoalProvider>(ctx, listen: false);
                        final goalDates = goalProvider.goals.map((g) => g.deadline).toSet();
                        
                        final date = await showDialog<DateTime>(
                          context: ctx,
                          builder: (context) => CustomEventCalendar(
                            initialDate: selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365 * 30)),
                            eventDates: goalDates,
                            markerColor: const Color(0xFFC9A84C),
                          ),
                        );
                        if (date != null) {setSheetState(() => selectedDate = date);}
                      },
                      child: Text('${selectedDate.day}/${selectedDate.month}/${selectedDate.year}', style: const TextStyle(color: Color(0xFF1A3C34))),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameCtrl.text.isNotEmpty && targetCtrl.text.isNotEmpty) {
                        final goal = GoalModel(
                          id: '', // Firestore auto-generates ID if empty
                          name: nameCtrl.text,
                          targetAmount: double.tryParse(targetCtrl.text) ?? 0,
                          currentAmount: 0,
                          deadline: selectedDate,
                        );
                        Provider.of<GoalProvider>(context, listen: false).addGoal(goal);
                        Navigator.pop(ctx);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A3C34),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Save Goal', style: TextStyle(color: Colors.white, fontSize: 15)),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        }
      ),
    );
  }
}

class _ProjectionChartPainter extends CustomPainter {
  final List<GoalModel> activeGoals;
  final List<GoalModel> aiGoals;
  final double savingsRate;
  final double netWorth;
  final String riskLabel;
  final double animationValue;

  _ProjectionChartPainter({
    required this.activeGoals,
    required this.aiGoals,
    required this.savingsRate,
    required this.netWorth,
    required this.riskLabel,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width == 0 || size.height == 0) return;

    final paintDashed = Paint()
      ..color = const Color(0xFFBBBBBB)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
      
    final paintSolid = Paint()
      ..color = const Color(0xFF1A3C34)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    double growthRate = 0.12; 
    if (riskLabel.toLowerCase() == 'conservative') growthRate = 0.08;
    if (riskLabel.toLowerCase() == 'aggressive') growthRate = 0.16;

    final double monthlyRate = growthRate / 12;
    final int projectionMonths = 120; // 10 years
    
    List<double> withoutGoals = [];
    List<double> withGoals = [];
    double currentWithout = netWorth;
    double currentWith = netWorth;

    for (int m = 0; m <= projectionMonths; m++) {
      if (m % 12 == 0) {
        withoutGoals.add(currentWithout);
        withGoals.add(currentWith);
      }
      currentWithout = currentWithout * (1 + monthlyRate);
      currentWith = (currentWith * (1 + monthlyRate)) + (savingsRate > 0 ? savingsRate : 0);
    }

    double maxVal = withoutGoals.reduce(math.max);
    maxVal = math.max(maxVal, withGoals.reduce(math.max));
    if (maxVal == 0) maxVal = 1;

    double stepX = size.width / (withoutGoals.length - 1);
    
    Path dashedPath = Path();
    Path solidPath = Path();

    for (int i = 0; i < withoutGoals.length; i++) {
      double x = i * stepX;
      double yWithout = size.height - ((withoutGoals[i] / maxVal) * size.height);
      double yWith = size.height - ((withGoals[i] / maxVal) * size.height);
      
      if (i == 0) {
        dashedPath.moveTo(x, yWithout);
        solidPath.moveTo(x, yWith);
      } else {
        // Create manual dashes
        double prevX = (i - 1) * stepX;
        double prevYWithout = size.height - ((withoutGoals[i-1] / maxVal) * size.height);
        
        double distance = math.sqrt(math.pow(x - prevX, 2) + math.pow(yWithout - prevYWithout, 2));
        double dashLen = 6, gapLen = 6;
        double dashes = distance / (dashLen + gapLen);
        for(int d=0; d < dashes; d++) {
          double startProgress = d / dashes;
          double endProgress = (d + (dashLen / (dashLen + gapLen))) / dashes;
          if (endProgress > 1.0) endProgress = 1.0;
          dashedPath.moveTo(
            prevX + (x - prevX) * startProgress,
            prevYWithout + (yWithout - prevYWithout) * startProgress,
          );
          dashedPath.lineTo(
            prevX + (x - prevX) * endProgress,
            prevYWithout + (yWithout - prevYWithout) * endProgress,
          );
        }
        
        solidPath.lineTo(x, yWith);
      }
    }

    canvas.drawPath(dashedPath, paintDashed);
    
    // Draw animated solid path
    Path animatedSolid = Path();
    for (var metric in solidPath.computeMetrics()) {
      animatedSolid.addPath(metric.extractPath(0, metric.length * animationValue), Offset.zero);
    }
    canvas.drawPath(animatedSolid, paintSolid);

    // Plot dots for goals
    final now = DateTime.now();
    for (var goal in activeGoals) {
      int days = goal.deadline.difference(now).inDays;
      if (days > 0 && days <= projectionMonths * 30) {
        double fractionalYear = days / 365.0;
        double x = fractionalYear * stepX;
        
        int idx1 = fractionalYear.floor();
        int idx2 = math.min(idx1 + 1, withGoals.length - 1);
        double remainder = fractionalYear - idx1;
        double y1 = size.height - ((withGoals[idx1] / maxVal) * size.height);
        double y2 = size.height - ((withGoals[idx2] / maxVal) * size.height);
        double y = y1 + (y2 - y1) * remainder;

        canvas.drawCircle(Offset(x, y), 6 * animationValue, Paint()..color = const Color(0xFFC9A84C)..style = PaintingStyle.fill);
        canvas.drawCircle(Offset(x, y), 6 * animationValue, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2);
      }
    }

    // Plot AI dots
    for (var goal in aiGoals) {
      int days = goal.deadline.difference(now).inDays;
      if (days > 0 && days <= projectionMonths * 30) {
        double fractionalYear = days / 365.0;
        double x = fractionalYear * stepX;
        
        int idx1 = fractionalYear.floor();
        int idx2 = math.min(idx1 + 1, withGoals.length - 1);
        double remainder = fractionalYear - idx1;
        double y1 = size.height - ((withGoals[idx1] / maxVal) * size.height);
        double y2 = size.height - ((withGoals[idx2] / maxVal) * size.height);
        double y = y1 + (y2 - y1) * remainder;

        canvas.drawCircle(Offset(x, y), 4 * animationValue, Paint()..color = const Color(0xFFBBBBBB)..style = PaintingStyle.fill);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ProjectionChartPainter oldDelegate) => true;
}
