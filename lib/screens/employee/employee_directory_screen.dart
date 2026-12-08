import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:clone_app/services/serverpod_service.dart';
import 'package:clone_app/theme/app_colors.dart';
import 'package:clone_app/models/hrms_models.dart';
import 'package:clone_app/models/org_hierarchy.dart';
import 'package:clone_app/widgets/add_employee_dialog.dart';

class EmployeeDirectoryScreen extends StatefulWidget {
  final ValueChanged<Employee> onSelectEmployeeForProfile;

  const EmployeeDirectoryScreen({
    super.key,
    required this.onSelectEmployeeForProfile,
  });

  @override
  State<EmployeeDirectoryScreen> createState() => _EmployeeDirectoryScreenState();
}

class _EmployeeDirectoryScreenState extends State<EmployeeDirectoryScreen> {
  final List<Employee> _employees = [];
  Employee? _selectedEmployee;
  String _searchQuery = '';
  String _selectedLetter = 'All';
  String _selectedDepartment = 'All';
  bool _isLoading = false;
  bool _isHierarchyView = true; // Default view is Company Hierarchy

  final List<String> _alphabet = [
    'All', 'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I',
    'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S',
    'T', 'U', 'V', 'W', 'X', 'Y', 'Z'
  ];

  final List<String> _departments = [
    'All',
    'Engineering',
    'Human Resources',
    'Quality Assurance',
    'Design',
    'Product',
    'Operations',
    'Sales',
  ];

  @override
  void initState() {
    super.initState();
    _fetchEmployees();
  }

  Color _getAvatarColor(String code) {
    final colors = [
      AppColors.primaryOrange,
      const Color(0xFF6366F1),
      const Color(0xFF0284C7),
      const Color(0xFF10B981),
      const Color(0xFFEC4899),
      const Color(0xFF8B5CF6),
      const Color(0xFFF59E0B),
      const Color(0xFF14B8A6),
    ];
    final hash = code.hashCode.abs();
    return colors[hash % colors.length];
  }

  Future<void> _fetchEmployees() async {
    setState(() => _isLoading = true);
    try {
      final records = await ServerpodService().getEmployees();
      if (!mounted) return;
      setState(() {
        _employees.clear();
        for (final rec in records) {
          String? mgrCode;
          final rawLoc = rec.branchLocation ?? '';
          if (rawLoc.contains('|manager:')) {
            final parts = rawLoc.split('|manager:');
            mgrCode = parts.length > 1 && parts[1].trim().isNotEmpty ? parts[1].trim() : null;
          }
          _employees.add(Employee(
            id: rec.id?.toString() ?? rec.code,
            code: rec.code,
            name: rec.name,
            initials: rec.initials.isNotEmpty ? rec.initials : (rec.name.isNotEmpty ? rec.name[0] : 'E'),
            avatarColor: _getAvatarColor(rec.code),
            role: rec.role,
            department: rec.department,
            joinedOn: rec.joinedOn ?? '01-Jan-2026',
            mobile: rec.mobile ?? '+91 98000 00000',
            branchLocation: rec.branchLocation ?? 'Mumbai HQ',
            reportingManagerCode: mgrCode,
            email: rec.email,
            position: rec.position,
          ));
        }

        // Auto select first employee if none selected
        if (_selectedEmployee == null && _employees.isNotEmpty) {
          _selectedEmployee = _employees.first;
        } else if (_selectedEmployee != null) {
          final matched = _employees.where((e) => e.code == _selectedEmployee!.code).firstOrNull;
          if (matched != null) _selectedEmployee = matched;
        }
      });
    } catch (e) {
      debugPrint('Error fetching employees from backend: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showAddEmployeeDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AddEmployeeDialog(
        onEmployeeAdded: _fetchEmployees,
      ),
    );
  }

