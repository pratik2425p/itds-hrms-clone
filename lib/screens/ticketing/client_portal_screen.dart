import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/models/ticket_models.dart';
import 'package:clone_app/services/serverpod_service.dart';
import 'package:clone_app/services/masters_service.dart';
import 'package:clone_app/theme/app_colors.dart';
import 'create_ticket_dialog.dart';
import 'ticket_detail_dialog.dart';

class ClientPortalScreen extends StatefulWidget {
  final VoidCallback onBackToInternal;

  const ClientPortalScreen({
    super.key,
    required this.onBackToInternal,
  });

  @override
  State<ClientPortalScreen> createState() => _ClientPortalScreenState();
}

class _ClientPortalScreenState extends State<ClientPortalScreen> {
  final _mastersService = MastersService();
  late String _selectedClientName;
  bool _isLoading = true;
  List<ClientTicket> _tickets = [];
  String _selectedFilter = 'ALL';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final clients = _mastersService.clients;
    _selectedClientName = clients.isNotEmpty ? clients.first.name : 'Tata Motors Commercial Vehicles';
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    setState(() => _isLoading = true);
    final all = await ServerpodService().getTickets();

    if (mounted) {
      setState(() {
        _tickets = all;
        _isLoading = false;
      });
    }
  }

  List<ClientTicket> get _filteredTickets {
    return _tickets.where((t) {
      // Filter by selected client
      final matchesClient = t.clientName.toLowerCase().contains(_selectedClientName.toLowerCase()) ||
          _selectedClientName.toLowerCase().contains(t.clientName.toLowerCase());

      // Filter by status tab
      bool matchesStatus = true;
      if (_selectedFilter == 'OPEN') {
        matchesStatus = t.status.contains('NEW') || t.status.contains('ASSIGNED');
      } else if (_selectedFilter == 'IN_PROGRESS') {
        matchesStatus = t.status.contains('DEV') || t.status.contains('PROGRESS');
      } else if (_selectedFilter == 'TESTING') {
        matchesStatus = t.status.contains('TEST');
      } else if (_selectedFilter == 'DONE') {
        matchesStatus = t.status.contains('DONE') || t.status.contains('RESOLVED') || t.status.contains('DEPLOY');
      }

      // Filter by search query
      final matchesQuery = _searchQuery.isEmpty ||
          t.ticketNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          t.title.toLowerCase().contains(_searchQuery.toLowerCase());

      return matchesClient && matchesStatus && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final clients = _mastersService.clients;
    final filtered = _filteredTickets;

    final totalCount = _tickets.where((t) => t.clientName.toLowerCase().contains(_selectedClientName.toLowerCase())).length;
    final inProgressCount = _tickets.where((t) => t.clientName.toLowerCase().contains(_selectedClientName.toLowerCase()) && (t.status.contains('DEV') || t.status.contains('PROGRESS'))).length;
    final inTestingCount = _tickets.where((t) => t.clientName.toLowerCase().contains(_selectedClientName.toLowerCase()) && t.status.contains('TEST')).length;
    final doneCount = _tickets.where((t) => t.clientName.toLowerCase().contains(_selectedClientName.toLowerCase()) && (t.status.contains('DONE') || t.status.contains('DEPLOY'))).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          // Client Portal Top Header
          _buildHeader(clients),

          // Main Scrollable Dashboard Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Welcome Banner & Quick Action
                        _buildWelcomeBanner(),
                        const SizedBox(height: 24),

                        // Stats Grid Cards
                        _buildStatsRow(
                          total: totalCount,
                          inProgress: inProgressCount,
                          testing: inTestingCount,
                          done: doneCount,
                        ),
                        const SizedBox(height: 28),

                        // Active Tickets Management Container
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Filter & Search Controls Bar
                              _buildFiltersBar(),
                              const Divider(height: 1, color: Color(0xFFE2E8F0)),

                              // Tickets List
                              filtered.isEmpty
                                  ? Padding(
                                      padding: const EdgeInsets.all(48),
                                      child: Center(
                                        child: Column(
                                          children: [
                                            Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade400),
                                            const SizedBox(height: 12),
                                            Text(
                                              'No tickets found in this view',
                                              style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : ListView.separated(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: filtered.length,
                                      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                                      itemBuilder: (context, index) {
                                        final ticket = filtered[index];
                                        return _buildClientTicketTile(ticket);
                                      },
                                    ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // Header Bar
  Widget _buildHeader(List<ClientCompanyMaster> clients) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        border: Border(bottom: BorderSide(color: Color(0xFF1E293B))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.asset(
                    'assets/images/itd_logo.png',
                    height: 36,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0369A1).withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF0284C7)),
                ),
                child: Text(
                  'CLIENT SERVICE DESK',
                  style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF7DD3FC), letterSpacing: 0.8),
                ),
              ),
            ],
          ),
          Row(
            children: [
              // Client Account Switcher Dropdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedClientName,
                    dropdownColor: const Color(0xFF1E293B),
                    style: GoogleFonts.poppins(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.white),
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
                    items: clients.map((c) {
                      return DropdownMenuItem<String>(
                        value: c.name,
                        child: Text(c.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedClientName = val);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Switch to Internal Portal Button
              OutlinedButton.icon(
                onPressed: widget.onBackToInternal,
                icon: const Icon(Icons.exit_to_app, size: 15, color: Colors.white70),
                label: Text('Employee Portal', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF475569)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Welcome Banner
  Widget _buildWelcomeBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0284C7).withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enterprise SLA Support & Incident Desk',
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                'Dedicated 24/7 technical hotline and development tracking for $_selectedClientName',
                style: GoogleFonts.poppins(fontSize: 12.5, color: const Color(0xFFE0F2FE)),
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: () => _openCreateTicketModal(),
            icon: const Icon(Icons.add, size: 16),
            label: Text('Raise New Ticket', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF0369A1),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  // Stats Cards Row
  Widget _buildStatsRow({required int total, required int inProgress, required int testing, required int done}) {
    return Row(
      children: [
        _buildStatCard('Total Cases', total.toString(), Icons.assignment_outlined, const Color(0xFF64748B), const Color(0xFFF1F5F9)),
        const SizedBox(width: 16),
        _buildStatCard('In Development', inProgress.toString(), Icons.code_rounded, const Color(0xFF2563EB), const Color(0xFFEFF6FF)),
        const SizedBox(width: 16),
        _buildStatCard('In QA Testing', testing.toString(), Icons.bug_report_outlined, const Color(0xFFD97706), const Color(0xFFFEF3C7)),
        const SizedBox(width: 16),
        _buildStatCard('Resolved / Deployed', done.toString(), Icons.check_circle_outline, const Color(0xFF059669), const Color(0xFFECFDF5)),
        const SizedBox(width: 16),
        _buildStatCard('SLA Compliance', '98.5%', Icons.verified_outlined, const Color(0xFF7C3AED), const Color(0xFFF5F3FF)),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                Text(label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textMuted)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Filter Bar
  Widget _buildFiltersBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _buildTabFilter('ALL', 'All Cases'),
              const SizedBox(width: 8),
              _buildTabFilter('IN_PROGRESS', 'In Development'),
              const SizedBox(width: 8),
              _buildTabFilter('TESTING', 'In QA Testing'),
              const SizedBox(width: 8),
              _buildTabFilter('DONE', 'Resolved'),
            ],
          ),
          SizedBox(
            width: 240,
            height: 36,
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              style: GoogleFonts.poppins(fontSize: 12),
              decoration: InputDecoration(
                hintText: 'Search tickets...',
                hintStyle: GoogleFonts.poppins(fontSize: 11.5, color: AppColors.textMuted),
                prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.textMuted),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabFilter(String code, String label) {
    final isSelected = _selectedFilter == code;
    return InkWell(
      onTap: () => setState(() => _selectedFilter = code),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  // Client Ticket Tile with Visual Pipeline
  Widget _buildClientTicketTile(ClientTicket ticket) {
    int stageIndex = 0;
    if (ticket.status.contains('NEW')) {
      stageIndex = 0;
    } else if (ticket.status.contains('ASSIGNED')) {
      stageIndex = 1;
    } else if (ticket.status.contains('DEV') || ticket.status.contains('PROGRESS')) {
      stageIndex = 2;
    } else if (ticket.status.contains('TEST')) {
      stageIndex = 3;
    } else if (ticket.status.contains('DEPLOY')) {
      stageIndex = 4;
    } else if (ticket.status.contains('DONE') || ticket.status.contains('RESOLVED')) {
      stageIndex = 5;
    }

    return InkWell(
      onTap: () {
        showDialog(
          context: context,
          builder: (ctx) => TicketDetailDialog(
            ticketId: ticket.id,
            onTicketUpdated: () => _loadTickets(),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Text(
                        '#${ticket.ticketNumber}',
                        style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      ticket.title,
                      style: GoogleFonts.poppins(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textDark),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: ticket.priority == 'CRITICAL'
                        ? const Color(0xFFFEE2E2)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    ticket.priority,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: ticket.priority == 'CRITICAL' ? const Color(0xFFDC2626) : const Color(0xFFB45309),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              ticket.description,
              style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF64748B)),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 14),

            // Visual Pipeline Tracker
            _buildPipelineTracker(stageIndex),
          ],
        ),
      ),
    );
  }

  Widget _buildPipelineTracker(int currentStage) {
    final stages = [
      '1. Created',
      '2. Assigned',
      '3. In Development',
      '4. QA Testing',
      '5. Deployed',
      '6. Resolved',
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: stages.asMap().entries.map((entry) {
          final idx = entry.key;
          final title = entry.value;
          final isCompleted = idx <= currentStage;
          final isCurrent = idx == currentStage;

          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                            size: 15,
                            color: isCurrent
                                ? const Color(0xFF0284C7)
                                : isCompleted
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              title,
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                                color: isCurrent
                                    ? const Color(0xFF0284C7)
                                    : isCompleted
                                        ? const Color(0xFF0F172A)
                                        : const Color(0xFF94A3B8),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: isCompleted ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
                if (idx < stages.length - 1)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(Icons.chevron_right, size: 14, color: Color(0xFFCBD5E1)),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _openCreateTicketModal() {
    showDialog(
      context: context,
      builder: (ctx) => CreateTicketDialog(
        onTicketCreated: () {
          _loadTickets();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Support ticket logged with SLA countdown timer active!'),
              backgroundColor: Color(0xFF059669),
            ),
          );
        },
      ),
    );
  }
}
