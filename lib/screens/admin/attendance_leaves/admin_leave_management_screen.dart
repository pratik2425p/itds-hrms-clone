import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/services/admin_serverpod_service.dart';
import 'package:clone_app/theme/admin_colors.dart';

class AdminLeaveManagementScreen extends StatefulWidget {
  const AdminLeaveManagementScreen({super.key});

  @override
  State<AdminLeaveManagementScreen> createState() => _AdminLeaveManagementScreenState();
}

class _AdminLeaveManagementScreenState extends State<AdminLeaveManagementScreen> {
  bool _isLoading = true;
  String _activeTab = 'Pending Approval';
  String _searchQuery = '';
  List<LeaveRecord> _allLeaves = [];
  Map<String, EmployeeRecord> _employeeCache = {};
  List<Map<String, dynamic>> _leavePolicies = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final s = AdminServerpodService();
      final leavesFuture = s.getAllLeaveApplications();
      final empFuture = s.getEmployees();
      final policiesFuture = s.getAnnualLeavePolicies();

      final results = await Future.wait([leavesFuture, empFuture, policiesFuture]);
      final leaves = results[0] as List<LeaveRecord>;
      final employees = results[1] as List<EmployeeRecord>;
      final policies = results[2] as List<Map<String, dynamic>>;

      final cache = <String, EmployeeRecord>{};
      for (final e in employees) {
        cache[e.code] = e;
      }

