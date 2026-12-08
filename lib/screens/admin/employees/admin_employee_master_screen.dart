import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/models/hrms_models.dart';
import 'package:clone_app/models/org_hierarchy.dart';
import 'package:clone_app/services/admin_serverpod_service.dart';
import 'package:clone_app/theme/admin_colors.dart';
import 'package:clone_app/widgets/admin/admin_add_employee_dialog.dart';

class AdminEmployeeMasterScreen extends StatefulWidget {
  const AdminEmployeeMasterScreen({super.key});

  @override
  State<AdminEmployeeMasterScreen> createState() => _AdminEmployeeMasterScreenState();
}

class _AdminEmployeeMasterScreenState extends State<AdminEmployeeMasterScreen> {
  bool _isLoading = true;
  List<EmployeeRecord> _employees = [];
  String _searchQuery = '';
  String _selectedDept = 'All';
  bool _isHierarchyView = true; // Default view is Company Hierarchy
  Employee? _selectedEmployee;

  final List<String> _departments = [
    'All',
    'Engineering',
    'Logistics',
    'Human Resources',
    'Quality Assurance',
    'Design',
    'Operations',
  ];

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    setState(() => _isLoading = true);
    try {
      final list = await AdminServerpodService().getEmployees();
      if (mounted) {
        setState(() {
          _employees = list;
          if (_selectedEmployee == null && _employees.isNotEmpty) {
            _selectedEmployee = _recordToEmployee(_employees.first);
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading employee master: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Employee _recordToEmployee(EmployeeRecord rec) {
    final colors = [
      AdminColors.primaryBlue,
      const Color(0xFF6366F1),
      const Color(0xFF0284C7),
      const Color(0xFF10B981),
      const Color(0xFFEC4899),
      const Color(0xFF8B5CF6),
      const Color(0xFFF59E0B),
      const Color(0xFF14B8A6),
    ];
    final hash = rec.code.hashCode.abs();
    final avatarColor = colors[hash % colors.length];

    String? mgrCode;
    final rawLoc = rec.branchLocation ?? '';
    if (rawLoc.contains('|manager:')) {
      final parts = rawLoc.split('|manager:');
      mgrCode = parts.length > 1 && parts[1].trim().isNotEmpty ? parts[1].trim() : null;
    }

    return Employee(
      id: rec.id?.toString() ?? rec.code,
      code: rec.code,
      name: rec.name,
      initials: rec.initials.isNotEmpty ? rec.initials : (rec.name.isNotEmpty ? rec.name[0] : 'E'),
      avatarColor: avatarColor,
      role: rec.role,
      department: rec.department,
      joinedOn: rec.joinedOn ?? '01-Jan-2026',
      mobile: rec.mobile ?? '+91 98000 00000',
      branchLocation: rec.branchLocation ?? 'Mumbai HQ',
      reportingManagerCode: mgrCode,
      email: rec.email,
      position: rec.position,
    );
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (_) => AdminAddEmployeeDialog(onEmployeeAdded: _loadEmployees),
    );
  }

  List<Employee> get _filteredEmployees {
    return _employees.where((e) {
      final matchesDept = _selectedDept == 'All' || e.department.toLowerCase() == _selectedDept.toLowerCase();
      if (_searchQuery.isEmpty) return matchesDept;
      final q = _searchQuery.toLowerCase();
      final matchesQuery = e.name.toLowerCase().contains(q) ||
          e.code.toLowerCase().contains(q) ||
          e.email.toLowerCase().contains(q) ||
          e.role.toLowerCase().contains(q);
      return matchesDept && matchesQuery;
    }).map(_recordToEmployee).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredEmployees;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Action Header with View Switcher
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Workforce Master Directory',
                        style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AdminColors.primaryBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_employees.length} Staff Members',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AdminColors.primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Company organization hierarchy, reporting chains, and personnel records',
                    style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted),
                  ),
                ],
              ),
              const Spacer(),

