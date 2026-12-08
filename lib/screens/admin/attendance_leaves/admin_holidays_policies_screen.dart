import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/services/admin_serverpod_service.dart';
import 'package:clone_app/theme/admin_colors.dart';
import 'package:clone_app/models/company_policy.dart';

class AdminHolidaysPoliciesScreen extends StatefulWidget {
  const AdminHolidaysPoliciesScreen({super.key});

  @override
  State<AdminHolidaysPoliciesScreen> createState() => _AdminHolidaysPoliciesScreenState();
}

class _AdminHolidaysPoliciesScreenState extends State<AdminHolidaysPoliciesScreen> {
  bool _isLoading = true;
  List<HolidayEntry> _holidays = [];
  List<CompanyPolicy> _policies = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final s = AdminServerpodService();
      final results = await Future.wait([
        s.getHolidays(),
        s.getPolicies(),
      ]);

      if (mounted) {
        setState(() {
          _holidays = results[0] as List<HolidayEntry>;
          _policies = results[1] as List<CompanyPolicy>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load holidays & policies: $e';
          _isLoading = false;
        });
      }
    }
  }

  // ==================== HOLIDAY ACTIONS ====================

  void _showAddHolidayDialog() {
    final nameController = TextEditingController();
    DateTime selectedDate = DateTime(2026, 1, 1);
    String selectedType = 'National Holiday';

    final holidayTypes = [
      'National Holiday',
      'Festival Holiday',
      'State Holiday',
      'Restricted Holiday',
      'Optional Holiday',
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final dateStr = DateFormat('dd-MMM-yyyy').format(selectedDate);
          final dayStr = DateFormat('EEEE').format(selectedDate);

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            title: Row(
              children: [
                const Icon(Icons.celebration_rounded, color: AdminColors.accentOrange, size: 22),
                const SizedBox(width: 8),
                Text('Add Company Holiday', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18)),
              ],
            ),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('HOLIDAY NAME', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: AdminColors.textMuted)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameController,
                      style: GoogleFonts.poppins(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'e.g. Gudi Padwa / Ramzan Eid',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text('DATE', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: AdminColors.textMuted)),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2025, 1, 1),
                          lastDate: DateTime(2028, 12, 31),
                        );
                        if (picked != null) {
                          setDialogState(() => selectedDate = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AdminColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_month, size: 18, color: AdminColors.primaryBlue),
                            const SizedBox(width: 10),
                            Text('$dateStr ($dayStr)', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                            const Spacer(),
                            const Icon(Icons.arrow_drop_down, color: AdminColors.textMuted),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text('HOLIDAY CATEGORY', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: AdminColors.textMuted)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AdminColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedType,
                          isExpanded: true,
                          style: GoogleFonts.poppins(fontSize: 13, color: AdminColors.textDark, fontWeight: FontWeight.w500),
                          items: holidayTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                          onChanged: (val) {
                            if (val != null) setDialogState(() => selectedType = val);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text('Cancel', style: GoogleFonts.poppins(color: AdminColors.textMuted)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.navySidebar,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () async {
                  final name = nameController.text.trim();
                  if (name.isEmpty) return;

                  Navigator.of(ctx).pop();
                  final newHoliday = HolidayEntry(
                    name: name,
                    date: dateStr,
                    day: dayStr,
                    type: selectedType,
                  );

                  try {
                    await AdminServerpodService().addHoliday(newHoliday);
                    _loadData();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Holiday "$name" added successfully! Visible to all employees.'),
                          backgroundColor: AdminColors.statusPresent,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error adding holiday: $e'), backgroundColor: AdminColors.statusAbsent),
                      );
                    }
                  }
                },
                child: const Text('Add Holiday', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDeleteHoliday(HolidayEntry h) {
    if (h.id == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Holiday'),
        content: Text('Are you sure you want to remove "${h.name}" (${h.date}) from official company holidays?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.statusAbsent),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await AdminServerpodService().deleteHoliday(h.id!);
              _loadData();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Holiday "${h.name}" deleted.'), backgroundColor: AdminColors.statusAbsent),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ==================== POLICY ACTIONS ====================

  void _showPolicyDialog([CompanyPolicy? existing]) {
    final titleController = TextEditingController(text: existing?.title ?? '');
    final versionController = TextEditingController(text: existing?.version ?? 'v2.0 (Effective Oct 2026)');
    final summaryController = TextEditingController(text: existing?.summary ?? '');
    final contentController = TextEditingController(text: existing?.content ?? '');
    String selectedCategory = existing?.category ?? 'Attendance & Working Hours';

    final categories = [
      'Attendance & Working Hours',
      'Leave & Time Off',
      'IT & Cyber Security',
      'HR & Culture',
      'Travel & Finance',
      'Compliance & Safety',
      'General Logistics Operations',
    ];

    if (!categories.contains(selectedCategory)) {
      categories.add(selectedCategory);
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final isEdit = existing != null;

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            title: Row(
              children: [
                Icon(isEdit ? Icons.edit_note_rounded : Icons.add_moderator_rounded, color: AdminColors.primaryBlue, size: 24),
                const SizedBox(width: 8),
                Text(
                  isEdit ? 'Edit Corporate Policy' : 'Publish New Corporate Policy',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18),
                ),
              ],
            ),
            content: SizedBox(
              width: 540,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('POLICY TITLE', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: AdminColors.textMuted)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: titleController,
                      style: GoogleFonts.poppins(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'e.g. Work From Home & Hybrid Schedule Policy',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('CATEGORY', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: AdminColors.textMuted)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AdminColors.border),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: selectedCategory,
                                    isExpanded: true,
                                    style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textDark, fontWeight: FontWeight.w500),
                                    items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                                    onChanged: (val) {
                                      if (val != null) setDialogState(() => selectedCategory = val);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('VERSION / EFFECTIVE', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: AdminColors.textMuted)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: versionController,
                                style: GoogleFonts.poppins(fontSize: 12),
                                decoration: InputDecoration(
                                  hintText: 'v2.0 (Oct 2026)',
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    Text('SUMMARY', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: AdminColors.textMuted)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: summaryController,
                      maxLines: 2,
                      style: GoogleFonts.poppins(fontSize: 12),
                      decoration: InputDecoration(
                        hintText: 'Short 1-2 sentence overview of the policy scope and requirements.',
                        contentPadding: const EdgeInsets.all(12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 14),

                    Text('DETAILED GUIDELINES / BULLET POINTS', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: AdminColors.textMuted)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: contentController,
                      maxLines: 5,
                      style: GoogleFonts.poppins(fontSize: 12),
                      decoration: InputDecoration(
                        hintText: '• Rule 1: Working hours mandate...\n• Rule 2: Minimum threshold...\n• Rule 3: Grace period...',
                        contentPadding: const EdgeInsets.all(12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text('Cancel', style: GoogleFonts.poppins(color: AdminColors.textMuted)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.navySidebar,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () async {
                  final title = titleController.text.trim();
                  if (title.isEmpty) return;

                  final policy = CompanyPolicy(
                    id: existing?.id ?? 0,
                    title: title,
                    category: selectedCategory,
                    version: versionController.text.trim().isNotEmpty ? versionController.text.trim() : 'v1.0',
                    summary: summaryController.text.trim(),
                    content: contentController.text.trim(),
                    updatedAt: DateFormat('dd-MMM-yyyy').format(DateTime.now()),
                    updatedBy: 'ITDhrms HR Operations',
                  );

                  Navigator.of(ctx).pop();
                  try {
                    await AdminServerpodService().savePolicy(policy);
                    _loadData();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Policy "$title" saved successfully! Visible across employee portals.'),
                          backgroundColor: AdminColors.statusPresent,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error saving policy: $e'), backgroundColor: AdminColors.statusAbsent),
                      );
                    }
                  }
                },
                child: Text(isEdit ? 'Save Changes' : 'Publish Policy', style: const TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDeletePolicy(CompanyPolicy p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Policy'),
        content: Text('Are you sure you want to remove policy "${p.title}"? Employees will no longer see this policy in their portal.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.statusAbsent),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await AdminServerpodService().deletePolicy(p.id);
              _loadData();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Policy "${p.title}" deleted.'), backgroundColor: AdminColors.statusAbsent),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ==================== BUILD UI ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Overview Banner
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AdminColors.navySidebar, Color(0xFF1E3A8A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.policy_rounded, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Company Holidays & Corporate HR Policies 2026',
                          style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Statutory policies and declared holidays configured here instantly reflect across all employee portals.',
                          style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFFCBD5E1)),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _loadData,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Refresh'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AdminColors.navySidebar,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Two Column Layout: Left = Official Holidays List, Right = Policies & Rules
            LayoutBuilder(
              builder: (context, constraints) {
                final isStacked = constraints.maxWidth < 1050;
                final leftColumn = Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AdminColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 10,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.event_available_rounded, color: AdminColors.primaryBlue, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Annual Holiday Calendar (2026)',
                                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFBFDBFE)),
                                  ),
                                  child: Text(
                                    '${_holidays.length} Declared Holidays',
                                    style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AdminColors.primaryBlue),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton.icon(
                                  onPressed: _showAddHolidayDialog,
                                  icon: const Icon(Icons.add, size: 14, color: Colors.white),
                                  label: Text('+ Add Holiday', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AdminColors.navySidebar,
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(height: 1, color: AdminColors.border),
                        const SizedBox(height: 12),

                        if (_isLoading)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(40),
                              child: CircularProgressIndicator(strokeWidth: 2.5),
                            ),
                          )
                        else if (_errorMessage != null)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                children: [
                                  const Icon(Icons.error_outline_rounded, color: AdminColors.statusAbsent, size: 36),
                                  const SizedBox(height: 12),
                                  Text(_errorMessage!, style: GoogleFonts.poppins(color: AdminColors.textMuted)),
                                  const SizedBox(height: 12),
                                  TextButton(onPressed: _loadData, child: const Text('Try Again')),
                                ],
                              ),
                            ),
                          )
                        else if (_holidays.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(32),
                            child: Center(
                              child: Text('No holidays listed. Click "+ Add Holiday" above.', style: GoogleFonts.poppins(color: AdminColors.textMuted)),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _holidays.length,
                            separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                            itemBuilder: (context, index) {
                              final h = _holidays[index];
                              final isNational = h.type.toLowerCase().contains('national') || h.type.toLowerCase().contains('gazetted');

                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                child: Row(
                                  children: [
                                    // Date Box
                                    Container(
                                      width: 68,
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      decoration: BoxDecoration(
                                        color: isNational ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isNational ? const Color(0xFFFDE68A) : const Color(0xFFE2E8F0),
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            h.day.toUpperCase(),
                                            style: GoogleFonts.poppins(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                              color: isNational ? const Color(0xFFB45309) : AdminColors.textMuted,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            h.date.split('-').first,
                                            style: GoogleFonts.poppins(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w800,
                                              color: isNational ? const Color(0xFF92400E) : AdminColors.navySidebar,
                                            ),
                                          ),
                                          Text(
                                            h.date.contains('-') && h.date.split('-').length > 1 ? h.date.split('-')[1] : '',
                                            style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: AdminColors.textMuted),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    // Name & Full date
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            h.name,
                                            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${h.date} (${h.day})',
                                            style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Holiday Type Badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isNational ? const Color(0xFFECFDF5) : const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: isNational ? const Color(0xFFA7F3D0) : const Color(0xFFE2E8F0),
                                        ),
                                      ),
                                      child: Text(
                                        h.type,
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: isNational ? AdminColors.statusPresent : AdminColors.textMuted,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Delete Action
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, size: 18, color: AdminColors.textLight),
                                      hoverColor: const Color(0xFFFEE2E2),
                                      tooltip: 'Remove Holiday',
                                      onPressed: () => _confirmDeleteHoliday(h),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  );

                final rightColumn = Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AdminColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 10,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.menu_book_rounded, color: AdminColors.primaryBlue, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Corporate Policies',
                                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF3C7),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFFDE68A)),
                                  ),
                                  child: Text(
                                    '${_policies.length} Active Policies',
                                    style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFFB45309)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton.icon(
                                  onPressed: () => _showPolicyDialog(),
                                  icon: const Icon(Icons.add, size: 14, color: Colors.white),
                                  label: Text('+ Add Policy', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AdminColors.primaryBlue,
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(height: 1, color: AdminColors.border),
                        const SizedBox(height: 12),

                        if (_policies.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(32),
                            child: Center(
                              child: Text('No policies published yet. Click "+ Add Policy" to publish.', style: GoogleFonts.poppins(color: AdminColors.textMuted)),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _policies.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 16),
                            itemBuilder: (context, index) {
                              final p = _policies[index];

                              return Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AdminColors.border),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Top Row: Category + Version + Actions
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Wrap(
                                            crossAxisAlignment: WrapCrossAlignment.center,
                                            spacing: 8,
                                            runSpacing: 4,
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFEFF6FF),
                                                  borderRadius: BorderRadius.circular(4),
                                                  border: Border.all(color: const Color(0xFFBFDBFE)),
                                                ),
                                                child: Text(
                                                  p.category,
                                                  style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w700, color: AdminColors.primaryBlue),
                                                ),
                                              ),
                                              Text(p.version, style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted)),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined, size: 16, color: AdminColors.primaryBlue),
                                          tooltip: 'Edit Policy',
                                          constraints: const BoxConstraints(),
                                          padding: const EdgeInsets.all(4),
                                          onPressed: () => _showPolicyDialog(p),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, size: 16, color: AdminColors.statusAbsent),
                                          tooltip: 'Delete Policy',
                                          constraints: const BoxConstraints(),
                                          padding: const EdgeInsets.all(4),
                                          onPressed: () => _confirmDeletePolicy(p),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),

                                    // Title
                                    Text(
                                      p.title,
                                      style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                                    ),
                                    const SizedBox(height: 4),

                                    // Summary
                                    if (p.summary.isNotEmpty) ...[
                                      Text(
                                        p.summary,
                                        style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textBody, fontStyle: FontStyle.italic),
                                      ),
                                      const SizedBox(height: 10),
                                    ],

                                    // Content rules
                                    if (p.content.isNotEmpty)
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: const Color(0xFFE2E8F0)),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: p.content
                                              .replaceAll(r'\n', '\n')
                                              .split('\n')
                                              .map((l) => l.trim())
                                              .where((l) => l.isNotEmpty)
                                              .map((line) {
                                            final cleanLine = line.replaceFirst(RegExp(r'^[•\-\*]\s*'), '');
                                            return Padding(
                                              padding: const EdgeInsets.only(bottom: 6),
                                              child: Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Padding(
                                                    padding: EdgeInsets.only(top: 5),
                                                    child: Icon(Icons.circle, size: 5, color: AdminColors.primaryBlue),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      cleanLine,
                                                      style: GoogleFonts.poppins(
                                                        fontSize: 12,
                                                        height: 1.45,
                                                        color: const Color(0xFF334155),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),

                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.verified_outlined, size: 12, color: AdminColors.statusPresent),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Authorized by ${p.updatedBy}',
                                          style: GoogleFonts.poppins(fontSize: 10, color: AdminColors.textMuted),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  );

                if (isStacked) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      leftColumn,
                      const SizedBox(height: 24),
                      rightColumn,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: leftColumn),
                    const SizedBox(width: 24),
                    Expanded(flex: 3, child: rightColumn),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