  List<Employee> get _filteredEmployees {
    return _employees.where((emp) {
      final query = _searchQuery.toLowerCase();
      final matchesSearch = query.isEmpty ||
          emp.name.toLowerCase().contains(query) ||
          emp.code.toLowerCase().contains(query) ||
          emp.role.toLowerCase().contains(query) ||
          emp.department.toLowerCase().contains(query);

      final matchesLetter = _selectedLetter == 'All' ||
          emp.name.toUpperCase().startsWith(_selectedLetter);

      final matchesDept = _selectedDepartment == 'All' ||
          emp.department.toLowerCase() == _selectedDepartment.toLowerCase();

      return matchesSearch && matchesLetter && matchesDept;
    }).toList();
  }

  Map<String, List<Employee>> get _groupedEmployees {
    final Map<String, List<Employee>> groups = {};
    for (final emp in _filteredEmployees) {
      final firstLetter = emp.name.isNotEmpty ? emp.name[0].toUpperCase() : '#';
      if (!groups.containsKey(firstLetter)) {
        groups[firstLetter] = [];
      }
      groups[firstLetter]!.add(emp);
    }
    return groups;
  }

  List<OrgHierarchyNode> get _hierarchyNodes {
    return OrgHierarchyBuilder.buildHierarchy(_filteredEmployees);
  }