              // View Switcher (Hierarchy vs Grid)
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AdminColors.border),
                ),
                child: Row(
                  children: [
                    _buildViewToggleButton(
                      title: 'Org Hierarchy',
                      icon: Icons.account_tree_rounded,
                      isActive: _isHierarchyView,
                      onTap: () => setState(() => _isHierarchyView = true),
                    ),
                    _buildViewToggleButton(
                      title: 'Workforce Grid',
                      icon: Icons.grid_view_rounded,
                      isActive: !_isHierarchyView,
                      onTap: () => setState(() => _isHierarchyView = false),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),

              ElevatedButton.icon(
                onPressed: _showAddDialog,
                icon: const Icon(Icons.person_add_rounded, size: 16, color: Colors.white),
                label: Text('Onboard Employee', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.primaryBlue,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Filters Bar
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
                  flex: 5,
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search by employee name, code, role, or email...',
                      prefixIcon: const Icon(Icons.search, size: 18, color: AdminColors.textMuted),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AdminColors.border)),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 3,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AdminColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedDept,
                        isExpanded: true,
                        items: _departments.map((d) => DropdownMenuItem(value: d, child: Text('Dept: $d', style: GoogleFonts.poppins(fontSize: 13)))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedDept = v);
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.refresh, size: 20, color: AdminColors.textMuted),
                  tooltip: 'Refresh',
                  onPressed: _loadEmployees,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Main View Content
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
                child: Text('No employees found matching criteria.', style: GoogleFonts.poppins(fontSize: 14, color: AdminColors.textMuted)),
              ),
            )
          else if (_isHierarchyView)
            _buildHierarchyView(filtered)
          else
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: filtered.map((emp) => _buildEmployeeCard(emp)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildViewToggleButton({
    required String title,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AdminColors.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 15,
              color: isActive ? Colors.white : AdminColors.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? Colors.white : AdminColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // ORG HIERARCHY TREE
  // -------------------------------------------------------------
  Widget _buildHierarchyView(List<Employee> employees) {
    final nodes = OrgHierarchyBuilder.buildHierarchy(employees);
    final deptGroups = OrgHierarchyBuilder.groupByDepartment(nodes);
    final executives = nodes.where((n) => n.tier == HierarchyTier.executive).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // KPI Tiers Summary
        _buildHierarchyKpis(nodes),
        const SizedBox(height: 24),

        // Executive Leadership Section (if any)
        if (executives.isNotEmpty) ...[
          _buildExecutiveSection(executives),
          const SizedBox(height: 24),
        ],

        // Department Hierarchy Trees
        for (final group in deptGroups) ...[
          _buildDepartmentHierarchyTree(group),
          const SizedBox(height: 24),
        ],
      ],
    );
  }

  Widget _buildHierarchyKpis(List<OrgHierarchyNode> nodes) {
    final execCount = nodes.where((n) => n.tier == HierarchyTier.executive).length;
    final mgrCount = nodes.where((n) => n.tier == HierarchyTier.manager).length;
    final leadCount = nodes.where((n) => n.tier == HierarchyTier.lead).length;
    final memberCount = nodes.where((n) => n.tier == HierarchyTier.member).length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Row(
        children: [
          _buildKpiPill(tier: HierarchyTier.executive, count: execCount, subtitle: 'Company Leaders'),
          const SizedBox(width: 12),
          _buildKpiPill(tier: HierarchyTier.manager, count: mgrCount, subtitle: 'Department Heads'),
          const SizedBox(width: 12),
          _buildKpiPill(tier: HierarchyTier.lead, count: leadCount, subtitle: 'Team Leads / Seniors'),
          const SizedBox(width: 12),
          _buildKpiPill(tier: HierarchyTier.member, count: memberCount, subtitle: 'Direct Contributors'),
        ],
      ),
    );
  }

  Widget _buildKpiPill({
    required HierarchyTier tier,
    required int count,
    required String subtitle,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: tier.bgColor.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: tier.primaryColor.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: tier.primaryColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(tier.icon, size: 16, color: tier.primaryColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count ${tier.badgeText}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 10, color: AdminColors.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExecutiveSection(List<OrgHierarchyNode> executives) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.workspace_premium_rounded, size: 18, color: Color(0xFFD97706)),
              ),
              const SizedBox(width: 10),
              Text(
                'Executive Leadership & Direction',
                style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: AdminColors.textDark),
              ),
              const Spacer(),
              Text('Top-Level Authority', style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted)),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: executives.map((node) => _buildHierarchyCard(node)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDepartmentHierarchyTree(DepartmentHierarchyGroup group) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              border: const Border(bottom: BorderSide(color: AdminColors.borderLight)),
            ),
            child: Row(
              children: [
                const Icon(Icons.business_center_rounded, size: 18, color: AdminColors.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  '${group.departmentName} Department',
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AdminColors.borderLight),
                  ),
                  child: Text(
                    '${group.allNodes.length} members',
                    style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AdminColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (group.managers.isNotEmpty) ...[
                  _buildHierarchyTierHeader(tier: HierarchyTier.manager, label: 'Department Heads & Managers'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: group.managers.map((node) => _buildHierarchyCard(node)).toList(),
                  ),
                  _buildBranchConnector(),
                ],
                if (group.leads.isNotEmpty) ...[
                  _buildHierarchyTierHeader(
                    tier: HierarchyTier.lead,
                    label: 'Team Leads & Senior Specialists',
                    info: group.managers.isNotEmpty ? 'Reports to ${group.managers.first.employee.name}' : null,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: group.leads.map((node) => _buildHierarchyCard(node)).toList(),
                  ),
                  if (group.members.isNotEmpty) _buildBranchConnector(),
                ],
                if (group.members.isNotEmpty) ...[
                  _buildHierarchyTierHeader(
                    tier: HierarchyTier.member,
                    label: 'Team Members & Associates',
                    info: group.leads.isNotEmpty
                        ? 'Works under team lead (${group.leads.first.employee.name})'
                        : group.managers.isNotEmpty
                            ? 'Reports to ${group.managers.first.employee.name}'
                            : null,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: group.members.map((node) => _buildHierarchyCard(node)).toList(),
                  ),
                ],
                if (group.managers.isEmpty && group.leads.isEmpty && group.members.isEmpty) ...[
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: group.allNodes.map((node) => _buildHierarchyCard(node)).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHierarchyTierHeader({required HierarchyTier tier, required String label, String? info}) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: tier.primaryColor, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AdminColors.textDark)),
        if (info != null) ...[
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '• $info',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBranchConnector() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          const SizedBox(width: 24),
          Container(width: 2, height: 24, color: AdminColors.primaryBlue.withValues(alpha: 0.3)),
          const SizedBox(width: 10),
          Icon(Icons.arrow_downward_rounded, size: 14, color: AdminColors.primaryBlue.withValues(alpha: 0.6)),
          const SizedBox(width: 6),
          Text(
            'Direct Reporting Subordinates',
            style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: AdminColors.primaryBlue.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }

  Widget _buildHierarchyCard(OrgHierarchyNode node) {
    final emp = node.employee;
    final tier = node.tier;

    return Container(
      width: 290,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: emp.avatarColor, shape: BoxShape.circle),
                child: Center(
                  child: Text(
                    emp.initials,
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      emp.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      emp.role,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: tier.primaryColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: tier.bgColor, borderRadius: BorderRadius.circular(4)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(tier.icon, size: 12, color: tier.primaryColor),
                    const SizedBox(width: 4),
                    Text(tier.badgeText, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w700, color: tier.primaryColor)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(emp.code, style: GoogleFonts.robotoMono(fontSize: 11, fontWeight: FontWeight.w600, color: AdminColors.textMuted)),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: AdminColors.borderLight),
          const SizedBox(height: 8),

          // Reporting relationship
          if (node.supervisor != null) ...[
            Row(
              children: [
                const Icon(Icons.subdirectory_arrow_right_rounded, size: 14, color: AdminColors.textMuted),
                const SizedBox(width: 4),
                Expanded(
                  child: RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      children: [
                        TextSpan(text: 'Reports to: ', style: GoogleFonts.poppins(fontSize: 10, color: AdminColors.textMuted)),
                        TextSpan(
                          text: node.supervisor!.employee.name,
                          style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ] else if (node.isLeader) ...[
            Row(
              children: [
                const Icon(Icons.workspace_premium_rounded, size: 14, color: Color(0xFFD97706)),
                const SizedBox(width: 4),
                Text('Company Top Authority', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFFD97706))),
              ],
            ),
          ] else ...[
            Row(
              children: [
                const Icon(Icons.verified_user_outlined, size: 13, color: AdminColors.textMuted),
                const SizedBox(width: 4),
                Text('Department Lead Member', style: GoogleFonts.poppins(fontSize: 10, color: AdminColors.textMuted)),
              ],
            ),
          ],

          if (node.hasSubordinates) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.people_outline, size: 12, color: AdminColors.textDark),
                  const SizedBox(width: 4),
                  Text(
                    '${node.directReportsCount} Direct Reports Working Under',
                    style: GoogleFonts.poppins(fontSize: 9.5, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // GRID CARD (Standard Directory Card)
  // -------------------------------------------------------------
  Widget _buildEmployeeCard(Employee emp) {
    return Container(
      width: 340,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: emp.avatarColor,
                child: Text(emp.initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(emp.name, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AdminColors.textDark)),
                    const SizedBox(height: 2),
                    Text(emp.role, style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  emp.code,
                  style: GoogleFonts.robotoMono(fontSize: 11, fontWeight: FontWeight.w700, color: AdminColors.primaryBlue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AdminColors.borderLight),
          const SizedBox(height: 14),

          _cardRow(Icons.business_rounded, 'Department', emp.department),
          const SizedBox(height: 8),
          _cardRow(Icons.email_outlined, 'Email', emp.email),
          const SizedBox(height: 8),
          _cardRow(Icons.phone_outlined, 'Mobile', emp.mobile),
          const SizedBox(height: 8),
          _cardRow(Icons.location_on_outlined, 'Location', emp.cleanBranchLocation),

          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Employee profile for ${emp.name} is active in local database.')),
                    );
                  },
                  icon: const Icon(Icons.manage_accounts_outlined, size: 14),
                  label: Text('Manage Profile', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AdminColors.primaryBlue,
                    side: const BorderSide(color: Color(0xFFBFDBFE)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cardRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AdminColors.textMuted),
        const SizedBox(width: 8),
        Text('$label: ', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500, color: AdminColors.textMuted)),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AdminColors.textDark),
          ),
        ),
      ],
    );
  }
}
