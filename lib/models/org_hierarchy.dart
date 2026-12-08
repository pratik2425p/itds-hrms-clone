import 'package:flutter/material.dart';
import 'package:clone_app/models/hrms_models.dart';

enum HierarchyTier {
  executive(
    title: 'Executive Leadership',
    badgeText: 'Leadership',
    primaryColor: Color(0xFFD97706), // Amber 600
    bgColor: Color(0xFFFEF3C7), // Amber 100
    icon: Icons.workspace_premium_rounded,
    rank: 1,
  ),
  manager(
    title: 'Department Head / Manager',
    badgeText: 'Dept Head / Manager',
    primaryColor: Color(0xFF4F46E5), // Indigo 600
    bgColor: Color(0xFFEEF2FF), // Indigo 50
    icon: Icons.account_balance_rounded,
    rank: 2,
  ),
  lead(
    title: 'Team Lead / Senior Specialist',
    badgeText: 'Team Lead / Senior',
    primaryColor: Color(0xFF0D9488), // Teal 600
    bgColor: Color(0xFFCCFBF1), // Teal 50
    icon: Icons.stars_rounded,
    rank: 3,
  ),
  member(
    title: 'Team Member / Specialist',
    badgeText: 'Team Member',
    primaryColor: Color(0xFF0284C7), // Sky 600
    bgColor: Color(0xFFE0F2FE), // Sky 50
    icon: Icons.person_outline_rounded,
    rank: 4,
  );

  final String title;
  final String badgeText;
  final Color primaryColor;
  final Color bgColor;
  final IconData icon;
  final int rank;

  const HierarchyTier({
    required this.title,
    required this.badgeText,
    required this.primaryColor,
    required this.bgColor,
    required this.icon,
    required this.rank,
  });
}

class OrgHierarchyNode {
  final Employee employee;
  HierarchyTier tier;
  OrgHierarchyNode? supervisor;
  final List<OrgHierarchyNode> subordinates = [];

  OrgHierarchyNode({
    required this.employee,
    required this.tier,
    this.supervisor,
  });

  bool get isLeader => tier == HierarchyTier.executive;
  bool get isManager => tier == HierarchyTier.manager;
  bool get isLead => tier == HierarchyTier.lead;
  bool get isMember => tier == HierarchyTier.member;
  bool get hasSubordinates => subordinates.isNotEmpty;
  int get directReportsCount => subordinates.length;

  /// Returns chain from root to this node
  List<OrgHierarchyNode> get reportingChain {
    final chain = <OrgHierarchyNode>[];
    OrgHierarchyNode? curr = this;
    while (curr != null) {
      chain.insert(0, curr);
      curr = curr.supervisor;
    }
    return chain;
  }
}

class DepartmentHierarchyGroup {
  final String departmentName;
  final List<OrgHierarchyNode> managers;
  final List<OrgHierarchyNode> leads;
  final List<OrgHierarchyNode> members;
  final List<OrgHierarchyNode> allNodes;

  DepartmentHierarchyGroup({
    required this.departmentName,
    required this.managers,
    required this.leads,
    required this.members,
    required this.allNodes,
  });
}

class OrgHierarchyBuilder {
  static HierarchyTier determineTier(Employee emp) {
    final text = '${emp.role} ${emp.position}'.toLowerCase();

    if (text.contains('ceo') ||
        text.contains('founder') ||
        text.contains('director') ||
        text.contains('chief') ||
        text.contains('president') ||
        text.contains('admin') ||
        text.contains('vp') ||
        text.contains('vice president') ||
        text.contains('head of company')) {
      return HierarchyTier.executive;
    }

    if (text.contains('manager') ||
        text.contains('head of') ||
        text.contains('dept head') ||
        text.contains('department head') ||
        text.contains('general manager')) {
      return HierarchyTier.manager;
    }

    if (text.contains('lead') ||
        text.contains('senior') ||
        text.contains('sr.') ||
        text.contains('principal') ||
        text.contains('architect') ||
        text.contains('specialist')) {
      return HierarchyTier.lead;
    }

    return HierarchyTier.member;
  }

  /// Extracts manager code if encoded in branchLocation e.g. "Mumbai HQ|manager:ITD001"
  static String? extractManagerCode(Employee emp) {
    if (emp.reportingManagerCode != null && emp.reportingManagerCode!.isNotEmpty) {
      return emp.reportingManagerCode;
    }
    if (emp.branchLocation.contains('|manager:')) {
      final parts = emp.branchLocation.split('|manager:');
      if (parts.length > 1 && parts[1].trim().isNotEmpty) {
        return parts[1].trim();
      }
    }
    return null;
  }

