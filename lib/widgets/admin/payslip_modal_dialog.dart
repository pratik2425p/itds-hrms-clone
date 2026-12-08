import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/theme/admin_colors.dart';
import 'package:clone_app/models/salary_breakdown.dart';
import 'package:clone_app/utils/web_file_downloader.dart';

class PayslipModalDialog extends StatelessWidget {
  final EmployeeRecord employee;
  final String monthYear;

  const PayslipModalDialog({
    super.key,
    required this.employee,
    this.monthYear = 'October 2026',
  });

  @override
  Widget build(BuildContext context) {
    final gross = double.tryParse(employee.gender ?? '') ?? 68000.0;
    final salary = SalaryBreakdown.fromGross(gross);

    String bankName = 'HDFC Bank Ltd';
    String accountNo = '•••• •••• 5678';
    String panNo = 'ABCDE1234F';

    if (employee.bloodGroup != null && employee.bloodGroup!.startsWith('{')) {
      try {
        final data = jsonDecode(employee.bloodGroup!) as Map<String, dynamic>;
        bankName = data['bankName'] ?? bankName;
        accountNo = data['accountNo'] ?? accountNo;
        panNo = data['pan'] ?? panNo;
      } catch (_) {}
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Action Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Text(
                      'OFFICIAL SALARY VOUCHER',
                      style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: AdminColors.primaryBlue),
                    ),
                  ),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          final htmlContent = WebFileDownloader.generatePayslipHtml(
                            employeeName: employee.name,
                            employeeCode: employee.code,
                            designation: employee.role,
                            department: employee.department,
                            location: employee.branchLocation ?? 'Mumbai HQ',
                            joinedOn: employee.joinedOn ?? '24-10-2026',
                            monthYear: monthYear,
                            salary: salary,
                            bankName: bankName,
                            accountNumber: accountNo,
                            panNumber: panNo,
                          );
                          final fileName = 'Payslip_${employee.code}_${monthYear.replaceAll(' ', '_')}.html';
                          WebFileDownloader.downloadString(
                            content: htmlContent,
                            filename: fileName,
                            mimeType: 'text/html;charset=utf-8',
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Payslip for ${employee.name} downloaded ($fileName)!'),
                              backgroundColor: AdminColors.statusPresent,
                            ),
                          );
                        },
                        icon: const Icon(Icons.download_rounded, size: 16, color: Colors.white),
                        label: Text('Download PDF', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminColors.primaryBlue,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20, color: AdminColors.textMuted),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Company Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AdminColors.surfaceLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AdminColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ITD TECHNOLOGIES PVT. LTD.',
                          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: AdminColors.textDark),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Intelligent Technology Development • ITDhrms Enterprise Portal',
                          style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'PAYSLIP: $monthYear',
                          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                        ),
                        Text(
                          'Status: Paid Online',
                          style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AdminColors.statusPresent),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Employee Details Grid
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AdminColors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _infoPair('Employee Name', employee.name),
                        _infoPair('Employee Code', employee.code),
                        _infoPair('Department', employee.department),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _infoPair('Designation', employee.role),
                        _infoPair('Date of Joining', employee.joinedOn ?? '01-Jan-2023'),
                        _infoPair('Location Hub', employee.branchLocation ?? 'Mumbai HQ'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _infoPair('Bank Name', 'HDFC Bank Ltd'),
                        _infoPair('Bank Account', '•••• •••• 5678'),
                        _infoPair('Days Worked', '23 / 31 Days'),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Salary Breakdown (Earnings vs Deductions)
              Table(
                border: TableBorder.all(color: AdminColors.border),
                columnWidths: const {
                  0: FlexColumnWidth(3),
                  1: FlexColumnWidth(2),
                  2: FlexColumnWidth(3),
                  3: FlexColumnWidth(2),
                },
                children: [
                  // Table Header
                  TableRow(
                    decoration: const BoxDecoration(color: Color(0xFFF1F5F9)),
                    children: [
                      _cell('EARNINGS', isHeader: true),
                      _cell('AMOUNT (₹)', isHeader: true, alignRight: true),
                      _cell('DEDUCTIONS', isHeader: true),
                      _cell('AMOUNT (₹)', isHeader: true, alignRight: true),
                    ],
                  ),
                  TableRow(
                    children: [
                      _cell('Basic Salary (50%)'),
                      _cell('₹ ${salary.basic.toStringAsFixed(2)}', alignRight: true),
                      _cell('Provident Fund (PF)'),
                      _cell('₹ ${salary.pf.toStringAsFixed(2)}', alignRight: true),
                    ],
                  ),
                  TableRow(
                    children: [
                      _cell('House Rent Allowance (HRA 25%)'),
                      _cell('₹ ${salary.hra.toStringAsFixed(2)}', alignRight: true),
                      _cell('Professional Tax (PT)'),
                      _cell('₹ ${salary.pt.toStringAsFixed(2)}', alignRight: true),
                    ],
                  ),
                  TableRow(
                    children: [
                      _cell('Special Allowance (25%)'),
                      _cell('₹ ${salary.special.toStringAsFixed(2)}', alignRight: true),
                      _cell('Income Tax (TDS)'),
                      _cell('₹ ${salary.tds.toStringAsFixed(2)}', alignRight: true),
                    ],
                  ),
                  TableRow(
                    children: [
                      _cell('Transport & Other Allowances'),
                      _cell('₹ 0.00', alignRight: true),
                      _cell('Loss of Pay (LOP)'),
                      _cell('₹ 0.00', alignRight: true),
                    ],
                  ),
                  // Subtotal row
                  TableRow(
                    decoration: const BoxDecoration(color: Color(0xFFF8FAFC)),
                    children: [
                      _cell('Gross Earnings', isBold: true),
                      _cell('₹ ${salary.gross.toStringAsFixed(2)}', isBold: true, alignRight: true),
                      _cell('Total Deductions', isBold: true),
                      _cell('₹ ${salary.deductions.toStringAsFixed(2)}', isBold: true, alignRight: true),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Net Take Home Pay Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NET TAKE-HOME PAY',
                          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF065F46)),
                        ),
                        Text(
                          'In Words: ${salary.inWords}',
                          style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF047857), fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                    Text(
                      '₹ ${salary.netPay.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w800, color: const Color(0xFF065F46)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoPair(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500, color: AdminColors.textMuted)),
          const SizedBox(height: 2),
          Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textDark)),
        ],
      ),
    );
  }

  Widget _cell(String text, {bool isHeader = false, bool isBold = false, bool alignRight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Text(
        text,
        textAlign: alignRight ? TextAlign.right : TextAlign.left,
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: isHeader || isBold ? FontWeight.w700 : FontWeight.w500,
          color: isHeader ? AdminColors.textDark : AdminColors.textBody,
        ),
      ),
    );
  }
}
