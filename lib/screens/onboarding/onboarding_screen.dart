import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/services/auth_service.dart';
import 'package:clone_app/services/serverpod_service.dart';
import 'package:clone_app/theme/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  List<OnboardingTask> _tasks = [];
  bool _isLoading = true;
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    try {
      final isAdminOrMgr = AuthService().canReviewApprovals;
      final res = await ServerpodService().client.hrms.getOnboardingTasks(
            employeeCode: isAdminOrMgr ? null : AuthService().employeeCode,
            flowType: _filter == 'All' ? null : _filter,
          );
      if (mounted) {
        setState(() {
          _tasks = res;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showAddTaskDialog() async {
    final empCodeCtrl = TextEditingController();
    final empNameCtrl = TextEditingController();
    final titleCtrl = TextEditingController();
    String flowType = 'Onboarding';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text('Add Checklist Task',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: flowType,
                  decoration: const InputDecoration(labelText: 'Flow Type'),
                  items: const [
                    DropdownMenuItem(
                        value: 'Onboarding', child: Text('Onboarding')),
                    DropdownMenuItem(
                        value: 'Offboarding', child: Text('Offboarding')),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlgState(() => flowType = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: empCodeCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Employee Code *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: empNameCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Employee Name *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Task Title *'),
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
                if (empCodeCtrl.text.trim().isEmpty ||
                    titleCtrl.text.trim().isEmpty) {
                  return;
                }
                Navigator.pop(ctx);
                await ServerpodService().client.hrms.createOnboardingTask(
                      employeeCode: empCodeCtrl.text.trim(),
                      employeeName: empNameCtrl.text.trim().isEmpty
                          ? empCodeCtrl.text.trim()
                          : empNameCtrl.text.trim(),
                      flowType: flowType,
                      taskTitle: titleCtrl.text.trim(),
                      assignedTo: AuthService().displayName,
                    );
                _loadTasks();
              },
              child: const Text('Add Task'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleTask(OnboardingTask task, bool? value) async {
    if (task.id == null || value == null) return;
    await ServerpodService().client.hrms.toggleOnboardingTask(
          taskId: task.id!,
          isCompleted: value,
        );
    _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    final canAdd = AuthService().canReviewApprovals;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              Text('Onboarding & Offboarding',
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<String>(
                    value: _filter,
                    items: const [
                      DropdownMenuItem(value: 'All', child: Text('All')),
                      DropdownMenuItem(
                          value: 'Onboarding', child: Text('Onboarding')),
                      DropdownMenuItem(
                          value: 'Offboarding', child: Text('Offboarding')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        setState(() => _filter = v);
                        _loadTasks();
                      }
                    },
                  ),
                  if (canAdd) ...[
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _showAddTaskDialog,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Task'),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _tasks.isEmpty
                    ? const Center(child: Text('No checklist tasks found.'))
                    : ListView.separated(
                        itemCount: _tasks.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final t = _tasks[index];
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: CheckboxListTile(
                              value: t.isCompleted,
                              onChanged: (v) => _toggleTask(t, v),
                              title: Text(
                                t.taskTitle,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  decoration: t.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Text(
                                '${t.employeeName} (${t.employeeCode}) • ${t.flowType}',
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.textSecondary),
                              ),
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