  OrgHierarchyNode? get _selectedHierarchyNode {
    if (_selectedEmployee == null) return null;
    final allNodes = OrgHierarchyBuilder.buildHierarchy(_employees);
    return allNodes.where((n) => n.employee.code == _selectedEmployee!.code).firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FAFC),
      child: Column(
        children: [
          // Header & View Mode Switcher
          _buildTopHeader(),

          // Filter bar with Department chips & search
          _buildFilterBar(),

          const Divider(height: 1, color: AppColors.border),

          // Main Directory Content
          Expanded(
            child: Row(
              children: [
                // Main Content View (Hierarchy Tree OR Alphabetical List)
                Expanded(
                  flex: 7,
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator(color: AppColors.primaryOrange))
                      : _filteredEmployees.isEmpty
                          ? _buildEmptyState()
                          : _isHierarchyView
                              ? _buildHierarchyView()
                              : _buildListView(),
                ),

                // Alphabet Navigation Strip (only when in list view)
                if (!_isHierarchyView) ...[
                  _buildAlphabetStrip(),
                ],

                const VerticalDivider(width: 1, color: AppColors.border),

                // Right Pane: Employee Details & Hierarchy Chain Panel
                Expanded(
                  flex: 4,
                  child: _buildDetailsPanel(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // TOP HEADER & CONTROLS
  // -------------------------------------------------------------
  Widget _buildTopHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      color: Colors.white,
      child: Row(
        children: [
          // Title & Description
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Company Directory & Hierarchy',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primaryOrange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_employees.length} Staff Members',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryOrange,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                'View organization structure, managerial hierarchy, and reporting lines',
                style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
          const Spacer(),

          // View Switcher (Org Hierarchy vs List)
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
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
                  title: 'Directory List',
                  icon: Icons.view_list_rounded,
                  isActive: !_isHierarchyView,
                  onTap: () => setState(() => _isHierarchyView = false),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Add Employee Button
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: _showAddEmployeeDialog,
            icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
            label: Text(
              'Add Employee',
              style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
            ),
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
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 15,
              color: isActive ? AppColors.primaryOrange : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? AppColors.primaryOrange : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // FILTER BAR
  // -------------------------------------------------------------
  Widget _buildFilterBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        children: [
          // Department Chips
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _departments.map((dept) {
                  final isSelected = _selectedDepartment == dept;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(dept),
                      selected: isSelected,
                      onSelected: (val) {
                        setState(() => _selectedDepartment = dept);
                      },
                      selectedColor: AppColors.primaryOrange.withValues(alpha: 0.15),
                      labelStyle: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? AppColors.primaryOrange : AppColors.textDark,
                      ),
                      side: BorderSide(
                        color: isSelected ? AppColors.primaryOrange : AppColors.borderLight,
                      ),
                      backgroundColor: const Color(0xFFF8FAFC),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Search Field
          Container(
            width: 250,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search Name, Code, Role...',
                hintStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textLight),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: InputBorder.none,
                isDense: true,
                prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textMuted),
              ),
              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textDark),
            ),
          ),
          const SizedBox(width: 10),

          // Refresh Button
          IconButton(
            icon: const Icon(Icons.refresh, size: 20, color: AppColors.textMuted),
            tooltip: 'Refresh Directory',
            onPressed: _fetchEmployees,
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // HIERARCHY TREE VIEW ("Who works under whom")
  // -------------------------------------------------------------
  Widget _buildHierarchyView() {
    final nodes = _hierarchyNodes;
    final deptGroups = OrgHierarchyBuilder.groupByDepartment(nodes);

    // Executives
    final executives = nodes.where((n) => n.tier == HierarchyTier.executive).toList();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        // KPI Tiers Summary Strip
        _buildHierarchyKpis(nodes),
        const SizedBox(height: 24),

        // Company Leadership Section (if any executive exists)
        if (executives.isNotEmpty) ...[
          _buildExecutiveSection(executives),
          const SizedBox(height: 28),
        ],

        // Department Reporting Trees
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
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _buildKpiPill(
            tier: HierarchyTier.executive,
            count: execCount,
            subtitle: 'Company Leaders',
          ),
          const SizedBox(width: 12),
          _buildKpiPill(
            tier: HierarchyTier.manager,
            count: mgrCount,
            subtitle: 'Department Heads',
          ),
          const SizedBox(width: 12),
          _buildKpiPill(
            tier: HierarchyTier.lead,
            count: leadCount,
            subtitle: 'Team Leads / Seniors',
          ),
          const SizedBox(width: 12),
          _buildKpiPill(
            tier: HierarchyTier.member,
            count: memberCount,
            subtitle: 'Direct Contributors',
          ),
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
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textMuted),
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
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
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
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const Spacer(),
              Text(
                'Top-Level Reporting Authority',
                style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted),
              ),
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
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Department Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              border: const Border(bottom: BorderSide(color: AppColors.borderLight)),
            ),
            child: Row(
              children: [
                Icon(Icons.business_center_rounded, size: 18, color: AppColors.primaryOrange),
                const SizedBox(width: 8),
                Text(
                  '${group.departmentName} Department',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Text(
                    '${group.allNodes.length} members',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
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
                // LEVEL 1 in Department: Department Managers
                if (group.managers.isNotEmpty) ...[
                  _buildHierarchyTierHeader(
                    tier: HierarchyTier.manager,
                    label: 'Department Heads & Management',
                    info: 'Supervises all teams and leads within ${group.departmentName}',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: group.managers.map((node) => _buildHierarchyCard(node)).toList(),
                  ),
                  _buildBranchConnector(),
                ],

                // LEVEL 2 in Department: Team Leads & Seniors
                if (group.leads.isNotEmpty) ...[
                  _buildHierarchyTierHeader(
                    tier: HierarchyTier.lead,
                    label: 'Team Leads & Senior Specialists',
                    info: group.managers.isNotEmpty
                        ? 'Reports to ${group.managers.first.employee.name} (Department Head)'
                        : 'Oversees development tracks and core contributors',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: group.leads.map((node) => _buildHierarchyCard(node)).toList(),
                  ),
                  if (group.members.isNotEmpty) _buildBranchConnector(),
                ],

                // LEVEL 3 in Department: Team Members
                if (group.members.isNotEmpty) ...[
                  _buildHierarchyTierHeader(
                    tier: HierarchyTier.member,
                    label: 'Team Members & Associates',
                    info: group.leads.isNotEmpty
                        ? 'Works under team lead (${group.leads.first.employee.name})'
                        : group.managers.isNotEmpty
                            ? 'Reports directly to ${group.managers.first.employee.name}'
                            : 'Core contributors in ${group.departmentName}',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: group.members.map((node) => _buildHierarchyCard(node)).toList(),
                  ),
                ],

                // Fallback if department has nodes not captured above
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

  Widget _buildHierarchyTierHeader({
    required HierarchyTier tier,
    required String label,
    required String info,
  }) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: tier.primaryColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            '• $info',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }

  Widget _buildBranchConnector() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          const SizedBox(width: 24),
          Container(
            width: 2,
            height: 24,
            color: AppColors.primaryOrange.withValues(alpha: 0.4),
          ),
          const SizedBox(width: 10),
          Icon(Icons.arrow_downward_rounded, size: 14, color: AppColors.primaryOrange.withValues(alpha: 0.7)),
          const SizedBox(width: 6),
          Text(
            'Direct Reporting Subordinates',
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryOrange.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHierarchyCard(OrgHierarchyNode node) {
    final emp = node.employee;
    final isSelected = _selectedEmployee?.id == emp.id;
    final tier = node.tier;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedEmployee = emp;
        });
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primaryOrange : AppColors.border,
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.primaryOrange.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: isSelected ? 10 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Avatar + Tier Badge
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: emp.avatarColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      emp.initials,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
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
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        emp.role,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: tier.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Tier Badge & Code
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: tier.bgColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(tier.icon, size: 12, color: tier.primaryColor),
                      const SizedBox(width: 4),
                      Text(
                        tier.badgeText,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: tier.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  emp.code,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            const Divider(height: 1, color: AppColors.borderLight),
            const SizedBox(height: 8),

            // Reporting Relationship Indicator ("Who works under whom")
            if (node.supervisor != null) ...[
              Row(
                children: [
                  const Icon(Icons.subdirectory_arrow_right_rounded, size: 14, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: RichText(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Reports to: ',
                            style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textMuted),
                          ),
                          TextSpan(
                            text: node.supervisor!.employee.name,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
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
                  Text(
                    'Company Top Authority',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFD97706),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Row(
                children: [
                  const Icon(Icons.verified_user_outlined, size: 13, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Text(
                    'Department Lead Member',
                    style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textMuted),
                  ),
                ],
              ),
            ],

            // Subordinates / Direct reports badge if any
            if (node.hasSubordinates) ...[
              const SizedBox(height: 4),
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.people_outline, size: 12, color: AppColors.textDark),
                    const SizedBox(width: 4),
                    Text(
                      '${node.directReportsCount} Direct Reports Working Under',
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // LIST VIEW (Alphabetical View)
  // -------------------------------------------------------------
  Widget _buildListView() {
    final groups = _groupedEmployees;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      children: [
        for (final entry in groups.entries) ...[
          _buildLetterGroup(entry.key, entry.value),
          const SizedBox(height: 20),
        ],
      ],
    );
  }

  Widget _buildLetterGroup(String letter, List<Employee> emps) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primaryOrange,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                child: Text(
                  letter,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 1,
                color: const Color(0xFFF1F5F9),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: emps.map((emp) => _buildEmployeeCard(emp)).toList(),
        ),
      ],
    );
  }

  Widget _buildEmployeeCard(Employee emp) {
    final isSelected = _selectedEmployee?.id == emp.id;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedEmployee = emp;
        });
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 240,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primaryOrange : AppColors.border,
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: AppColors.primaryOrange.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: emp.avatarColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  emp.initials,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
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
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    emp.role,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primaryOrange,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${emp.department} • ${emp.code}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlphabetStrip() {
    return Container(
      width: 32,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        itemCount: _alphabet.length,
        itemBuilder: (context, index) {
          final letter = _alphabet[index];
          final isSelected = _selectedLetter == letter;
          return InkWell(
            onTap: () {
              setState(() {
                _selectedLetter = letter;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                letter,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? AppColors.primaryOrange : AppColors.textMuted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.people_outline, size: 54, color: AppColors.textMuted),
          const SizedBox(height: 14),
          Text(
            _searchQuery.isEmpty && _selectedLetter == 'All' && _selectedDepartment == 'All'
                ? 'No Employees In Directory'
                : 'No employees match your search criteria',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Click "Add Employee" above to add staff members and build the org hierarchy.',
            style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // RIGHT DETAILS PANEL WITH REPORTING CHAIN & SUBORDINATES
  // -------------------------------------------------------------
  Widget _buildDetailsPanel() {
    if (_selectedEmployee == null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Employee Profile & Hierarchy',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ),
            const Spacer(),
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(Icons.account_tree_outlined, size: 64, color: Color(0xFF94A3B8)),
                    Positioned(
                      bottom: 24,
                      right: 24,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.primaryOrange,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.touch_app, size: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Select any employee from the hierarchy tree or list to inspect reporting relationships and profile details.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
            const Spacer(),
          ],
        ),
      );
    }

    final emp = _selectedEmployee!;
    final node = _selectedHierarchyNode;
    final tier = node?.tier ?? OrgHierarchyBuilder.determineTier(emp);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Employee Profile & Reporting',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 18, color: AppColors.textMuted),
                onPressed: () {
                  setState(() {
                    _selectedEmployee = null;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Avatar & Basic Info
          Center(
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: emp.avatarColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: emp.avatarColor.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  emp.initials,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              emp.name,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ),
          Center(
            child: Text(
              '${emp.position} • ${emp.code}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: tier.bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(tier.icon, size: 13, color: tier.primaryColor),
                  const SizedBox(width: 4),
                  Text(
                    tier.title,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: tier.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // REPORTING HIERARCHY BOX ("Kon Konachya Khali Ahe")
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.account_tree_outlined, size: 16, color: AppColors.primaryOrange),
                    const SizedBox(width: 6),
                    Text(
                      'Reporting Relationships',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 1. Reports Directly To (Supervisor)
                Text(
                  'REPORTS TO (SUPERVISOR)',
                  style: GoogleFonts.poppins(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                if (node?.supervisor != null) ...[
                  Builder(builder: (context) {
                    final sup = node!.supervisor!;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedEmployee = sup.employee;
                        });
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: sup.employee.avatarColor,
                              child: Text(
                                sup.employee.initials,
                                style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sup.employee.name,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  Text(
                                    sup.employee.role,
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.textMuted),
                          ],
                        ),
                      ),
                    );
                  }),
                ] else if (node?.isLeader == true) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '👑 Executive Leader (Reports to Board / Shareholders)',
                      style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF92400E)),
                    ),
                  ),
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Text(
                      'Reports to Department Leadership',
                      style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // 2. Direct Reports (People Working Under This Person)
                Text(
                  'DIRECT REPORTS (PEOPLE WORKING UNDER)',
                  style: GoogleFonts.poppins(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                if (node != null && node.hasSubordinates) ...[
                  for (final sub in node.subordinates) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedEmployee = sub.employee;
                          });
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: sub.employee.avatarColor,
                                child: Text(
                                  sub.employee.initials,
                                  style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      sub.employee.name,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    Text(
                                      sub.employee.role,
                                      style: GoogleFonts.poppins(
                                        fontSize: 9.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios_rounded, size: 10, color: AppColors.textMuted),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Text(
                      'Individual Contributor (No direct reports working under)',
                      style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 18),
          const Divider(height: 1, color: AppColors.borderLight),
          const SizedBox(height: 12),

          // Contact & Department Details
          _buildDetailRow(Icons.business_rounded, 'Department', emp.department),
          _buildDetailRow(Icons.email_outlined, 'Email Address', emp.email),
          _buildDetailRow(Icons.phone_outlined, 'Mobile Number', emp.mobile),
          _buildDetailRow(Icons.calendar_today_outlined, 'Joined On', emp.joinedOn),
          _buildDetailRow(Icons.location_on_outlined, 'Branch Location', emp.cleanBranchLocation),

          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => widget.onSelectEmployeeForProfile(emp),
              icon: const Icon(Icons.person, size: 16),
              label: Text(
                'View & Edit Full Profile',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: AppColors.primaryOrange),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(fontSize: 10.5, color: AppColors.textMuted),
                ),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
