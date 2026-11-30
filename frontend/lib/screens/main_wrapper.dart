import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'dashboard_screen.dart';
import 'markets_screen.dart';
import 'profile_screen.dart';
import 'expense_tracker_screen.dart';
import 'goal_planning_screen.dart';
import 'calculator/calculator_hub_screen.dart';

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    HapticFeedback.mediumImpact();
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = MediaQuery.of(context).size.width > 600;
    
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;
    
    final List<Widget> screensList = [
      const DashboardScreen(),
      const ExpenseTrackerScreen(),
      GoalPlanningScreen(
        userName: user?.name ?? 'User',
        currentNetWorth: 0.0,
        riskLabel: user?.riskTolerance ?? 'Moderate',
        riskScore: 5,
        isRiskSet: user?.riskTolerance != null,
      ),
      const CalculatorHubScreen(),
      MarketsScreen(
        userRiskLabel: user?.riskTolerance ?? 'Moderate',
        userRiskScore: 50,
      ),
    ];

    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _onItemTapped,
              labelType: NavigationRailLabelType.all,
              selectedIconTheme: IconThemeData(color: Theme.of(context).primaryColor),
              selectedLabelTextStyle: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
              leading: Padding(
                padding: const EdgeInsets.only(bottom: 16.0, top: 16.0),
                child: FloatingActionButton(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    Navigator.pushNamed(context, '/expenses');
                  },
                  backgroundColor: Theme.of(context).primaryColor,
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ),
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.home_rounded), label: Text('Home')),
                NavigationRailDestination(icon: Icon(Icons.receipt_long_rounded), label: Text('Expenses')),
                NavigationRailDestination(icon: Icon(Icons.flag_rounded), label: Text('Goals')),
                NavigationRailDestination(icon: Icon(Icons.calculate_rounded), label: Text('Calculators')),
                NavigationRailDestination(icon: Icon(Icons.show_chart_rounded), label: Text('Markets')),
              ],
            ),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: screensList,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      extendBody: false,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
        child: screensList[_selectedIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: const Color(0xFF757575),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        elevation: 20,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long_rounded),
            label: 'Expenses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.flag_outlined),
            activeIcon: Icon(Icons.flag_rounded),
            label: 'Goals',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calculate_outlined),
            activeIcon: Icon(Icons.calculate_rounded),
            label: 'Calculators',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart_outlined),
            activeIcon: Icon(Icons.show_chart_rounded),
            label: 'Markets',
          ),
        ],
      ),
    );
  }


}
