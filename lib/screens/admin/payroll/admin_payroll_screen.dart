import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/services/admin_serverpod_service.dart';
import 'package:clone_app/theme/admin_colors.dart';
import 'package:clone_app/models/salary_breakdown.dart';
import 'package:clone_app/utils/web_file_downloader.dart';
import 'package:clone_app/widgets/admin/payslip_modal_dialog.dart';

class AdminPayrollScreen extends StatefulWidget {
  const AdminPayrollScreen({super.key});

  @override
  State<AdminPayrollScreen> createState() => _AdminPayrollScreenState();
}

class _AdminPayrollScreenState extends State<AdminPayrollScreen> {
  bool _isLoading = true;
  String _selectedMonth = 'October 2026';
  List<EmployeeRecord> _employees = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    setState(() => _isLoading = true);
    try {
      final list = await AdminServerpodService().getEmployees();
      if (mounted) setState(() => _employees = list);
    } catch (e) {
      debugPrint('Error loading payroll: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _exportBankBatchFile() {
    if (_employees.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No employees found to export batch file')),
      );
      return;
    }

    final buffer = StringBuffer();
    // Standard Banking NEFT/RTGS CSV Header
    buffer.writeln('Sr No,Beneficiary Name,Employee Code,Bank Account Number,IFSC Code,Bank Name,Payment Mode,Amount (INR),Narration');

    int index = 1;
    for (final emp in _employees) {
      final gross = double.tryParse(emp.gender ?? '') ?? 68000.0;
      final sal = SalaryBreakdown.fromGross(gross);

      String bankName = 'HDFC Bank';
      String accountNo = '50100492817263';
      String ifsc = 'HDFC0001234';

      if (emp.bloodGroup != null && emp.bloodGroup!.startsWith('{')) {
        try {
          final data = jsonDecode(emp.bloodGroup!) as Map<String, dynamic>;
          bankName = data['bankName'] ?? bankName;
          accountNo = data['accountNo'] ?? accountNo;
          ifsc = data['ifsc'] ?? ifsc;
        } catch (_) {}
      }

      final amount = sal.netPay.toStringAsFixed(0);
      final narration = 'Salary $_selectedMonth';

      buffer.writeln('$index,"${emp.name}","${emp.code}","$accountNo","$ifsc","$bankName","NEFT",$amount,"$narration"');
      index++;
    }

    final filename = 'ITDhrms_Bank_Disbursement_${_selectedMonth.replaceAll(' ', '_')}.csv';
    WebFileDownloader.downloadString(
      content: buffer.toString(),
      filename: filename,
      mimeType: 'text/csv;charset=utf-8',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Bank Batch CSV ($filename) exported successfully for ${_employees.length} employees!'),
        backgroundColor: AdminColors.statusPresent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _employees.where((e) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return e.name.toLowerCase().contains(q) || e.code.toLowerCase().contains(q) || e.department.toLowerCase().contains(q);
    }).toList();

    double totalGross = 0;
    double totalNet = 0;
    double totalDeductions = 0;

    for (final emp in _employees) {
      final gross = double.tryParse(emp.gender ?? '') ?? 68000.0;
      final sal = SalaryBreakdown.fromGross(gross);
      totalGross += sal.gross;
      totalNet += sal.netPay;
      totalDeductions += sal.deductions;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Controls: Month Selector & Run Payroll Button
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AdminColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded, size: 16, color: AdminColors.primaryBlue),
                    const SizedBox(width: 8),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedMonth,
                        items: ['October 2026', 'September 2026', 'August 2026']
                            .map((m) => DropdownMenuItem(value: m, child: Text(m, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600))))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedMonth = val);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),

              // Export Bank NEFT file
              OutlinedButton.icon(
                onPressed: _exportBankBatchFile,
                icon: const Icon(Icons.account_balance_rounded, size: 16),
                label: Text('Export Bank Batch File', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AdminColors.navyPrimary,
                  side: const BorderSide(color: AdminColors.border),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(width: 12),

              // Lock & Process Payroll
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Payroll for $_selectedMonth locked and processed for ${_employees.length} employees!'),
                      backgroundColor: AdminColors.statusPresent,
                    ),
                  );
                },
                icon: const Icon(Icons.lock_outline_rounded, size: 16, color: Colors.white),
                label: Text('Run & Lock Payroll', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.statusPresent,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Summary KPI Cards
          Row(
            children: [
              Expanded(
                child: _buildMetricCard('TOTAL NET PAYOUT', '₹ ${totalNet.toStringAsFixed(0)}', '${_employees.length} Employees', AdminColors.primaryBlue),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMetricCard('GROSS SALARY COST', '₹ ${totalGross.toStringAsFixed(0)}', 'Company Payroll CTC', const Color(0xFF0F172A)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMetricCard('TOTAL STATUTORY DEDUCTIONS', '₹ ${totalDeductions.toStringAsFixed(0)}', 'PF, PT & TDS Total', AdminColors.statusLeave),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMetricCard('PAYROLL CYCLE', 'Oct 1 - Oct 31', 'Status: Ready to Disburse', AdminColors.statusPresent),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Search Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AdminColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search salary register by employee name, code...',
                      prefixIcon: const Icon(Icons.search, size: 18, color: AdminColors.textMuted),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AdminColors.border)),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Employee Salary Register Table
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AdminColors.border),
            ),
            child: _isLoading
                ? const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator(color: AdminColors.primaryBlue)),
                  )
                : Column(
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        decoration: const BoxDecoration(
                          color: AdminColors.surfaceLight,
                          borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                          border: Border(bottom: BorderSide(color: AdminColors.border)),
                        ),
                        child: Row(
                          children: [
                            _col('EMP CODE', flex: 2),
                            _col('EMPLOYEE', flex: 4),
                            _col('BASIC', flex: 2, right: true),
                            _col('HRA', flex: 2, right: true),
                            _col('SPECIAL', flex: 2, right: true),
                            _col('GROSS PAY', flex: 2, right: true),
                            _col('PF+PT+TDS', flex: 2, right: true),
                            _col('NET TAKE-HOME', flex: 3, right: true),
                            _col('ACTIONS', flex: 3, right: true),
                          ],
                        ),
                      ),

                      // Rows
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, color: AdminColors.borderLight),
                        itemBuilder: (ctx, i) {
                          final emp = filtered[i];
                          final grossVal = double.tryParse(emp.gender ?? '') ?? 68000.0;
                          final sal = SalaryBreakdown.fromGross(grossVal);

                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            child: Row(
                              children: [
                                // Code
                                Expanded(
                                  flex: 2,
                                  child: Text(emp.code, style: GoogleFonts.robotoMono(fontSize: 12, fontWeight: FontWeight.w700, color: AdminColors.primaryBlue)),
                                ),

                                // Name
                                Expanded(
                                  flex: 4,
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor: AdminColors.navySidebar,
                                        child: Text(emp.initials, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(emp.name, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AdminColors.textDark)),
                                            Text(emp.role, style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Basic
                                Expanded(
                                  flex: 2,
                                  child: Text('₹${sal.basic.toStringAsFixed(0)}', textAlign: TextAlign.right, style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textDark)),
                                ),

                                // HRA
                                Expanded(
                                  flex: 2,
                                  child: Text('₹${sal.hra.toStringAsFixed(0)}', textAlign: TextAlign.right, style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textDark)),
                                ),

                                // Special
                                Expanded(
                                  flex: 2,
                                  child: Text('₹${sal.special.toStringAsFixed(0)}', textAlign: TextAlign.right, style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textDark)),
                                ),

                                // Gross
                                Expanded(
                                  flex: 2,
                                  child: Text('₹${sal.gross.toStringAsFixed(0)}', textAlign: TextAlign.right, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textDark)),
                                ),

                                // Deductions
                                Expanded(
                                  flex: 2,
                                  child: Text('₹${sal.deductions.toStringAsFixed(0)}', textAlign: TextAlign.right, style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.statusAbsent)),
                                ),

                                // Net
                                Expanded(
                                  flex: 3,
                                  child: Text('₹${sal.netPay.toStringAsFixed(0)}', textAlign: TextAlign.right, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AdminColors.statusPresent)),
                                ),

                                // Action Buttons
                                Expanded(
                                  flex: 3,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_note_rounded, size: 20, color: AdminColors.primaryBlue),
                                        tooltip: 'Edit Gross Salary',
                                        onPressed: () => _openEditSalaryDialog(emp),
                                      ),
                                      const SizedBox(width: 4),
                                      OutlinedButton(
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (_) => PayslipModalDialog(employee: emp, monthYear: _selectedMonth),
                                          );
                                        },
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: AdminColors.primaryBlue,
                                          side: const BorderSide(color: Color(0xFFBFDBFE)),
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        ),
                                        child: Text('Payslip', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _openEditSalaryDialog(EmployeeRecord emp) {
    final currentGross = double.tryParse(emp.gender ?? '') ?? 68000.0;
    final controller = TextEditingController(text: currentGross.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final parsedGross = double.tryParse(controller.text.trim().replaceAll(',', '').replaceAll('₹', '')) ?? currentGross;
            final breakdown = SalaryBreakdown.fromGross(parsedGross);

            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              backgroundColor: Colors.white,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.currency_rupee_rounded, size: 20, color: AdminColors.primaryBlue),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Edit Monthly Salary', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AdminColors.textDark)),
                                  Text('${emp.name} (${emp.code})', style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted)),
                                ],
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20, color: AdminColors.textMuted),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: AdminColors.border),
                      const SizedBox(height: 16),

                      Text('Gross Monthly Pay (CTC) (₹)', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textDark)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: controller,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AdminColors.primaryBlue),
                        decoration: InputDecoration(
                          prefixText: '₹ ',
                          prefixStyle: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AdminColors.primaryBlue),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AdminColors.border)),
                        ),
                        onChanged: (_) => setModalState(() {}),
                      ),
                      const SizedBox(height: 16),

                      // Breakdown Preview Card
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AdminColors.border),
                        ),
                        child: Column(
                          children: [
                            _previewRow('Basic (50%)', '₹${breakdown.basic.toStringAsFixed(0)}'),
                            const SizedBox(height: 6),
                            _previewRow('HRA (25%)', '₹${breakdown.hra.toStringAsFixed(0)}'),
                            const SizedBox(height: 6),
                            _previewRow('Special Allowance (25%)', '₹${breakdown.special.toStringAsFixed(0)}'),
                            const Divider(height: 14, color: AdminColors.border),
                            _previewRow('Deductions (PF+PT+TDS)', '- ₹${breakdown.deductions.toStringAsFixed(0)}', isDeduction: true),
                            const Divider(height: 14, color: AdminColors.border),
                            _previewRow('Net Take-Home Pay', '₹${breakdown.netPay.toStringAsFixed(0)}', isBold: true, color: AdminColors.statusPresent),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Action Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text('Cancel', style: GoogleFonts.poppins(fontSize: 13)),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () async {
                              final newSalStr = parsedGross.toStringAsFixed(0);
                              final updatedEmp = emp.copyWith(gender: newSalStr);
                              final nav = Navigator.of(context);
                              final messenger = ScaffoldMessenger.of(context);
                              await AdminServerpodService().updateEmployee(updatedEmp);
                              nav.pop();
                              if (mounted) {
                                await _loadEmployees();
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text('Salary for ${emp.name} updated to ₹$newSalStr / month!'),
                                    backgroundColor: AdminColors.statusPresent,
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AdminColors.primaryBlue,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            ),
                            child: Text('Save Salary', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _previewRow(String label, String value, {bool isDeduction = false, bool isBold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: isBold ? FontWeight.w700 : FontWeight.w500, color: AdminColors.textDark)),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            color: color ?? (isDeduction ? AdminColors.statusAbsent : AdminColors.textDark),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, String val, String sub, Color accent) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: AdminColors.textMuted, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          Text(val, style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w800, color: accent)),
          const SizedBox(height: 4),
          Text(sub, style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted)),
        ],
      ),
    );
  }

  Widget _col(String text, {required int flex, bool right = false}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: right ? TextAlign.right : TextAlign.left,
        style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: AdminColors.textMuted),
      ),
    );
  }
}
