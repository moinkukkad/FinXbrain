import 'package:flutter/material.dart';

enum NotificationType { market, ai, account, action }

class NotificationTile extends StatelessWidget {
  final NotificationType type;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isUnread;
  final VoidCallback onTap;

  const NotificationTile({
    super.key,
    required this.type,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.isUnread,
    required this.onTap,
  });

  IconData _getIcon() {
    switch (type) {
      case NotificationType.market:
        return Icons.bar_chart;
      case NotificationType.ai:
        return Icons.auto_awesome;
      case NotificationType.account:
        return Icons.account_balance;
      case NotificationType.action:
        return Icons.task_alt;
    }
  }

  Color _getIconColor() {
    switch (type) {
      case NotificationType.market:
        return Colors.orange.shade600;
      case NotificationType.ai:
        return Colors.purple.shade500;
      case NotificationType.account:
        return Colors.blue.shade600;
      case NotificationType.action:
        return Colors.green.shade600;
    }
  }

  String _formatRelativeTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    
    final today = DateTime(now.year, now.month, now.day);
    final msgDate = DateTime(time.year, time.month, time.day);
    final dayDiff = today.difference(msgDate).inDays;

    if (dayDiff == 0) {
      return '${difference.inHours}h ago';
    } else if (dayDiff == 1) {
      return 'Yesterday';
    } else if (dayDiff < 7) {
      return '${dayDiff}d ago';
    }

    return '${time.day.toString().padLeft(2, '0')}/${time.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUnread 
              ? theme.colorScheme.primary.withValues(alpha: 0.05) 
              : Colors.transparent,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left: Colored Icon Container
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _getIconColor(),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getIcon(),
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),

            // Middle: Title & Body
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    body,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Right: Timestamp & Unread Dot
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatRelativeTime(timestamp),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isUnread 
                        ? theme.colorScheme.primary 
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                    fontSize: 10,
                  ),
                ),
                if (isUnread) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary, // Adhering to theme instead of hardcoded blue
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/*
EXAMPLE USAGE:

NotificationTile(
  type: NotificationType.market,
  title: "Tata Motors hit your target!",
  body: "TATAMOTORS just crossed the ₹1150 mark. Review your portfolio to take action.",
  timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
  isUnread: true,
  onTap: () {
    print("Opening notification details...");
  },
)

NotificationTile(
  type: NotificationType.ai,
  title: "FinBrain AI Weekly Insights",
  body: "Your spending in 'Dining' is up 15% this week. Here is how you can optimize it.",
  timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
  isUnread: false,
  onTap: () {},
)
*/