      if (mounted) {
        setState(() {
          _allLeaves = leaves;
          _employeeCache = cache;
          _leavePolicies = policies;
        });
      }
    } catch (e) {
      debugPrint('Error loading leaves: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _approve(LeaveRecord req) async {
    if (req.id == null) return;
    try {
      await AdminServerpodService().approveLeave(req.id!, comment: 'Approved by HR Operations');
      _loadData();
      if (mounted) {
        final isReg = req.category.toLowerCase().contains('regularization');
        final msg = isReg
            ? 'Attendance Regularization approved! Date ${req.startDate} marked as Present for ${req.employeeCode}.'
            : 'Leave request for ${req.employeeCode} has been approved!';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: AdminColors.statusPresent,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error approving request: $e'), backgroundColor: AdminColors.statusAbsent),
        );
      }
    }
  }

  Future<void> _showRejectDialog(LeaveRecord req) async {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text('Decline Leave Request', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Provide reason for declining this request for ${req.employeeCode}:', style: GoogleFonts.poppins(fontSize: 13)),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                hintText: 'e.g. Critical project milestone delivery',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.statusAbsent),
            onPressed: () async {
              Navigator.of(ctx).pop();
              if (req.id != null) {
                await AdminServerpodService().rejectLeave(
                  req.id!,
                  reasonController.text.trim().isNotEmpty ? reasonController.text.trim() : 'Declined by HR Admin',
                );
                _loadData();
              }
            },
            child: const Text('Confirm Decline', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _showLeavePolicyDialog() async {
    final draftPolicies = _leavePolicies.map((p) => Map<String, dynamic>.from(p)).toList();

    if (draftPolicies.isEmpty) {
      draftPolicies.addAll([
        {'category': 'Casual Leave', 'quota': 12.0, 'description': 'Annual casual and personal leaves', 'isActive': true},
        {'category': 'Sick Leave', 'quota': 7.0, 'description': 'Medical and health recovery leaves', 'isActive': true},
        {'category': 'Earned Leave', 'quota': 15.0, 'description': 'Annual privilege / earned leaves (max 3 applications/year)', 'isActive': true},
        {'category': 'Compensatory Off', 'quota': 3.0, 'description': 'Compensatory leaves for extra shifts or weekend duty', 'isActive': true},
        {'category': 'Leave Without Pay (LWP)', 'quota': 0.0, 'description': 'Unpaid leaves when quota is exhausted', 'isActive': true},
      ]);
    }

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              backgroundColor: Colors.white,
              child: Container(
                width: 720,
                constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AdminColors.primaryBlue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.tune_rounded, color: AdminColors.primaryBlue, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Annual Leave Policy & Quotas Configuration',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AdminColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Admin control: Configure yearly leave allocations and rules for all company employees.',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AdminColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: const Icon(Icons.close_rounded, color: AdminColors.textMuted),
                          splashRadius: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Leave Items List
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: draftPolicies.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = draftPolicies[index];
                          final category = item['category']?.toString() ?? '';
                          final quota = double.tryParse(item['quota']?.toString() ?? '0') ?? 0.0;
                          final desc = item['description']?.toString() ?? '';
                          final isFixedCompanyType = [
                            'casual leave',
                            'sick leave',
                            'earned leave',
                            'compensatory off',
                            'leave without pay (lwp)'
                          ].contains(category.toLowerCase());

                          IconData iconData = Icons.beach_access_rounded;
                          Color iconColor = AdminColors.primaryBlue;
                          final catLower = category.toLowerCase();
                          if (catLower.contains('sick') || catLower.contains('medical')) {
                            iconData = Icons.local_hospital_rounded;
                            iconColor = AdminColors.statusPresent;
                          } else if (catLower.contains('earned') || catLower.contains('privilege')) {
                            iconData = Icons.stars_rounded;
                            iconColor = const Color(0xFFD97706);
                          } else if (catLower.contains('compensatory') || catLower.contains('comp')) {
                            iconData = Icons.swap_horiz_rounded;
                            iconColor = const Color(0xFF7C3AED);
                          } else if (catLower.contains('without pay') || catLower.contains('lwp')) {
                            iconData = Icons.money_off_rounded;
                            iconColor = AdminColors.statusAbsent;
                          }

                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AdminColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: iconColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(iconData, color: iconColor, size: 20),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        category,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AdminColors.textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        desc.isNotEmpty ? desc : 'Yearly leave allocation',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: AdminColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),

                                // Numeric Stepper & Quota Input
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AdminColors.border),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove_rounded, size: 16),
                                        onPressed: quota > 0
                                            ? () {
                                                setDialogState(() {
                                                  item['quota'] = (quota - 1.0).clamp(0.0, 365.0);
                                                });
                                              }
                                            : null,
                                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                        padding: EdgeInsets.zero,
                                        splashRadius: 16,
                                      ),
                                      Container(
                                        width: 50,
                                        alignment: Alignment.center,
                                        child: Text(
                                          quota.toStringAsFixed(quota.truncateToDouble() == quota ? 0 : 1),
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AdminColors.textDark,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.add_rounded, size: 16),
                                        onPressed: () {
                                          setDialogState(() {
                                            item['quota'] = (quota + 1.0).clamp(0.0, 365.0);
                                          });
                                        },
                                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                        padding: EdgeInsets.zero,
                                        splashRadius: 16,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'days / yr',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AdminColors.textMuted,
                                  ),
                                ),

                                if (!isFixedCompanyType) ...[
                                  const SizedBox(width: 10),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, color: AdminColors.statusAbsent, size: 20),
                                    tooltip: 'Delete custom type',
                                    onPressed: () {
                                      setDialogState(() {
                                        draftPolicies.removeAt(index);
                                      });
                                    },
                                    splashRadius: 18,
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Add custom leave type button
                    OutlinedButton.icon(
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(
                        'Add Custom Leave Category',
                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AdminColors.primaryBlue,
                        side: const BorderSide(color: AdminColors.primaryBlue),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () async {
                        final nameCtrl = TextEditingController();
                        final quotaCtrl = TextEditingController(text: '5');
                        final descCtrl = TextEditingController();
                        final added = await showDialog<bool>(
                          context: context,
                          builder: (subCtx) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            title: Text('Add Leave Category', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextField(
                                  controller: nameCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Category Name (e.g. Maternity Leave, Bereavement)',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: quotaCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Annual Days Quota',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: descCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Description / Purpose',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(onPressed: () => Navigator.of(subCtx).pop(false), child: const Text('Cancel')),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AdminColors.primaryBlue),
                                onPressed: () {
                                  if (nameCtrl.text.trim().isNotEmpty) {
                                    Navigator.of(subCtx).pop(true);
                                  }
                                },
                                child: const Text('Add', style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        );

                        if (added == true && nameCtrl.text.trim().isNotEmpty) {
                          setDialogState(() {
                            draftPolicies.add({
                              'category': nameCtrl.text.trim(),
                              'quota': double.tryParse(quotaCtrl.text.trim()) ?? 5.0,
                              'description': descCtrl.text.trim().isNotEmpty ? descCtrl.text.trim() : 'Company leave policy',
                              'isActive': true,
                              'updatedBy': 'Admin',
                            });
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 20),

                    // Action buttons
                    Row(
                      children: [
                        TextButton.icon(
                          icon: const Icon(Icons.restore_rounded, size: 16),
                          label: Text(
                            'Restore Standard Defaults',
                            style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted),
                          ),
                          onPressed: () {
                            setDialogState(() {
                              draftPolicies.clear();
                              draftPolicies.addAll([
                                {'category': 'Casual Leave', 'quota': 12.0, 'description': 'Annual casual and personal leaves', 'isActive': true},
                                {'category': 'Sick Leave', 'quota': 7.0, 'description': 'Medical and health recovery leaves', 'isActive': true},
                                {'category': 'Earned Leave', 'quota': 15.0, 'description': 'Annual privilege / earned leaves (max 3 applications/year)', 'isActive': true},
                                {'category': 'Compensatory Off', 'quota': 3.0, 'description': 'Compensatory leaves for extra shifts or weekend duty', 'isActive': true},
                                {'category': 'Leave Without Pay (LWP)', 'quota': 0.0, 'description': 'Unpaid leaves when quota is exhausted', 'isActive': true},
                              ]);
                            });
                          },
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: Text('Cancel', style: GoogleFonts.poppins(color: AdminColors.textMuted)),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                          label: Text(
                            'Save & Apply Quotas',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AdminColors.primaryBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            elevation: 0,
                          ),
                          onPressed: () async {
                            Navigator.of(ctx).pop();
                            try {
                              final res = await AdminServerpodService().updateAnnualLeavePolicies(draftPolicies);
                              if (res['success'] == true) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(res['message'] ?? 'Leave policy quotas updated successfully!'),
                                      backgroundColor: AdminColors.statusPresent,
                                    ),
                                  );
                                  _loadData();
                                }
                              } else {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(res['message'] ?? 'Failed to update leave policy.'),
                                      backgroundColor: AdminColors.statusAbsent,
                                    ),
                                  );
                                }
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Error saving leave policy: $e'),
                                    backgroundColor: AdminColors.statusAbsent,
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _allLeaves.where((l) => l.status.toLowerCase().contains('pending')).length;
    final approvedCount = _allLeaves.where((l) => l.status.toLowerCase().contains('approved')).length;
    final rejectedCount = _allLeaves.where((l) => l.status.toLowerCase().contains('rejected')).length;

    final filtered = _allLeaves.where((l) {
      final s = l.status.toLowerCase();
      if (_activeTab == 'Pending Approval' && !s.contains('pending')) return false;
      if (_activeTab == 'Approved' && !s.contains('approved')) return false;
      if (_activeTab == 'Rejected' && !s.contains('rejected')) return false;
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final codeMatches = l.employeeCode.toLowerCase().contains(query);
        final emp = _employeeCache[l.employeeCode];
        final nameMatches = emp?.name.toLowerCase().contains(query) ?? false;
        final catMatches = l.category.toLowerCase().contains(query);
        return codeMatches || nameMatches || catMatches;
      }
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Annual Leave Policy & Quotas Overview Card
          Container(
            margin: const EdgeInsets.only(bottom: 24),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AdminColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AdminColors.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.calendar_month_rounded, color: AdminColors.primaryBlue, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Annual Leave Policy (Admin Configured)',
                            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AdminColors.statusPresent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Active Policy',
                              style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: AdminColors.statusPresent),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        children: (_leavePolicies.isNotEmpty
                                ? _leavePolicies
                                : [
                                    {'category': 'Casual Leave', 'quota': 12.0},
                                    {'category': 'Sick Leave', 'quota': 7.0},
                                    {'category': 'Earned Leave', 'quota': 15.0},
                                    {'category': 'Compensatory Off', 'quota': 3.0},
                                    {'category': 'Leave Without Pay (LWP)', 'quota': 0.0},
                                  ])
                            .map((p) {
                          final cat = p['category'] ?? '';
                          final quota = p['quota'] ?? 0;
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AdminColors.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$cat: ',
                                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AdminColors.textMuted),
                                ),
                                Text(
                                  '$quota days/yr',
                                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: AdminColors.primaryBlue),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.tune_rounded, size: 16),
                  label: Text('Configure Quotas', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  onPressed: _showLeavePolicyDialog,
                ),
              ],
            ),
          ),

          // Filter Tabs Bar
          Row(
            children: [
              _buildTab('Pending Approval', pendingCount, AdminColors.accentOrange),
              const SizedBox(width: 12),
              _buildTab('Approved', approvedCount, AdminColors.statusPresent),
              const SizedBox(width: 12),
              _buildTab('Rejected', rejectedCount, AdminColors.statusAbsent),
              const SizedBox(width: 12),
              _buildTab('All', _allLeaves.length, AdminColors.navyPrimary),

              const Spacer(),

              // Search Box
              SizedBox(
                width: 300,
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: GoogleFonts.poppins(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Search by employee or code...',
                    prefixIcon: const Icon(Icons.search, size: 18, color: AdminColors.textMuted),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AdminColors.border)),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Leave Cards / Table
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator(color: AdminColors.primaryBlue)),
            )
          else if (filtered.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(48),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AdminColors.border),
              ),
              child: Center(
                child: Column(
                  children: [
                    const Icon(Icons.beach_access_rounded, size: 48, color: AdminColors.textLight),
                    const SizedBox(height: 12),
                    Text(
                      'No $_activeTab leave applications found.',
                      style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (ctx, i) {
                final req = filtered[i];
                final emp = _employeeCache[req.employeeCode];
                final isPending = req.status.toLowerCase().contains('pending');
                final isReg = req.category.toLowerCase().contains('regularization');

                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isReg
                          ? (isPending ? const Color(0xFFF59E0B) : const Color(0xFFFDE68A))
                          : (isPending ? const Color(0xFFFDBA74) : AdminColors.border),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Avatar
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: isReg ? const Color(0xFFB45309) : AdminColors.navySidebar,
                        child: Text(
                          emp?.initials ?? (req.employeeCode.isNotEmpty ? req.employeeCode.substring(0, 2) : 'EM'),
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Employee & Category
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              emp?.name ?? 'Employee ${req.employeeCode}',
                              style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${req.employeeCode} • ${emp?.department ?? 'General'}',
                              style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted),
                            ),
                          ],
                        ),
                      ),

                      // Category Pill
                      Expanded(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isReg ? const Color(0xFFFEF3C7) : const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: isReg ? const Color(0xFFFDE68A) : const Color(0xFFBFDBFE),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isReg) ...[
                                  const Icon(Icons.alarm_on_rounded, size: 13, color: Color(0xFFB45309)),
                                  const SizedBox(width: 4),
                                ],
                                Flexible(
                                  child: Text(
                                    req.category,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isReg ? const Color(0xFFB45309) : AdminColors.primaryBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Dates & Duration
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isReg && req.startDate == req.endDate ? req.startDate : '${req.startDate} to ${req.endDate}',
                              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isReg ? 'Missing Punch Regularization' : '${req.totalDays} Total Days',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: isReg ? const Color(0xFFB45309) : AdminColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Reason
                      Expanded(
                        flex: 3,
                        child: Text(
                          req.reason ?? 'No reason stated',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textBody, fontStyle: FontStyle.italic),
                        ),
                      ),

                      // Status & Actions
                      Expanded(
                        flex: 3,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: req.status.toLowerCase().contains('approved')
                                      ? AdminColors.statusPresentBg
                                      : (req.status.toLowerCase().contains('rejected')
                                          ? AdminColors.statusAbsentBg
                                          : (req.status.toLowerCase().contains('level 1')
                                              ? const Color(0xFFFEF3C7)
                                              : const Color(0xFFEFF6FF))),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: req.status.toLowerCase().contains('approved')
                                        ? const Color(0xFFA7F3D0)
                                        : (req.status.toLowerCase().contains('rejected')
                                            ? const Color(0xFFFECACA)
                                            : (req.status.toLowerCase().contains('level 1')
                                                ? const Color(0xFFFDE68A)
                                                : const Color(0xFFBFDBFE))),
                                  ),
                                ),
                                child: Text(
                                  req.status,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: req.status.toLowerCase().contains('approved')
                                        ? AdminColors.statusPresent
                                        : (req.status.toLowerCase().contains('rejected')
                                            ? AdminColors.statusAbsent
                                            : (req.status.toLowerCase().contains('level 1')
                                                ? const Color(0xFFB45309)
                                                : const Color(0xFF1D4ED8))),
                                  ),
                                ),
                              ),
                              if (isPending) ...[
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () => _showRejectDialog(req),
                                      icon: const Icon(Icons.close, size: 14),
                                      label: Text('Decline', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AdminColors.statusAbsent,
                                        side: const BorderSide(color: Color(0xFFFECACA)),
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton.icon(
                                      onPressed: () => _approve(req),
                                      icon: const Icon(Icons.check, size: 14, color: Colors.white),
                                      label: Text(
                                        req.status.toLowerCase().contains('level 1')
                                            ? 'Approve (L1)'
                                            : (req.status.toLowerCase().contains('level 2')
                                                ? 'Approve (L2)'
                                                : 'Approve'),
                                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AdminColors.statusPresent,
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildTab(String title, int count, Color accent) {
    final isSelected = _activeTab == title;

    return InkWell(
      onTap: () => setState(() => _activeTab = title),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? accent : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? accent : AdminColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : AdminColors.textDark,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withValues(alpha: 0.25) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count.toString(),
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AdminColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
