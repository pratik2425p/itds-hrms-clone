import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/theme/admin_colors.dart';
import 'package:clone_app/services/admin_serverpod_service.dart';

class AdminAddEmployeeDialog extends StatefulWidget {
  final VoidCallback onEmployeeAdded;

  const AdminAddEmployeeDialog({super.key, required this.onEmployeeAdded});

  @override
  State<AdminAddEmployeeDialog> createState() => _AdminAddEmployeeDialogState();
}

class _AdminAddEmployeeDialogState extends State<AdminAddEmployeeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _emailController = TextEditingController();
  final _customRoleController = TextEditingController();
  final _customDeptController = TextEditingController();
  final _mobileController = TextEditingController();
  final _locationController = TextEditingController(text: 'Mumbai HQ');
  final _passwordController = TextEditingController(text: 'welcome123');
  final _salaryController = TextEditingController(text: '65000');

  bool _isSaving = false;
  bool _obscurePassword = false;

  // Department State
  final List<String> _departments = [
    'Engineering',
    'Logistics',
    'Human Resources',
    'Quality Assurance',
    'Design',
    'Operations',
    'Sales',
  ];
  String _selectedDepartment = 'Engineering';
  bool _isCustomDepartment = false;

  // Role State
  final List<String> _roles = [
    'Software Engineer',
    'Senior Tech Lead',
    'Engineering Manager',
    'Full Stack Developer',
    'Flutter Developer',
    'Backend Engineer',
    'QA Automation Engineer',
    'DevOps Specialist',
    'UI/UX Product Designer',
    'Logistics Operations Specialist',
    'HR Operations Executive',
    'Business Analyst',
  ];
  String _selectedRole = 'Software Engineer';
  bool _isCustomRole = false;

  // Approval Hierarchy Level: 'EMPLOYEE', 'SENIOR', 'MANAGER'
  String _hierarchyLevel = 'EMPLOYEE';

  // Reporting Manager / Supervisor State
  List<EmployeeRecord> _existingEmployees = [];
  String? _selectedReportingManagerCode;

  @override
  void initState() {
    super.initState();
    _loadExistingCompanyRolesAndDepartments();
  }

  Future<void> _loadExistingCompanyRolesAndDepartments() async {
    try {
      final emps = await AdminServerpodService().getEmployees();
      if (!mounted) return;
      setState(() {
        _existingEmployees = emps;
        for (final emp in emps) {
          final r = emp.role.trim();
          if (r.isNotEmpty && !_roles.contains(r)) {
            _roles.add(r);
          }
          final d = emp.department.trim();
          if (d.isNotEmpty && !_departments.contains(d)) {
            _departments.add(d);
          }
        }
      });
    } catch (e) {
      debugPrint('Error loading existing roles: $e');
    }
  }

  void _onRoleChanged(String role) {
    setState(() {
      _selectedRole = role;
      final lower = role.toLowerCase();
      if (lower.contains('manager') || lower.contains('head') || lower.contains('director')) {
        _hierarchyLevel = 'MANAGER';
      } else if (lower.contains('lead') || lower.contains('senior')) {
        _hierarchyLevel = 'SENIOR';
      } else {
        _hierarchyLevel = 'EMPLOYEE';
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _emailController.dispose();
    _customRoleController.dispose();
    _customDeptController.dispose();
    _mobileController.dispose();
    _locationController.dispose();
    _passwordController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final name = _nameController.text.trim();
      final code = _codeController.text.trim().toUpperCase();
      final email = _emailController.text.trim();

      // Final Role
      String finalRole = _isCustomRole ? _customRoleController.text.trim() : _selectedRole;
      if (finalRole.isEmpty) finalRole = 'Associate';

      // Final Department
      String finalDept = _isCustomDepartment ? _customDeptController.text.trim() : _selectedDepartment;
      if (finalDept.isEmpty) finalDept = 'General';

      final mobile = _mobileController.text.trim();
      final location = _locationController.text.trim();
      final password = _passwordController.text.trim().isNotEmpty ? _passwordController.text.trim() : 'welcome123';
      final salaryText = _salaryController.text.trim().replaceAll(',', '').replaceAll('₹', '');
      final salary = salaryText.isNotEmpty ? salaryText : '50000';

      final parts = name.split(' ');
      final initials = (parts.isNotEmpty ? parts.first[0] : 'E') + (parts.length > 1 ? parts.last[0] : '');

      final managerSuffix = _selectedReportingManagerCode != null && _selectedReportingManagerCode!.isNotEmpty
          ? '|manager:$_selectedReportingManagerCode'
          : '';

      final record = EmployeeRecord(
        code: code,
        name: name,
        initials: initials.toUpperCase(),
        role: finalRole,
        department: finalDept,
        email: email,
        position: finalRole,
        mobile: mobile.isNotEmpty ? mobile : '+91 98000 00000',
        joinedOn: '24-10-2026',
        branchLocation: '$location$managerSuffix',
        gender: salary, // Storing monthly Gross Salary in gender
        maritalStatus: password, // Used by server to provision UserAccount password!
        bloodGroup: _hierarchyLevel, // Storing hierarchy level: EMPLOYEE, SENIOR, MANAGER
      );

      await AdminServerpodService().addEmployee(record);
      widget.onEmployeeAdded();

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Employee $name ($code) successfully onboarded as "$finalRole"!'),
            backgroundColor: AdminColors.statusPresent,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add employee: $e'), backgroundColor: AdminColors.statusAbsent),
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
        constraints: const BoxConstraints(maxWidth: 580),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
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
                          child: const Icon(Icons.person_add_rounded, size: 22, color: AdminColors.primaryBlue),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Onboard New Employee',
                              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                            ),
                            Text(
                              'Add employee profile, designation & approval hierarchy',
                              style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted),
                            ),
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
                const SizedBox(height: 18),

                // Name & Code
                Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: _buildTextField('Full Name', _nameController, 'e.g. Vikram Joshi', isRequired: true),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 4,
                      child: _buildTextField('Employee Code', _codeController, 'e.g. HRC08', isRequired: true),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Department & Role Section
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Department
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Department', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textDark)),
                              InkWell(
                                onTap: () => setState(() => _isCustomDepartment = !_isCustomDepartment),
                                child: Text(
                                  _isCustomDepartment ? '← Select' : '+ New Dept',
                                  style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AdminColors.primaryBlue),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if (_isCustomDepartment)
                            TextFormField(
                              controller: _customDeptController,
                              style: GoogleFonts.poppins(fontSize: 13),
                              decoration: InputDecoration(
                                hintText: 'Enter new department',
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              validator: (v) => _isCustomDepartment && (v == null || v.trim().isEmpty) ? 'Required' : null,
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AdminColors.border),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _departments.contains(_selectedDepartment) ? _selectedDepartment : _departments.first,
                                  isExpanded: true,
                                  items: [
                                    ..._departments.map((d) => DropdownMenuItem(value: d, child: Text(d, style: GoogleFonts.poppins(fontSize: 13)))),
                                    DropdownMenuItem(
                                      value: '__NEW__',
                                      child: Row(
                                        children: [
                                          const Icon(Icons.add_circle_outline, size: 14, color: AdminColors.primaryBlue),
                                          const SizedBox(width: 6),
                                          Text('+ Add New Department...', style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.primaryBlue, fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                  ],
                                  onChanged: (v) {
                                    if (v == '__NEW__') {
                                      setState(() => _isCustomDepartment = true);
                                    } else if (v != null) {
                                      setState(() => _selectedDepartment = v);
                                    }
                                  },
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 14),

                    // Role / Designation (with custom role support!)
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Designation / Role', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textDark)),
                              InkWell(
                                onTap: () => setState(() => _isCustomRole = !_isCustomRole),
                                child: Text(
                                  _isCustomRole ? '← Choose Existing' : '+ New Role',
                                  style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFFD97706)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if (_isCustomRole)
                            TextFormField(
                              controller: _customRoleController,
                              style: GoogleFonts.poppins(fontSize: 13),
                              decoration: InputDecoration(
                                hintText: 'e.g. AI Research Engineer',
                                prefixIcon: const Icon(Icons.stars_rounded, size: 16, color: Color(0xFFD97706)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(color: Color(0xFFD97706), width: 1.5),
                                ),
                              ),
                              validator: (v) => _isCustomRole && (v == null || v.trim().isEmpty) ? 'Required' : null,
                              onChanged: (val) {
                                final lower = val.toLowerCase();
                                setState(() {
                                  if (lower.contains('manager') || lower.contains('head')) {
                                    _hierarchyLevel = 'MANAGER';
                                  } else if (lower.contains('lead') || lower.contains('senior')) {
                                    _hierarchyLevel = 'SENIOR';
                                  } else {
                                    _hierarchyLevel = 'EMPLOYEE';
                                  }
                                });
                              },
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AdminColors.border),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _roles.contains(_selectedRole) ? _selectedRole : _roles.first,
                                  isExpanded: true,
                                  items: [
                                    ..._roles.map((r) => DropdownMenuItem(value: r, child: Text(r, style: GoogleFonts.poppins(fontSize: 13)))),
                                    DropdownMenuItem(
                                      value: '__NEW_ROLE__',
                                      child: Row(
                                        children: [
                                          const Icon(Icons.add_circle_outline, size: 14, color: Color(0xFFD97706)),
                                          const SizedBox(width: 6),
                                          Text('+ Add New Custom Role...', style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFFD97706), fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                  ],
                                  onChanged: (v) {
                                    if (v == '__NEW_ROLE__') {
                                      setState(() => _isCustomRole = true);
                                    } else if (v != null) {
                                      _onRoleChanged(v);
                                    }
                                  },
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Approval Hierarchy Level Selector
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.account_tree_outlined, size: 16, color: AdminColors.primaryBlue),
                          const SizedBox(width: 8),
                          Text(
                            'Leave Approval Hierarchy Tier',
                            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildHierarchyOption(
                            tierKey: 'EMPLOYEE',
                            title: 'Staff / Developer',
                            sub: '2-Tier (Senior ➔ Manager)',
                          ),
                          const SizedBox(width: 8),
                          _buildHierarchyOption(
                            tierKey: 'SENIOR',
                            title: 'Senior Tech Lead',
                            sub: '1-Tier (Direct Manager)',
                          ),
                          const SizedBox(width: 8),
                          _buildHierarchyOption(
                            tierKey: 'MANAGER',
                            title: 'Dept Manager',
                            sub: '1-Tier (HR Admin)',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Reporting Manager / Supervisor Selection
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AdminColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.account_tree_outlined, size: 16, color: AdminColors.primaryBlue),
                          const SizedBox(width: 8),
                          Text(
                            'Reporting Manager / Supervisor',
                            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                          ),
                          const Spacer(),
                          Text(
                            'Direct Line of Authority',
                            style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Select who this employee works under. Their supervisor will review and approve leaves & regularizations.',
                        style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AdminColors.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String?>(
                            value: _selectedReportingManagerCode,
                            isExpanded: true,
                            hint: Text('Select Reporting Manager (e.g. Pratik nikam)', style: GoogleFonts.poppins(fontSize: 13, color: AdminColors.textMuted)),
                            items: [
                              DropdownMenuItem<String?>(
                                value: null,
                                child: Text('None (Direct / Company Top-Level)', style: GoogleFonts.poppins(fontSize: 13, color: AdminColors.textMuted)),
                              ),
                              ..._existingEmployees.map((e) => DropdownMenuItem<String?>(
                                value: e.code,
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 11,
                                      backgroundColor: AdminColors.primaryBlue,
                                      child: Text(e.initials, style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold)),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${e.name} (${e.code} • ${e.role})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(fontSize: 12.5, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                            ],
                            onChanged: (val) {
                              setState(() {
                                _selectedReportingManagerCode = val;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Email & Mobile
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField('Official Email', _emailController, 'e.g. vikram@itdhrms.com', isRequired: true),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildTextField('Contact Mobile', _mobileController, 'e.g. +91 98220 12345'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Branch Location & Monthly Gross Salary
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField('Work Location Hub', _locationController, 'e.g. Pune Hub'),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildTextField(
                        'Monthly Gross Salary (₹ CTC)',
                        _salaryController,
                        '65000',
                        isRequired: true,
                        prefixText: '₹ ',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Portal Login Password
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Portal Login Password', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textDark)),
                              Text('Default: welcome123', style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              hintText: 'welcome123',
                              suffixIcon: IconButton(
                                icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, size: 18),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AdminColors.border)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AdminColors.border)),
                            ),
                            style: GoogleFonts.poppins(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Info banner explaining immediate access to Employee Portal
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 20, color: AdminColors.primaryBlue),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Once onboarded, this employee can immediately log in to the Employee Portal (http://localhost:3000) using their Code / Email and this password.',
                          style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF1E40AF), fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Actions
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
                      onPressed: _isSaving ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.primaryBlue,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: _isSaving
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text('Save & Onboard', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHierarchyOption({
    required String tierKey,
    required String title,
    required String sub,
  }) {
    final isSelected = _hierarchyLevel == tierKey;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _hierarchyLevel = tierKey),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AdminColors.primaryBlue.withValues(alpha: 0.1) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AdminColors.primaryBlue : const Color(0xFFCBD5E1),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    size: 14,
                    color: isSelected ? AdminColors.primaryBlue : AdminColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected ? AdminColors.primaryBlue : AdminColors.textDark,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.only(left: 18),
                child: Text(
                  sub,
                  style: GoogleFonts.poppins(fontSize: 9, color: AdminColors.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, String hint, {bool isRequired = false, String? prefixText}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textDark)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          validator: isRequired ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null : null,
          style: GoogleFonts.poppins(fontSize: 13),
          decoration: InputDecoration(
            prefixText: prefixText,
            prefixStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AdminColors.textDark),
            hintText: hint,
            hintStyle: GoogleFonts.poppins(fontSize: 13, color: AdminColors.textLight),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AdminColors.border)),
          ),
        ),
      ],
    );
  }
}