  /// Builds the full organizational hierarchy graph from employees list
  static List<OrgHierarchyNode> buildHierarchy(List<Employee> employees) {
    if (employees.isEmpty) return [];

    // Create a node for each employee, mapped by both ID and Employee Code
    final Map<String, OrgHierarchyNode> codeMap = {};
    final Map<String, OrgHierarchyNode> idMap = {};
    final List<OrgHierarchyNode> allNodes = [];

    for (final emp in employees) {
      final tier = determineTier(emp);
      final node = OrgHierarchyNode(employee: emp, tier: tier);
      idMap[emp.id] = node;
      codeMap[emp.code.trim().toUpperCase()] = node;
      allNodes.add(node);
    }

    // 1. Establish EXPLICIT reporting relationships from reportingManagerCode / branchLocation
    for (final node in allNodes) {
      final mgrCode = extractManagerCode(node.employee);
      if (mgrCode != null && mgrCode.isNotEmpty) {
        final cleanMgr = mgrCode.trim().toUpperCase();
        final sup = codeMap[cleanMgr] ?? idMap[cleanMgr];
        if (sup != null && sup != node) {
          node.supervisor = sup;
          if (!sup.subordinates.contains(node)) {
            sup.subordinates.add(node);
          }
        }
      }
    }

    // 2. Identify Executive Leadership
    final executives = allNodes.where((n) => n.tier == HierarchyTier.executive).toList();
    final OrgHierarchyNode? primaryExecutive = executives.isNotEmpty ? executives.first : null;

    // 3. Departmental hierarchy resolution for nodes without an explicit supervisor
    final Map<String, List<OrgHierarchyNode>> byDept = {};
    for (final node in allNodes) {
      final dept = node.employee.department.trim().isEmpty ? 'General' : node.employee.department.trim();
      byDept.putIfAbsent(dept, () => []).add(node);
    }

    for (final entry in byDept.entries) {
      final deptNodes = entry.value;

      // Also detect if there are junior vs senior designations in the department
      // e.g. "jr.flutter developer" reports to "Flutter Developer" if no other manager exists
      final hasJuniors = deptNodes.any((n) {
        final r = n.employee.role.toLowerCase();
        return r.contains('jr.') || r.contains('junior') || r.contains('trainee') || r.contains('intern');
      });

      if (hasJuniors) {
        // Find senior / lead in the department
        final seniors = deptNodes.where((n) {
          final r = n.employee.role.toLowerCase();
          return !r.contains('jr.') && !r.contains('junior') && !r.contains('trainee') && !r.contains('intern');
        }).toList();

        if (seniors.isNotEmpty) {
          final seniorLead = seniors.first;
          for (final n in deptNodes) {
            final r = n.employee.role.toLowerCase();
            final isJunior = r.contains('jr.') || r.contains('junior') || r.contains('trainee') || r.contains('intern');
            if (isJunior && n.supervisor == null && n != seniorLead) {
              n.supervisor = seniorLead;
              if (!seniorLead.subordinates.contains(n)) seniorLead.subordinates.add(n);
            }
          }
        }
      }

      final managers = deptNodes.where((n) => n.tier == HierarchyTier.manager).toList();
      final leads = deptNodes.where((n) => n.tier == HierarchyTier.lead).toList();
      final members = deptNodes.where((n) => n.tier == HierarchyTier.member).toList();

      // Department managers report to primary executive if one exists and not already set
      for (final m in managers) {
        if (m.supervisor == null && primaryExecutive != null && m != primaryExecutive) {
          m.supervisor = primaryExecutive;
          if (!primaryExecutive.subordinates.contains(m)) primaryExecutive.subordinates.add(m);
        }
      }

      // Department leads report to department manager, or executive
      for (final l in leads) {
        if (l.supervisor == null) {
          if (managers.isNotEmpty) {
            final sup = managers.first;
            l.supervisor = sup;
            if (!sup.subordinates.contains(l)) sup.subordinates.add(l);
          } else if (primaryExecutive != null && l != primaryExecutive) {
            l.supervisor = primaryExecutive;
            if (!primaryExecutive.subordinates.contains(l)) primaryExecutive.subordinates.add(l);
          }
        }
      }

      // Department members report to lead, or manager, or executive
      for (final mem in members) {
        if (mem.supervisor == null) {
          if (leads.isNotEmpty) {
            final sup = leads.first;
            mem.supervisor = sup;
            if (!sup.subordinates.contains(mem)) sup.subordinates.add(mem);
          } else if (managers.isNotEmpty) {
            final sup = managers.first;
            mem.supervisor = sup;
            if (!sup.subordinates.contains(mem)) sup.subordinates.add(mem);
          } else if (primaryExecutive != null && mem != primaryExecutive) {
            mem.supervisor = primaryExecutive;
            if (!primaryExecutive.subordinates.contains(mem)) primaryExecutive.subordinates.add(mem);
          }
        }
      }
    }

    // 4. Elevate tier for nodes that supervise other team members
    for (final node in allNodes) {
      if (node.hasSubordinates && node.tier == HierarchyTier.member) {
        // Promote to Lead so they sit above their reporting subordinates in the UI tree
        node.tier = HierarchyTier.lead;
      }
    }

    return allNodes;
  }

  /// Groups nodes into department hierarchies
  static List<DepartmentHierarchyGroup> groupByDepartment(List<OrgHierarchyNode> nodes) {
    final Map<String, List<OrgHierarchyNode>> byDept = {};
    for (final node in nodes) {
      final dept = node.employee.department.trim().isEmpty ? 'General' : node.employee.department.trim();
      byDept.putIfAbsent(dept, () => []).add(node);
    }

    final List<DepartmentHierarchyGroup> groups = [];
    for (final entry in byDept.entries) {
      final deptNodes = entry.value;

      // Managers: manager tier nodes
      final managers = deptNodes.where((n) => n.tier == HierarchyTier.manager).toList();

      // Leads: lead tier nodes OR nodes who have subordinates in this department
      final leads = deptNodes.where((n) => n.tier == HierarchyTier.lead || (n.hasSubordinates && n.tier != HierarchyTier.manager && n.tier != HierarchyTier.executive)).toList();

      // Members: nodes who report to someone in this department or individual contributors
      final members = deptNodes.where((n) => !managers.contains(n) && !leads.contains(n) && n.tier != HierarchyTier.executive).toList();

      groups.add(DepartmentHierarchyGroup(
        departmentName: entry.key,
        managers: managers,
        leads: leads,
        members: members,
        allNodes: deptNodes,
      ));
    }

    return groups;
  }
}
