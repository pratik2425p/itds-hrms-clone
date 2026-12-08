import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/theme/admin_colors.dart';
import 'package:clone_app/services/admin_serverpod_service.dart';

class ManualPunchDialog extends StatefulWidget {
  final EmployeeRecord employee;
  final String dateStr;
  final VoidCallback onUpdated;

  const ManualPunchDialog({
    super.key,
    required this.employee,
    required this.dateStr,
    required this.onUpdated,
  });

  @override
  State<ManualPunchDialog> createState() => _ManualPunchDialogState();
}

class _ManualPunchDialogState extends State<ManualPunchDialog> {
  String _selectedStatus = 'Present';
  final _inTimeController = TextEditingController(text: '10:00 AM');
  final _outTimeController = TextEditingController(text: '07:00 PM');
  final _reasonController = TextEditingController(text: 'Manual regularization approved by HR');
  bool _isSaving = false;

  @override
  void dispose() {
    _inTimeController.dispose();
    _outTimeController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _saveAttendance() async {
    setState(() => _isSaving = true);
    try {
      final s = AdminServerpodService();
      if (_selectedStatus == 'Present') {
        await s.markCheckIn(
          employeeCode: widget.employee.code,
          inTime: _inTimeController.text.trim(),
          dateStr: widget.dateStr,
        );
        await s.markCheckOut(
          employeeCode: widget.employee.code,
          outTime: _outTimeController.text.trim(),
          dateStr: widget.dateStr,
          workingHours: '09:00',
        );
      }
      widget.onUpdated();
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Attendance updated for ${widget.employee.name} (${widget.employee.code})!'),
            backgroundColor: AdminColors.statusPresent,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating punch: $e'), backgroundColor: AdminColors.statusAbsent),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
              // Header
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
                        child: const Icon(Icons.edit_calendar_rounded, size: 20, color: AdminColors.primaryBlue),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Manual Attendance Override',
                            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                          ),
                          Text(
                            'Date: ${widget.dateStr}',
                            style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, size: 20, color: AdminColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(height: 1, color: AdminColors.border),
              const SizedBox(height: 18),

              // Employee Info Banner
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AdminColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AdminColors.border),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AdminColors.navySidebar,
                      child: Text(
                        widget.employee.initials,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.employee.name,
                            style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                          ),
                          Text(
                            '${widget.employee.code} • ${widget.employee.department} • ${widget.employee.role}',
                            style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Status Dropdown
              Text('Attendance Status', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textDark)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AdminColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedStatus,
                    isExpanded: true,
                    items: ['Present', 'Absent', 'On Leave', 'Weekly Off', 'Half Day']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s, style: GoogleFonts.poppins(fontSize: 13))))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedStatus = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              if (_selectedStatus == 'Present' || _selectedStatus == 'Half Day') ...[
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('In Time', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textDark)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _inTimeController,
                            style: GoogleFonts.poppins(fontSize: 13),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AdminColors.border)),
                              suffixIcon: const Icon(Icons.access_time, size: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Out Time', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textDark)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _outTimeController,
                            style: GoogleFonts.poppins(fontSize: 13),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AdminColors.border)),
                              suffixIcon: const Icon(Icons.access_time, size: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],

              // HR Reason / Note
              Text('Reason / Justification Note', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textDark)),
              const SizedBox(height: 6),
              TextField(
                controller: _reasonController,
                style: GoogleFonts.poppins(fontSize: 13),
                maxLines: 2,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AdminColors.border)),
                  hintText: 'e.g. Client visit, missed punch regularization',
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminColors.textMuted,
                      side: const BorderSide(color: AdminColors.border),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                    child: Text('Cancel', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _saveAttendance,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminColors.primaryBlue,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: _isSaving
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text('Save Override', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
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
