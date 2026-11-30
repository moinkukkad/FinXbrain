import '../utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/expense_provider.dart';
import '../core/theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _dailyReminderEnabled = true;
  bool _stockPushEnabled = false;

  Future<void> _editField(BuildContext context, String title, String fieldKey, String currentValue, {TextInputType keyboardType = TextInputType.text}) async {
    final TextEditingController controller = TextEditingController(text: currentValue);
    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit $title'),
        content: TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(hintText: 'Enter your $title'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('CANCEL')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final newValue = controller.text.trim();
              if (newValue.isNotEmpty && newValue != currentValue) {
                final userProvider = Provider.of<UserProvider>(context, listen: false);
                if (fieldKey == 'phoneNumber') {
                  await userProvider.updateProfile(phoneNumber: newValue);
                } else if (fieldKey == 'name') {
                  await userProvider.updateProfile(name: newValue);
                } else if (fieldKey == 'city') {
                  await userProvider.updateProfile(city: newValue);
                } else if (fieldKey == 'incomeSource') {
                  await userProvider.updateProfile(incomeSource: newValue);
                } else if (fieldKey == 'dependents') {
                  final intVal = int.tryParse(newValue) ?? 0;
                  await userProvider.updateProfile(dependents: intVal);
                } else if (fieldKey == 'existingEMI') {
                  final doubleVal = double.tryParse(newValue) ?? 0.0;
                  await userProvider.updateProfile(existingEMI: doubleVal);
                } else if (fieldKey == 'monthlyIncome') {
                  final doubleVal = double.tryParse(newValue) ?? 0.0;
                  await userProvider.updateProfile(income: doubleVal);
                }
                userProvider.checkCurrentUser();
              }
            },
            child: Text('SAVE'),
          ),
        ],
      ),
    );
  }

  Future<void> _editDropdownField(BuildContext context, String title, String fieldKey, String currentValue, List<String> options) async {
    String selectedValue = currentValue;
    return showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text('Edit $title'),
            content: DropdownButton<String>(
              value: options.contains(selectedValue) ? selectedValue : options.first,
              isExpanded: true,
              items: options.map((String option) {
                return DropdownMenuItem<String>(
                  value: option,
                  child: Text(option),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setDialogState(() {
                    selectedValue = newValue;
                  });
                }
              },
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text('CANCEL')),
              TextButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  if (selectedValue != currentValue) {
                    final userProvider = Provider.of<UserProvider>(context, listen: false);
                    if (fieldKey == 'riskTolerance') {
                      await userProvider.updateProfile(riskTolerance: selectedValue);
                    } else if (fieldKey == 'investmentExperience') {
                      await userProvider.updateProfile(investmentExperience: selectedValue);
                    }
                    userProvider.checkCurrentUser();
                  }
                },
                child: Text('SAVE'),
              ),
            ],
          );
        }
      ),
    );
  }

  void _mockAvatarUpload() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Avatar image_picker mocked for MVP!'))
    );
  }

  int _calculateAge(String dobStr) {
    if (dobStr.isEmpty) return 0;
    try {
      DateTime dob = DateTime.parse(dobStr);
      DateTime now = DateTime.now();
      int age = now.year - dob.year;
      if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
        age--;
      }
      return age;
    } catch (e) {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    final expenses = Provider.of<ExpenseProvider>(context).getTotalSpent();

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFF1A3C34))));
    }

    String initials = user.name.isNotEmpty 
      ? user.name.trim().split(RegExp(' +')).map((s) => s[0]).take(1).join().toUpperCase()
      : '?';
      
    double savings = user.monthlyIncome - expenses;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Profile', style: AppTheme.titleLarge.copyWith(color: const Color(0xFF1A1A1A))),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF1A1A1A)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/onboarding'),
            child: Text('Edit', style: AppTheme.bodyMedium.copyWith(color: const Color(0xFFC9A84C))),
          ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                SizedBox(height: 24),
                CircleAvatar(
                  radius: 26,
                  backgroundColor: const Color(0xFF1A3C34),
                  child: Text(initials, style: AppTheme.titleLarge.copyWith(color: Colors.white)),
                ),
                SizedBox(height: 16),
                Text(user.name, style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w500, color: const Color(0xFF1A1A1A))),
                SizedBox(height: 4),
                Text(user.email.isNotEmpty ? user.email : 'No email provided', style: AppTheme.bodySmall.copyWith(color: const Color(0xFFAAAAAA))),
                SizedBox(height: 32),
                
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('Monthly Income', AppFormatters.formatINR(user.monthlyIncome), const Color(0xFF1A1A1A))),
                          SizedBox(width: 8),
                          Expanded(child: _buildStatCard('Expenses', AppFormatters.formatINR(expenses), const Color(0xFF1A1A1A))),
                        ],
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('Savings', AppFormatters.formatINR(savings), const Color(0xFFE07B39))),
                          SizedBox(width: 8),
                          Expanded(child: _buildStatCard('Investment Capacity', AppFormatters.formatINR(user.monthlyInvestmentCapacity), const Color(0xFF1A1A1A))),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 32),
              ],
            ),
          ),
          
          SliverList(
            delegate: SliverChildListDelegate([
              _buildSectionHeader('PERSONAL'),
              _buildFlatRow('Name', user.name, () => _editField(context, 'Name', 'name', user.name), true),
              _buildFlatRow('Phone', user.phoneNumber.isNotEmpty ? user.phoneNumber : 'Not Set', () => _editField(context, 'Phone', 'phoneNumber', user.phoneNumber), true),
              _buildFlatRow('Date of Birth', user.dob.isNotEmpty ? user.dob : 'Not Set', null, false),
              _buildFlatRow('Gender', user.gender.isNotEmpty ? user.gender : 'Not Set', null, false),

              SizedBox(height: 16),
              _buildSectionHeader('RISK & PREFERENCES'),
              _buildBadgeRow('Risk Tolerance', user.riskTolerance, () => _editDropdownField(context, 'Risk Tolerance', 'riskTolerance', user.riskTolerance, ['Conservative', 'Moderate', 'Aggressive'])),
              _buildBadgeRow('Experience', user.investmentExperience.isNotEmpty ? user.investmentExperience : 'Beginner', () => _editDropdownField(context, 'Experience', 'investmentExperience', user.investmentExperience.isNotEmpty ? user.investmentExperience : 'Beginner', ['Beginner', 'Intermediate', 'Expert'])),

              SizedBox(height: 16),
              _buildSectionHeader('FINANCIAL PROFILE'),
              _buildBadgeRow('Monthly Income', AppFormatters.formatINR(user.monthlyIncome), () => _editField(context, 'Monthly Income', 'monthlyIncome', user.monthlyIncome.toStringAsFixed(0), keyboardType: TextInputType.number)),
              _buildBadgeRow('Dependents', user.dependents.toString(), () => _editField(context, 'Dependents', 'dependents', user.dependents.toString(), keyboardType: TextInputType.number)),
              _buildBadgeRow('Existing EMI', AppFormatters.formatINR(user.existingEMI), () => _editField(context, 'Existing EMI', 'existingEMI', user.existingEMI.toStringAsFixed(0), keyboardType: TextInputType.number)),
              _buildToggleRow('Has Life Insurance', user.hasInsurance, (val) async {
                final userProvider = Provider.of<UserProvider>(context, listen: false);
                await userProvider.updateProfile(hasInsurance: val);
                userProvider.checkCurrentUser();
              }),

              SizedBox(height: 16),
              _buildSectionHeader('NOTIFICATIONS'),
              _buildToggleRow('Daily Expense Reminder', _dailyReminderEnabled, (val) => setState(() => _dailyReminderEnabled = val)),
              _buildToggleRow('Stock Market Push Alerts', _stockPushEnabled, (val) => setState(() => _stockPushEnabled = val)),

              SizedBox(height: 16),
              _buildSectionHeader('DATA & PRIVACY (DPDP)'),
              _buildActionRow('Download My Data', () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data export will be sent to your email.')));
              }),
              _buildActionRow('Revoke AI Processing Consent', () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text('Revoke AI Consent?'),
                    content: Text('This will disable personalized AI insights. Re-enable anytime in settings.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: Text('CANCEL')),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Consent revoked.')));
                        },
                        child: Text('REVOKE'),
                      ),
                    ],
                  ),
                );
              }),

              SizedBox(height: 16),
              _buildSectionHeader('ACCOUNT'),
              _buildPlainActionRow('Logout', const Color(0xFFE07B39), () {
                HapticFeedback.heavyImpact();
                Provider.of<UserProvider>(context, listen: false).logout();
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              }),
              _buildPlainActionRow('Delete account', const Color(0xFFC0392B), () {
                HapticFeedback.heavyImpact();
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text('Delete Account?'),
                    content: Text('This will permanently delete your account and all data. Cannot be undone.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: Text('CANCEL')),
                      TextButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          try {
                            await Provider.of<UserProvider>(context, listen: false).authService.deleteAccount();
                            if (context.mounted) {
                              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
                            }
                          }
                        },
                        child: Text('DELETE PERMANENTLY', style: AppTheme.body.copyWith(color: Color(0xFFC0392B))),
                      ),
                    ],
                  ),
                );
              }),
              
              SizedBox(height: 120),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTheme.labelSmall.copyWith(color: const Color(0xFFAAAAAA))),
          SizedBox(height: 2),
          Text(value, style: AppTheme.bodyMedium.copyWith(fontSize: 16, fontWeight: FontWeight.bold, color: valueColor)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 8, top: 16),
      child: Text(
        title,
        style: AppTheme.labelSmall.copyWith(color: const Color(0xFFBBBBBB), letterSpacing: 0.08),
      ),
    );
  }

  Widget _buildFlatRow(String label, String value, VoidCallback? onEdit, bool editable) {
    final bool isNotSet = value == 'Not Set' || value.isEmpty;
    return InkWell(
      onTap: onEdit,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE8E5DE), width: 0.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTheme.bodyMedium.copyWith(color: const Color(0xFF888888))),
            Row(
              children: [
                Text(value, style: AppTheme.bodyMedium.copyWith(fontSize: 16, fontWeight: FontWeight.bold, color: isNotSet ? const Color(0xFFBBBBBB) : const Color(0xFF1A1A1A))),
                if (editable) ...[
                  SizedBox(width: 6),
                  const Icon(Icons.edit, size: 10, color: Color(0xFFC9A84C)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadgeRow(String label, String value, VoidCallback onEdit) {
    return InkWell(
      onTap: onEdit,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE8E5DE), width: 0.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTheme.bodyMedium.copyWith(color: const Color(0xFF888888))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.transparent,
                border: Border.all(color: const Color(0xFFC9A84C), width: 0.5),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(value, style: AppTheme.bodyMedium.copyWith(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFFC9A84C))),
                  SizedBox(width: 4),
                  const Icon(Icons.edit, size: 10, color: Color(0xFFC9A84C)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleRow(String label, bool value, ValueChanged<bool> onChanged) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE8E5DE), width: 0.5)),
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
        title: Text(label, style: AppTheme.bodyMedium.copyWith(color: const Color(0xFF888888))),
        value: value,
        activeColor: const Color(0xFF1A3C34),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildActionRow(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE8E5DE), width: 0.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTheme.bodyMedium.copyWith(color: const Color(0xFF1A1A1A))),
            const Icon(Icons.arrow_forward_ios, size: 10, color: Color(0xFFBBBBBB)),
          ],
        ),
      ),
    );
  }

  Widget _buildPlainActionRow(String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE8E5DE), width: 0.5)),
        ),
        child: Text(label, style: AppTheme.bodyMedium.copyWith(color: color)),
      ),
    );
  }
}
