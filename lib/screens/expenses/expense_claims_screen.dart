import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/services/auth_service.dart';
import 'package:clone_app/services/serverpod_service.dart';
import 'package:clone_app/theme/app_colors.dart';

class ExpenseClaimsScreen extends StatefulWidget {
  const ExpenseClaimsScreen({super.key});

  @override
  State<ExpenseClaimsScreen> createState() => _ExpenseClaimsScreenState();
}

class _ExpenseClaimsScreenState extends State<ExpenseClaimsScreen> {
  List<ExpenseClaim> _claims = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadClaims();
  }

  Future<void> _loadClaims() async {
    setState(() => _isLoading = true);
    try {
      final isAdminOrMgr = AuthService().canReviewApprovals;
      final empCode = isAdminOrMgr ? null : AuthService().employeeCode;
      final res = await ServerpodService().client.hrms.getExpenseClaims(
            employeeCode: empCode,
          );
      if (mounted) {
        setState(() {
          _claims = res;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showSubmitDialog() async {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String category = 'Travel';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text('Submit Expense Claim',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title *'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    DropdownMenuItem(value: 'Travel', child: Text('Travel')),
                    DropdownMenuItem(value: 'Meals', child: Text('Meals')),
                    DropdownMenuItem(value: 'Supplies', child: Text('Supplies')),
                    DropdownMenuItem(value: 'Other', child: Text('Other')),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlgState(() => category = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount (₹) *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'Notes / Bill Ref'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = titleCtrl.text.trim();
                final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
                if (title.isEmpty || amount <= 0) return;
                Navigator.pop(ctx);
                await ServerpodService().client.hrms.submitExpenseClaim(
                      employeeCode: AuthService().employeeCode,
                      employeeName: AuthService().displayName,
                      title: title,
                      category: category,
                      amount: amount,
                      expenseDate: DateTime.now().toUtc(),
                      notes: notesCtrl.text.trim(),
                    );
                _loadClaims();
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _review(ExpenseClaim claim, String status) async {
    if (claim.id == null) return;
    await ServerpodService().client.hrms.reviewExpenseClaim(
          claimId: claim.id!,
          status: status,
          reviewedBy: AuthService().displayName,
        );
    _loadClaims();
  }

  @override
  Widget build(BuildContext context) {
    final canApprove = AuthService().canReviewApprovals;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Expense Claims',
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark)),
              ElevatedButton.icon(
                onPressed: _showSubmitDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New Claim'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _claims.isEmpty
                    ? const Center(child: Text('No expense claims found.'))
                    : ListView.separated(
                        itemCount: _claims.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final c = _claims[index];
                          final isPending = c.status == 'Pending';
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${c.title} • ₹${c.amount.toStringAsFixed(0)}',
                                        style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${c.employeeName} (${c.employeeCode}) • ${c.category}',
                                        style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: c.status == 'Approved'
                                        ? Colors.green.withValues(alpha: 0.1)
                                        : c.status == 'Rejected'
                                            ? Colors.red.withValues(alpha: 0.1)
                                            : Colors.orange
                                                .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    c.status,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: c.status == 'Approved'
                                          ? Colors.green[700]
                                          : c.status == 'Rejected'
                                              ? Colors.red[700]
                                              : Colors.orange[800],
                                    ),
                                  ),
                                ),
                                if (canApprove && isPending) ...[
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.check_circle_outline,
                                        color: Colors.green),
                                    onPressed: () => _review(c, 'Approved'),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.cancel_outlined,
                                        color: Colors.red),
                                    onPressed: () => _review(c, 'Rejected'),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
