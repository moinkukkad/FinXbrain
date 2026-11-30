import 'package:flutter/material.dart';
import 'package:financial_advisory_app/widgets/index.dart'; // Standard widget import

// Local mock model for notifications
class MockNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime timestamp;
  bool isUnread;

  MockNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isUnread = false,
  });
}

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  State<NotificationCenterScreen> createState() => _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  late List<MockNotification> _todayNotifications;
  late List<MockNotification> _earlierNotifications;

  @override
  void initState() {
    super.initState();
    // Initialize Mock Data
    _todayNotifications = [
      MockNotification(
        id: '1',
        type: NotificationType.market,
        title: "NIFTY 50 hits all-time high",
        body: "NIFTY crossed 24,000 — your portfolio gained ₹12,400 today",
        timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
        isUnread: true,
      ),
      MockNotification(
        id: '2',
        type: NotificationType.ai,
        title: "FinBrain AI has a new insight for you",
        body: "Based on your spending, you could save ₹8,000 more this month",
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        isUnread: true,
      ),
      MockNotification(
        id: '3',
        type: NotificationType.action,
        title: "SIP payment due tomorrow",
        body: "Your ₹5,000 SIP in Axis Bluechip Fund is due on 15th Dec",
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        isUnread: false,
      ),
    ];

    _earlierNotifications = [
      MockNotification(
        id: '4',
        type: NotificationType.account,
        title: "Bank account linked successfully",
        body: "Your SBI account ••••4521 is now linked",
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        isUnread: false,
      ),
      MockNotification(
        id: '5',
        type: NotificationType.market,
        title: "Stock recommendation: RELIANCE",
        body: "Analyst upgraded Reliance to Strong Buy with target ₹3,200",
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        isUnread: false,
      ),
      MockNotification(
        id: '6',
        type: NotificationType.action,
        title: "Goal milestone reached!",
        body: "You are 50% of the way to your Dream House goal. Keep it up!",
        timestamp: DateTime.now().subtract(const Duration(days: 3)),
        isUnread: false,
      ),
    ];
  }

  int get _unreadCount {
    return _todayNotifications.where((n) => n.isUnread).length +
        _earlierNotifications.where((n) => n.isUnread).length;
  }

  void _markAllRead() {
    setState(() {
      for (var n in _todayNotifications) {
        n.isUnread = false;
      }
      for (var n in _earlierNotifications) {
        n.isUnread = false;
      }
    });
  }

  void _markAsRead(MockNotification notification) {
    if (notification.isUnread) {
      setState(() {
        notification.isUnread = false;
      });
    }
  }

  void _showPreferencesSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _NotificationPreferencesSheet(),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: 1.2,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildNotificationList(ThemeData theme, List<MockNotification> notifications) {
    return Column(
      children: notifications.map((n) {
        return NotificationTile(
          type: n.type,
          title: n.title,
          body: n.body,
          timestamp: n.timestamp,
          isUnread: n.isUnread,
          onTap: () => _markAsRead(n),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 64),
          Icon(
            Icons.notifications_none, 
            size: 80, 
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            "No notifications yet", 
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              "We will notify you about market moves, AI insights and goal milestones.",
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isEmpty = _todayNotifications.isEmpty && _earlierNotifications.isEmpty;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Row(
          children: [
            Text(
              "Notifications", 
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (_unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "$_unreadCount",
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onPrimary, 
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ]
          ],
        ),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(
                "Mark all read", 
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary, 
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined), // Bell+settings implicit equivalent
            onPressed: _showPreferencesSheet,
          ),
        ],
      ),
      body: isEmpty 
          ? _buildEmptyState(theme)
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_todayNotifications.isNotEmpty) ...[
                    _buildSectionHeader(theme, "Today"),
                    _buildNotificationList(theme, _todayNotifications),
                  ],
                  
                  if (_todayNotifications.isNotEmpty && _earlierNotifications.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.5)),
                    ),
                  
                  if (_earlierNotifications.isNotEmpty) ...[
                    _buildSectionHeader(theme, "Earlier"),
                    _buildNotificationList(theme, _earlierNotifications),
                  ],
                  
                  const SizedBox(height: 48), // Bottom padding
                ],
              ),
            ),
    );
  }
}

// Notification Preferences Bottom Sheet 
class _NotificationPreferencesSheet extends StatefulWidget {
  const _NotificationPreferencesSheet();

  @override
  State<_NotificationPreferencesSheet> createState() => _NotificationPreferencesSheetState();
}

class _NotificationPreferencesSheetState extends State<_NotificationPreferencesSheet> {
  // Mock API Preference States
  bool marketAlerts = true;
  bool stockRecommendations = true;
  bool novaAiInsights = true;
  bool weeklySummary = false;
  bool billReminders = true;
  bool goalMilestones = true;
  bool loginAlerts = true;
  bool pinChangeAlerts = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min, // Hug content safely within screen
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Notification Preferences", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGroupHeader(theme, "Markets"),
                    _buildSwitch(theme, "Market alerts", marketAlerts, (v) => setState(() => marketAlerts = v)),
                    _buildSwitch(theme, "Stock recommendations", stockRecommendations, (v) => setState(() => stockRecommendations = v)),
                    const Divider(height: 32),
                    
                    _buildGroupHeader(theme, "AI Insights"),
                    _buildSwitch(theme, "FinBrain AI insights", novaAiInsights, (v) => setState(() => novaAiInsights = v)),
                    _buildSwitch(theme, "Weekly financial summary", weeklySummary, (v) => setState(() => weeklySummary = v)),
                    const Divider(height: 32),
                    
                    _buildGroupHeader(theme, "Reminders"),
                    _buildSwitch(theme, "Bill & EMI reminders", billReminders, (v) => setState(() => billReminders = v)),
                    _buildSwitch(theme, "Goal milestones", goalMilestones, (v) => setState(() => goalMilestones = v)),
                    const Divider(height: 32),
                    
                    _buildGroupHeader(theme, "Security"),
                    _buildSwitch(theme, "Login alerts", loginAlerts, (v) => setState(() => loginAlerts = v)),
                    _buildSwitch(theme, "PIN change alerts", pinChangeAlerts, (v) => setState(() => pinChangeAlerts = v)),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: PATCH /notifications/preferences API
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.onSurface,
                    foregroundColor: theme.colorScheme.surface,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text("Save Preferences", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSwitch(ThemeData theme, String label, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }
}

/*
EXAMPLE USAGE:

Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const NotificationCenterScreen(),
  ),
);
*/
