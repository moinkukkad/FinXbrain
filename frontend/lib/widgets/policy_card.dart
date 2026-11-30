import 'package:flutter/material.dart';

class PolicyCard extends StatelessWidget {
  final String insurerName;
  final String policyNumber;
  final String type; // "Health", "Life", "Term"
  final double coverAmount;
  final double premium;
  final DateTime renewalDate;
  final String status; // "Active", "Expiring Soon", "Expired"
  final VoidCallback onTap;

  const PolicyCard({
    super.key,
    required this.insurerName,
    required this.policyNumber,
    required this.type,
    required this.coverAmount,
    required this.premium,
    required this.renewalDate,
    required this.status,
    required this.onTap,
  });

  String _formatIndianCurrency(double amount) {
    String numStr = amount.toInt().toString();
    if (numStr.length <= 3) return '₹$numStr';

    String lastThree = numStr.substring(numStr.length - 3);
    String otherNumbers = numStr.substring(0, numStr.length - 3);

    String result = "";
    int count = 0;
    for (int i = otherNumbers.length - 1; i >= 0; i--) {
      result = otherNumbers[i] + result;
      count++;
      if (count % 2 == 0 && i != 0) {
        result = ',$result';
      }
    }
    return '₹$result,$lastThree';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return "${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}";
  }

  IconData _getTypeIcon() {
    switch (type.toLowerCase()) {
      case 'health':
        return Icons.local_hospital;
      case 'life':
        return Icons.favorite;
      case 'term':
        return Icons.shield;
      default:
        return Icons.description;
    }
  }

  Color _getStatusColor(ThemeData theme) {
    final s = status.toLowerCase();
    if (s == 'active') return Colors.green.shade600;
    if (s == 'expiring soon') return Colors.orange.shade700;
    return theme.colorScheme.error; // Red fallback for expired
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _getStatusColor(theme);

    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8E5DE)),
      ),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Row: Insurer, Type Icon, Status Pill
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getTypeIcon(),
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          insurerName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Policy #$policyNumber",
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Middle: Cover Amount
              Text(
                _formatIndianCurrency(coverAmount),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                "Cover Amount",
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              
              const SizedBox(height: 24),
              Divider(color: theme.dividerColor.withValues(alpha: 0.5), height: 1),
              const SizedBox(height: 16),
              
              // Bottom Row: Premium & Renewal Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.payments_outlined, size: 16, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text(
                        "${_formatIndianCurrency(premium)}/yr",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    "Renews ${_formatDate(renewalDate)}",
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/*
EXAMPLE USAGE:

PolicyCard(
  insurerName: "HDFC Ergo",
  policyNumber: "HE-9834-0012",
  type: "Health",
  coverAmount: 1500000,
  premium: 12500,
  renewalDate: DateTime(2026, 11, 24),
  status: "Active", // "Active", "Expiring Soon", "Expired"
  onTap: () {
    print("Opening policy details...");
  },
)
*/
