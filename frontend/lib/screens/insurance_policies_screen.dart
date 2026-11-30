import 'package:flutter/material.dart';
import 'package:financial_advisory_app/widgets/index.dart'; // Standard widget import

class InsurancePoliciesScreen extends StatefulWidget {
  const InsurancePoliciesScreen({super.key});

  @override
  State<InsurancePoliciesScreen> createState() => _InsurancePoliciesScreenState();
}

class _InsurancePoliciesScreenState extends State<InsurancePoliciesScreen> {
  // Helpers
  String _formatCurrency(double amount) {
    String numStr = amount.toInt().abs().toString();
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

  void _showAddPolicySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Required for input forms
      backgroundColor: Colors.transparent,
      builder: (context) => const _AddPolicyBottomSheet(),
    );
  }

  void _showPolicyDetailSheet(String policyNumber) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Policy Details", 
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text("Policy Number: $policyNumber"),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("Close"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // UI Sections
  Widget _buildSummaryCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Total Coverage", style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54)),
          const SizedBox(height: 8),
          Text(
            _formatCurrency(12000000),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: Colors.black87,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMiniStat(theme, "Active Policies", "2"),
              _buildMiniStat(theme, "Expiring Soon", "1"),
              _buildMiniStat(theme, "Total Premium/yr", _formatCurrency(45000)),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(color: Colors.black12, height: 1),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              // TODO: navigate to coverage_gap_screen.dart
            },
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 44),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "View Coverage Gap Analysis",
                  style: TextStyle(
                    color: Color(0xFFF2994A), // Orange accent requested
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward_ios, size: 12, color: Color(0xFFF2994A)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(ThemeData theme, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 2),
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54, fontSize: 10)),
      ],
    );
  }

  Widget _buildPoliciesList(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "My Policies", 
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 16),
        PolicyCard(
          insurerName: "Star Health Insurance",
          policyNumber: "SH-2024-00123",
          type: "Health",
          coverAmount: 1000000,
          premium: 18000,
          renewalDate: DateTime(2025, 3, 15),
          status: "Active",
          onTap: () => _showPolicyDetailSheet("SH-2024-00123"),
        ),
        const SizedBox(height: 12),
        PolicyCard(
          insurerName: "LIC of India",
          policyNumber: "LIC-789456",
          type: "Life",
          coverAmount: 10000000,
          premium: 24000,
          renewalDate: DateTime(2025, 1, 10),
          status: "Expiring Soon",
          onTap: () => _showPolicyDetailSheet("LIC-789456"),
        ),
        const SizedBox(height: 12),
        PolicyCard(
          insurerName: "HDFC ERGO",
          policyNumber: "HE-2023-445",
          type: "Term",
          coverAmount: 20000000,
          premium: 12000,
          renewalDate: DateTime(2024, 11, 30),
          status: "Expired",
          onTap: () => _showPolicyDetailSheet("HE-2023-445"),
        ),
      ],
    );
  }

  Widget _buildClaimsTracker(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Claims", 
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.black12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Star Health Insurance", style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text("ID: CLM-2024-001", style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54)),
                    ],
                  ),
                  Text(
                    _formatCurrency(45000),
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Horizontal status stepper 
              _buildStepper(theme, ["Filed", "Under Review", "Approved", "Settled"], 1),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepper(ThemeData theme, List<String> steps, int currentIndex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(steps.length, (index) {
        bool isActive = index <= currentIndex;
        bool isCurrent = index == currentIndex;
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 2, 
                      color: index == 0 ? Colors.transparent : (isActive ? theme.colorScheme.primary : Colors.black12),
                    ),
                  ),
                  Container(
                    width: 14, height: 14,
                    decoration: BoxDecoration(
                      color: isCurrent ? Colors.white : (isActive ? theme.colorScheme.primary : Colors.white),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isActive ? theme.colorScheme.primary : Colors.black26, 
                        width: isCurrent ? 4 : 1,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 2, 
                      color: index == steps.length - 1 ? Colors.transparent : (index < currentIndex ? theme.colorScheme.primary : Colors.black12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                steps[index],
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 10,
                  color: isActive ? Colors.black87 : Colors.black45,
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAF8),
        elevation: 0,
        title: const Text("Insurance", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.black87),
            onPressed: _showAddPolicySheet,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCard(theme),
            const SizedBox(height: 40),
            _buildPoliciesList(theme),
            const SizedBox(height: 40),
            _buildClaimsTracker(theme),
            const SizedBox(height: 48), // Bottom safe space padding
          ],
        ),
      ),
    );
  }
}

// Add Policy Bottom Sheet Form
class _AddPolicyBottomSheet extends StatefulWidget {
  const _AddPolicyBottomSheet();

  @override
  State<_AddPolicyBottomSheet> createState() => _AddPolicyBottomSheetState();
}

class _AddPolicyBottomSheetState extends State<_AddPolicyBottomSheet> {
  String _selectedType = "Health";
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Accommodates the soft keyboard safely
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Add New Policy", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 24),
            _buildTextField(theme, "Insurer Name", Icons.business),
            const SizedBox(height: 16),
            _buildTextField(theme, "Policy Number", Icons.numbers),
            const SizedBox(height: 16),
            _buildDropdown(theme, "Policy Type", ["Health", "Life", "Term"]),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildTextField(theme, "Cover Amount", null, prefixText: "₹", isNumber: true)),
                const SizedBox(width: 16),
                Expanded(child: _buildTextField(theme, "Annual Premium", null, prefixText: "₹", isNumber: true)),
              ],
            ),
            const SizedBox(height: 16),
            _buildDateField(theme, "Renewal Date"),
            const SizedBox(height: 24),
            
            // Upload Document Block
            InkWell(
              onTap: () {
                // TODO: implement file picker
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.02),
                  borderRadius: BorderRadius.circular(12),
                  // Fallback for dashed border to avoid 3rd party dotted package
                  border: Border.all(color: Colors.black12, width: 1.5), 
                ),
                child: Column(
                  children: [
                    const Icon(Icons.upload_file, color: Colors.black54, size: 32),
                    const SizedBox(height: 8),
                    Text(
                      "Tap to upload policy document", 
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // TODO: POST /insurance/policies API
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text("Save Policy", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(ThemeData theme, String label, IconData? icon, {String? prefixText, bool isNumber = false}) {
    return TextField(
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon != null ? Icon(icon, size: 20, color: Colors.black54) : null,
        prefixText: prefixText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.black12)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.black12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _buildDropdown(ThemeData theme, String label, List<String> items) {
    return DropdownButtonFormField<String>(
      initialValue: _selectedType,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: (val) {
        if (val != null) setState(() => _selectedType = val);
      },
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.black12)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.black12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _buildDateField(ThemeData theme, String label) {
    return TextField(
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today, size: 20, color: Colors.black54),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.black12)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.black12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      onTap: () async {
        await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime(2050),
        );
      },
    );
  }
}

/*
EXAMPLE USAGE:

Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const InsurancePoliciesScreen(),
  ),
);
*/
