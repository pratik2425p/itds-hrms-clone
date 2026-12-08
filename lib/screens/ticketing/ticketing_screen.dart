import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/models/ticket_models.dart';
import 'package:clone_app/services/serverpod_service.dart';
import 'package:clone_app/services/masters_service.dart';
import 'package:clone_app/services/live_notification_service.dart';
import 'package:clone_app/utils/web_file_downloader.dart';
import 'package:clone_app/theme/app_colors.dart';
import 'package:clone_app/widgets/masters_management_dialog.dart';
import 'package:clone_app/widgets/notifications_panel_dialog.dart';
import 'create_ticket_dialog.dart';
import 'ticket_detail_dialog.dart';

class TicketingScreen extends StatefulWidget {
  final String? currentUserCode;
  final VoidCallback? onOpenClientPortal;

  const TicketingScreen({
    super.key,
    this.currentUserCode,
    this.onOpenClientPortal,
  });

  @override
  State<TicketingScreen> createState() => _TicketingScreenState();
}

class _TicketingScreenState extends State<TicketingScreen> {
  bool _isLoading = true;
  List<ClientTicket> _allTickets = [];

  // Active Navigation Tab: 0 = Dashboard, 1 = All Cases, 2 = Case Dashboard, 3 = Developer Case
  int _activeTabIndex = 1;

  // Filter & Search states
  String _searchQuery = '';
  bool _showOnlyPriority = false;
  bool _showOnlyUnassigned = false;
  int _rowsPerPage = 50;
  bool _isKanbanView = false;

  // Top Bar Case Track Controller
  final TextEditingController _caseTrackController = TextEditingController();
  final ScrollController _tableHorizontalController = ScrollController();

  // Live Timer for Ongoing Case
  Timer? _liveTimer;
  Duration _activeCaseElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _loadTickets();
    _liveTimer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    _caseTrackController.dispose();
    _tableHorizontalController.dispose();
    super.dispose();
  }

  void _tick() {
    final active = _activeOngoingTicket;
    if (active != null && active.activeTimerStartTime != null) {
      final diff = DateTime.now().difference(active.activeTimerStartTime!);
      if (mounted) {
        setState(() {
          _activeCaseElapsed = diff.isNegative ? Duration.zero : diff;
        });
      }
    }
  }

  ClientTicket? get _activeOngoingTicket {
    try {
      return _allTickets.firstWhere((t) => t.isTimerRunning);
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadTickets() async {
    setState(() => _isLoading = true);
    final serverList = await ServerpodService().getTickets();

    if (mounted) {
      setState(() {
        _allTickets = serverList;
        _isLoading = false;
      });
      _tick();
    }
  }

  List<ClientTicket> get _currentDisplayTickets {
    var list = List<ClientTicket>.from(_allTickets);

    // Tab 3: Developer Case filter (assigned to current developer or SUDIPSURVE / pratiknikam)
    if (_activeTabIndex == 3) {
      list = list.where((t) {
        final dev = (t.developerName.isNotEmpty ? t.developerName : t.currentOwnerName).toLowerCase();
        final code = t.developerCode.toLowerCase();
        final myCode = (widget.currentUserCode ?? 'ITD001').toLowerCase();
        return dev.contains('pratik') || dev.contains('sudip') || code == myCode || dev.contains('kkot');
      }).toList();
    }

    // Priority filter
    if (_showOnlyPriority) {
      list = list.where((t) => t.priority == 'HIGH' || t.priority == 'CRITICAL' || t.isCritical).toList();
    }

    // Unassigned filter
    if (_showOnlyUnassigned) {
      list = list.where((t) => t.status == 'CREATED' || t.developerName.isEmpty).toList();
    }

    // Search query
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((t) {
        return t.ticketNumber.toLowerCase().contains(q) ||
            t.title.toLowerCase().contains(q) ||
            t.clientName.toLowerCase().contains(q) ||
            t.ticketType.toLowerCase().contains(q) ||
            t.ticketSubType.toLowerCase().contains(q) ||
            t.status.toLowerCase().contains(q) ||
            t.developerName.toLowerCase().contains(q);
      }).toList();
    }

    return list;
  }

  void _openTicketDetail(int ticketId) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => TicketDetailDialog(
        ticketId: ticketId,
        onTicketUpdated: _loadTickets,
      ),
    );
  }

  void _openCreateTicketDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CreateTicketDialog(
        onTicketCreated: _loadTickets,
      ),
    );
  }

  void _openMastersDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => const MastersManagementDialog(),
    );
  }

  void _trackCase() {
    final query = _caseTrackController.text.trim();
    if (query.isEmpty) return;

    final match = _allTickets.firstWhere(
      (t) => t.ticketNumber.toLowerCase() == query.toLowerCase() || t.ticketNumber.contains(query),
      orElse: () => _allTickets.first,
    );

    _openTicketDetail(match.id);
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(d.inHours);
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final activeTicket = _activeOngoingTicket;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Column(
        children: [
          // 1. TOP GLOBAL ITDS BAR (Clean & Minimal)
          _buildTopGlobalBar(),

          // 2. MINIMAL STATUS BANNER (Light Rose / Light Emerald)
          _buildOngoingCaseBanner(activeTicket),

          // 3. MINIMAL SUB NAVIGATION PILL TABS
          _buildSubNavTabs(),

          // 4. MAIN CONTENT VIEW
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: _buildTabContent(),
                  ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // 1. TOP GLOBAL BAR (Clean, Minimal, LogiLead Style)
  // ==============================================================
  Widget _buildTopGlobalBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.cardBorder)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Authentic ITD Brand Logo
            Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.asset(
                  'assets/images/itd_logo.png',
                  height: 32,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Quick Navigation Links
            TextButton(
              onPressed: _openMastersDialog,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                foregroundColor: AppColors.textBody,
              ),
              child: Text(
                'Masters',
                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),
            if (widget.onOpenClientPortal != null)
              TextButton.icon(
                onPressed: widget.onOpenClientPortal,
                icon: const Icon(Icons.domain_rounded, size: 14, color: Color(0xFF2563EB)),
                label: Text(
                  'Client Portal',
                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF2563EB)),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  backgroundColor: const Color(0xFFEFF6FF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
              ),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                foregroundColor: AppColors.textBody,
              ),
              child: Text(
                'Leave Application',
                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(width: 8),

            // CASE TRACK Search Box (Minimal Pill)
            Container(
              width: 140,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: TextField(
                controller: _caseTrackController,
                onSubmitted: (_) => _trackCase(),
                style: GoogleFonts.poppins(fontSize: 11.5),
                decoration: InputDecoration(
                  hintText: 'Case Track...',
                  hintStyle: GoogleFonts.poppins(fontSize: 11, color: AppColors.textLight),
                  prefixIcon: const Icon(Icons.search, size: 14, color: AppColors.textMuted),
                  contentPadding: const EdgeInsets.symmetric(vertical: 7),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 10),

            // User Productivity Pill (Soft Slate)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Pratik Nikam (Productivity)',
                    style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textDark),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Minimal Pastel Badges: HOLD QUEUE & UNASSIGNED
            _buildPastelBadge('Hold Queue: 5', const Color(0xFFFEF3C7), const Color(0xFFB45309)),
            const SizedBox(width: 6),
            _buildPastelBadge('Unassigned: 1', const Color(0xFFE0F2FE), const Color(0xFF0369A1)),
            const SizedBox(width: 8),

            // Live Notification Bell Button
            ListenableBuilder(
              listenable: LiveNotificationService(),
              builder: (context, _) {
                final unread = LiveNotificationService().unreadCount;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined, size: 19, color: Color(0xFF334155)),
                      tooltip: 'Real-time SLA Alerts & Notifications',
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => NotificationsPanelDialog(
                            onSelectTicket: (tNumber) {
                              _caseTrackController.text = tNumber;
                              _trackCase();
                            },
                          ),
                        );
                      },
                      style: IconButton.styleFrom(
                        padding: const EdgeInsets.all(5),
                        minimumSize: const Size(28, 28),
                      ),
                    ),
                    if (unread > 0)
                      Positioned(
                        right: 2,
                        top: 2,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
                          child: Center(
                            child: Text(
                              '$unread',
                              style: GoogleFonts.poppins(fontSize: 8.5, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(width: 4),

            // Updates Button
            OutlinedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All ticket pipelines operating in normal SLA.')),
                );
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                minimumSize: const Size(0, 30),
                side: const BorderSide(color: AppColors.cardBorder),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                'Updates',
                style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textBody),
              ),
            ),
            const SizedBox(width: 6),

            // New Ticket Button
            ElevatedButton.icon(
              onPressed: _openCreateTicketDialog,
              icon: const Icon(Icons.add, size: 13),
              label: Text('New Ticket', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                minimumSize: const Size(0, 30),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPastelBadge(String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(fontSize: 11.5, fontWeight: FontWeight.w600, color: textColor),
      ),
    );
  }

  // ==============================================================
  // 2. ONGOING CASE BANNER (Minimal Soft Surface)
  // ==============================================================
  Widget _buildOngoingCaseBanner(ClientTicket? activeTicket) {
    if (activeTicket != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
        decoration: const BoxDecoration(
          color: Color(0xFFECFDF5),
          border: Border(bottom: BorderSide(color: Color(0xFFA7F3D0))),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFF10B981),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Active Ticket Timer: #${activeTicket.ticketNumber} — ${activeTicket.title}',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF065F46),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '⏱ ${_formatDuration(_activeCaseElapsed)}',
                style: GoogleFonts.poppins(fontSize: 11.5, fontWeight: FontWeight.w700, color: const Color(0xFF047857)),
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () => _openTicketDetail(activeTicket.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF047857),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                elevation: 0,
                minimumSize: const Size(0, 28),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              child: Text('Open Ticket', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 24),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        border: Border(bottom: BorderSide(color: AppColors.cardBorder)),
      ),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: Color(0xFF94A3B8),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'No ongoing active ticket session. Select a case from the list below to begin work.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // 3. SUB NAVIGATION PILL TABS
  // ==============================================================
  Widget _buildSubNavTabs() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.cardBorder)),
      ),
      child: Row(
        children: [
          _buildNavPill(0, 'Dashboard', Icons.grid_view_rounded),
          const SizedBox(width: 8),
          _buildNavPill(1, 'All Cases', Icons.list_alt_rounded),
          const SizedBox(width: 8),
          _buildNavPill(2, 'Case Dashboard', Icons.speed_rounded),
          const SizedBox(width: 8),
          _buildNavPill(3, 'Developer Case', Icons.code_rounded),
        ],
      ),
    );
  }

  Widget _buildNavPill(int index, String label, IconData icon) {
    final isSelected = _activeTabIndex == index;
    return InkWell(
      onTap: () => setState(() => _activeTabIndex = index),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.3) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textBody,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==============================================================
  // 4. MAIN TAB CONTENT ROUTING
  // ==============================================================
  Widget _buildTabContent() {
    switch (_activeTabIndex) {
      case 0:
        return _buildGeneralDashboardView();
      case 1:
        return _buildCasesTableView(isDevOnly: false);
      case 2:
        return _buildCaseDashboardView();
      case 3:
        return _buildCasesTableView(isDevOnly: true);
      default:
        return _buildCasesTableView(isDevOnly: false);
    }
  }

  // ==============================================================
  // TAB 1 & 3: CASES TABLE VIEW (All Cases & Developer Case)
  // ==============================================================
  Widget _buildCasesTableView({required bool isDevOnly}) {
    final tickets = _currentDisplayTickets;
    final totalOpen = _allTickets.where((t) => t.status != 'CLOSED_RESOLVED').length;
    final unassignedCount = _allTickets.where((t) => t.status == 'CREATED' || t.developerName.isEmpty).length;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Badges & Buttons Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (!isDevOnly) ...[
                  // Stat Pill: Open Case Count
                  _buildFilterStatChip('Open Cases', '$totalOpen', AppColors.primary),
                  const SizedBox(width: 8),
                  _buildFilterStatChip('Unassigned', '$unassignedCount', const Color(0xFFF59E0B)),
                  const SizedBox(width: 14),
                ],

                // SHOW PRIORITY CASE Button (Minimal Outlined / Filled Pill)
                _buildFilterToggleButton(
                  label: 'Priority Cases',
                  isActive: _showOnlyPriority,
                  activeColor: const Color(0xFFDC2626),
                  onTap: () => setState(() => _showOnlyPriority = !_showOnlyPriority),
                ),
                const SizedBox(width: 8),

                if (!isDevOnly) ...[
                  // OPEN UNASSIGNED CASE Button
                  _buildFilterToggleButton(
                    label: 'Unassigned Cases',
                    isActive: _showOnlyUnassigned,
                    activeColor: AppColors.primary,
                    onTap: () => setState(() => _showOnlyUnassigned = !_showOnlyUnassigned),
                  ),
                  const SizedBox(width: 8),
                ],

                // EXPORT CSV Button
                OutlinedButton.icon(
                  onPressed: () {
                    WebFileDownloader.exportTicketsToCsv(tickets);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Exported ${tickets.length} ITD cases to CSV successfully!'),
                        backgroundColor: AppColors.presentGreen,
                      ),
                    );
                  },
                  icon: const Icon(Icons.download, size: 15, color: AppColors.textBody),
                  label: Text(
                    'Export CSV',
                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textBody),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.cardBorder),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(width: 12),

                // Table vs Kanban View Switcher
                _buildViewModeSwitcher(),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (_isKanbanView)
            _buildKanbanBoardView(tickets)
          else ...[

          // Search and Show Entries Row
          Row(
            children: [
              // Entries dropdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  border: Border.all(color: AppColors.cardBorder),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _rowsPerPage,
                    style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textDark, fontWeight: FontWeight.w600),
                    items: const [
                      DropdownMenuItem(value: 10, child: Text('10 rows')),
                      DropdownMenuItem(value: 25, child: Text('25 rows')),
                      DropdownMenuItem(value: 50, child: Text('50 rows')),
                      DropdownMenuItem(value: 100, child: Text('100 rows')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _rowsPerPage = v);
                    },
                  ),
                ),
              ),
              const Spacer(),

              // Search Box
              Container(
                width: 280,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  border: Border.all(color: AppColors.cardBorder),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
                  style: GoogleFonts.poppins(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: 'Search by Case No, Title, Client...',
                    hintStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textLight),
                    prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.textMuted),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Minimalist Clean Data Table with Scrollbar
          Scrollbar(
            controller: _tableHorizontalController,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _tableHorizontalController,
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 1480),
                child: Table(
                  border: const TableBorder(
                    horizontalInside: BorderSide(color: Color(0xFFF1F5F9), width: 1),
                    bottom: BorderSide(color: AppColors.cardBorder, width: 1),
                  ),
                  columnWidths: isDevOnly
                      ? const {
                          0: FixedColumnWidth(95),  // CASE NO
                          1: FixedColumnWidth(270), // TITLE
                          2: FixedColumnWidth(55),  // DTD
                          3: FixedColumnWidth(125), // TKT TYPE
                          4: FixedColumnWidth(125), // TKT SUB TYPE
                          5: FixedColumnWidth(145), // CREATED DATE
                          6: FixedColumnWidth(150), // CLIENT
                          7: FixedColumnWidth(150), // STATUS
                          8: FixedColumnWidth(95),  // TOUGHNESS
                          9: FixedColumnWidth(120), // ALLOCATED TO
                        }
                      : const {
                          0: FixedColumnWidth(95),  // CASE NO
                          1: FixedColumnWidth(270), // TITLE
                          2: FixedColumnWidth(55),  // DTD
                          3: FixedColumnWidth(125), // TKT TYPE
                          4: FixedColumnWidth(125), // TKT SUB TYPE
                          5: FixedColumnWidth(145), // CREATED DATE
                          6: FixedColumnWidth(150), // CLIENT
                          7: FixedColumnWidth(150), // STATUS
                          8: FixedColumnWidth(110), // ASSIGNED TO
                          9: FixedColumnWidth(95),  // ADMIN ASSIGNED
                          10: FixedColumnWidth(95), // TESTER ASSIGNED
                          11: FixedColumnWidth(95), // CREATED BY
                        },
                  children: [
                    // Minimal Table Header Row (Light Slate Background)
                    TableRow(
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8FAFC),
                        border: Border(bottom: BorderSide(color: AppColors.cardBorder, width: 1.5)),
                      ),
                      children: isDevOnly
                          ? [
                              _buildTableHeaderCell('CASE NO.'),
                              _buildTableHeaderCell('TITLE', align: TextAlign.left),
                              _buildTableHeaderCell('DTD'),
                              _buildTableHeaderCell('TKT TYPE', align: TextAlign.left),
                              _buildTableHeaderCell('SUB TYPE', align: TextAlign.left),
                              _buildTableHeaderCell('CREATED DATE'),
                              _buildTableHeaderCell('CLIENT', align: TextAlign.left),
                              _buildTableHeaderCell('STATUS'),
                              _buildTableHeaderCell('TOUGHNESS'),
                              _buildTableHeaderCell('ALLOCATED'),
                            ]
                          : [
                              _buildTableHeaderCell('CASE NO.'),
                              _buildTableHeaderCell('TITLE', align: TextAlign.left),
                              _buildTableHeaderCell('DTD'),
                              _buildTableHeaderCell('TKT TYPE', align: TextAlign.left),
                              _buildTableHeaderCell('SUB TYPE', align: TextAlign.left),
                              _buildTableHeaderCell('CREATED DATE'),
                              _buildTableHeaderCell('CLIENT', align: TextAlign.left),
                              _buildTableHeaderCell('STATUS'),
                              _buildTableHeaderCell('ASSIGNED TO'),
                              _buildTableHeaderCell('ADMIN'),
                              _buildTableHeaderCell('TESTER'),
                              _buildTableHeaderCell('CREATED BY'),
                            ],
                    ),

                    // Data Rows (Clean White Background)
                    ...tickets.take(_rowsPerPage).map((t) {
                      return TableRow(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                        ),
                        children: isDevOnly
                            ? [
                                _buildCaseNoCell(t),
                                _buildTitleCell(t),
                                _buildTableCell('${t.dtd}', align: TextAlign.center),
                                _buildTableCell(t.ticketType),
                                _buildTableCell(t.ticketSubType),
                                _buildTableCell(_formatCreatedDate(t.createdAt)),
                                _buildTableCell(t.clientName),
                                _buildStatusPillCell(t),
                                _buildTableCell(t.toughness.isEmpty ? '-' : t.toughness, align: TextAlign.center),
                                _buildTableCell(t.developerName.isNotEmpty ? t.developerName : 'SudipSurve'),
                              ]
                            : [
                                _buildCaseNoCell(t),
                                _buildTitleCell(t),
                                _buildTableCell('${t.dtd}', align: TextAlign.center),
                                _buildTableCell(t.ticketType),
                                _buildTableCell(t.ticketSubType),
                                _buildTableCell(_formatCreatedDate(t.createdAt)),
                                _buildTableCell(t.clientName),
                                _buildStatusPillCell(t),
                                _buildTableCell(t.developerName.isNotEmpty ? t.developerName : 'Unassigned'),
                                _buildTableCell(t.adminAssigned),
                                _buildTableCell(t.testerName.isNotEmpty ? t.testerName : 'Rahul Patil'),
                                _buildTableCell(t.clientName),
                              ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Pagination Footer Text
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Showing 1 to ${tickets.length < _rowsPerPage ? tickets.length : _rowsPerPage} of ${tickets.length} entries',
                style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
              ),
              Text(
                'Total Pipeline: ${_allTickets.length} active tickets',
                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textLight),
              ),
            ],
          ),
          ],
        ],
      ),
    );
  }

  Widget _buildViewModeSwitcher() {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cardBorder),
      ),
      padding: const EdgeInsets.all(2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildViewModeOption(
            icon: Icons.table_chart_rounded,
            label: 'Table',
            isSelected: !_isKanbanView,
            onTap: () => setState(() => _isKanbanView = false),
          ),
          _buildViewModeOption(
            icon: Icons.view_kanban_rounded,
            label: 'Kanban',
            isSelected: _isKanbanView,
            onTap: () => setState(() => _isKanbanView = true),
          ),
        ],
      ),
    );
  }

  Widget _buildViewModeOption({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.textDark : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKanbanBoardView(List<ClientTicket> tickets) {
    final newTickets = tickets.where((t) => t.status.contains('NEW') || t.status.contains('CREATED')).toList();
    final assignedTickets = tickets.where((t) => t.status.contains('ASSIGNED')).toList();
    final devTickets = tickets.where((t) => t.status.contains('DEV') || t.status.contains('PROGRESS')).toList();
    final qaTickets = tickets.where((t) => t.status.contains('TEST')).toList();
    final deployedTickets = tickets.where((t) => t.status.contains('DEPLOY')).toList();
    final resolvedTickets = tickets.where((t) => t.status.contains('DONE') || t.status.contains('RESOLVED') || t.status.contains('CLOSED')).toList();

    return Container(
      margin: const EdgeInsets.only(top: 14),
      height: 640,
      child: Scrollbar(
        thumbVisibility: true,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildKanbanColumn('Backlog / New', newTickets, const Color(0xFF64748B), 'ASSIGNED'),
              const SizedBox(width: 14),
              _buildKanbanColumn('Assigned', assignedTickets, const Color(0xFF0284C7), 'DEV_IN_PROGRESS'),
              const SizedBox(width: 14),
              _buildKanbanColumn('In Development', devTickets, const Color(0xFFD97706), 'QA_TESTING'),
              const SizedBox(width: 14),
              _buildKanbanColumn('QA Testing', qaTickets, const Color(0xFF9333EA), 'DEPLOYED_STAGING'),
              const SizedBox(width: 14),
              _buildKanbanColumn('Deployed / Staging', deployedTickets, const Color(0xFF4F46E5), 'CLOSED_RESOLVED'),
              const SizedBox(width: 14),
              _buildKanbanColumn('Closed / Resolved', resolvedTickets, const Color(0xFF10B981), null),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKanbanColumn(String title, List<ClientTicket> columnTickets, Color headerColor, String? nextStage) {
    return Container(
      width: 290,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          // Column Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: headerColor.withValues(alpha: 0.2), width: 1.5)),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: headerColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: headerColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${columnTickets.length}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: headerColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Cards List
          Expanded(
            child: columnTickets.isEmpty
                ? Center(
                    child: Text(
                      'No cases in this stage',
                      style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: columnTickets.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => _buildKanbanCard(columnTickets[i], nextStage),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildKanbanCard(ClientTicket ticket, String? nextStage) {
    Color priorityColor = const Color(0xFF10B981);
    if (ticket.priority.contains('CRITICAL')) {
      priorityColor = const Color(0xFFDC2626);
    } else if (ticket.priority.contains('HIGH')) {
      priorityColor = const Color(0xFFEA580C);
    } else if (ticket.priority.contains('MEDIUM')) {
      priorityColor = const Color(0xFFD97706);
    }

    return InkWell(
      onTap: () => _openTicketDetail(ticket.id),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#${ticket.ticketNumber}',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: priorityColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: priorityColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    ticket.priority,
                    style: GoogleFonts.poppins(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: priorityColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Title
            Text(
              ticket.title,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),

            // Client & module tag
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    ticket.clientName.length > 20 ? '${ticket.clientName.substring(0, 18)}...' : ticket.clientName,
                    style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textMuted),
                  ),
                ),
                if (ticket.module.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      ticket.module,
                      style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textMuted),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // Live SLA Countdown
            _buildSlaCountdownBadge(ticket),
            const SizedBox(height: 10),

            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 8),

            // Footer: Assignee & Stage advance button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 10,
                      backgroundColor: AppColors.primaryLight,
                      child: Text(
                        (ticket.developerName.isNotEmpty ? ticket.developerName[0] : 'U').toUpperCase(),
                        style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      ticket.developerName.isNotEmpty ? ticket.developerName : 'Unassigned',
                      style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textBody),
                    ),
                  ],
                ),
                if (nextStage != null)
                  InkWell(
                    onTap: () => _advanceTicketStatus(ticket, nextStage),
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Advance',
                            style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFF2563EB)),
                          ),
                          const SizedBox(width: 2),
                          const Icon(Icons.arrow_forward_rounded, size: 10, color: Color(0xFF2563EB)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _advanceTicketStatus(ClientTicket ticket, String nextStatus) async {
    final res = await ServerpodService().updateTicketStatus(
      ticketId: ticket.id,
      newStatus: nextStatus,
    );

    if (res['success'] == true) {
      LiveNotificationService().addNotification(
        title: 'Stage Advanced',
        message: 'Ticket #${ticket.ticketNumber} moved to $nextStatus.',
        ticketNumber: ticket.ticketNumber,
        type: NotificationType.statusChange,
      );
      _loadTickets();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ticket #${ticket.ticketNumber} moved to $nextStatus'),
          backgroundColor: AppColors.presentGreen,
        ),
      );
    }
  }

  Widget _buildSlaCountdownBadge(ClientTicket t) {
    if (t.status.contains('DONE') || t.status.contains('RESOLVED') || t.status.contains('CLOSED')) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0xFFA7F3D0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_rounded, size: 10, color: Color(0xFF059669)),
            const SizedBox(width: 3),
            Text(
              'SLA Met',
              style: GoogleFonts.poppins(fontSize: 9.5, fontWeight: FontWeight.w600, color: const Color(0xFF059669)),
            ),
          ],
        ),
      );
    }

    int targetHours = 8;
    final clients = MastersService().clients;
    final matchedClient = clients.where((c) => c.name.toLowerCase().contains(t.clientName.toLowerCase())).firstOrNull;
    if (matchedClient != null) {
      targetHours = matchedClient.slaHours;
    } else if (t.priority.contains('CRITICAL')) {
      targetHours = 4;
    } else if (t.priority.contains('HIGH')) {
      targetHours = 8;
    } else if (t.priority.contains('MEDIUM')) {
      targetHours = 24;
    } else {
      targetHours = 48;
    }

    final deadline = t.createdAt.add(Duration(hours: targetHours));
    final diff = deadline.difference(DateTime.now());

    final isBreached = diff.isNegative;
    final totalMinutes = diff.abs().inMinutes;
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;

    if (isBreached) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 10, color: Color(0xFFDC2626)),
            const SizedBox(width: 3),
            Text(
              'Breached +${h}h ${m}m',
              style: GoogleFonts.poppins(fontSize: 9.5, fontWeight: FontWeight.w700, color: const Color(0xFFDC2626)),
            ),
          ],
        ),
      );
    } else if (diff.inMinutes <= 60) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0xFFFDE68A)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.timer_outlined, size: 10, color: Color(0xFFD97706)),
            const SizedBox(width: 3),
            Text(
              '${m}m left',
              style: GoogleFonts.poppins(fontSize: 9.5, fontWeight: FontWeight.w700, color: const Color(0xFFD97706)),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0xFFBFDBFE)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.access_time_rounded, size: 10, color: Color(0xFF2563EB)),
            const SizedBox(width: 3),
            Text(
              '${h}h ${m}m left',
              style: GoogleFonts.poppins(fontSize: 9.5, fontWeight: FontWeight.w600, color: const Color(0xFF2563EB)),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildFilterStatChip(String label, String count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textDark),
          ),
          Text(
            count,
            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterToggleButton({
    required String label,
    required bool isActive,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? activeColor.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? activeColor : AppColors.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? Icons.check_circle : Icons.circle_outlined,
              size: 14,
              color: isActive ? activeColor : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? activeColor : AppColors.textBody,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==============================================================
  // TAB 2: CASE DASHBOARD VIEW (Minimal Profile & Stats)
  // ==============================================================
  Widget _buildCaseDashboardView() {
    return Column(
      children: [
        // User Profile Card
        Container(
          width: 800,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Developer Workload & Attendance Profile',
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark),
              ),
              const SizedBox(height: 4),
              Text(
                'Current active engineer session, hold timers, and productivity metrics.',
                style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),
              _buildCaseDashRow('Name', 'pratiknikam', isDropdown: true),
              const Divider(height: 24, color: Color(0xFFF1F5F9)),
              _buildCaseDashRow('Role', 'DEVELOPER'),
              const Divider(height: 24, color: Color(0xFFF1F5F9)),
              _buildCaseDashRow('Login Time', '24/10/2026 02:22 PM'),
              const Divider(height: 24, color: Color(0xFFF1F5F9)),
              _buildCaseDashRow('Hold Queue Time', '00:00:00'),
              const Divider(height: 24, color: Color(0xFFF1F5F9)),
              _buildCaseDashRow('Total Aux', '00:00:00'),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Ticket Status Breakdown Table
        Container(
          width: 800,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ticket Status Workload Summary',
                      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.download, size: 14, color: AppColors.textBody),
                      label: Text('Export Summary', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textBody)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.cardBorder),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                  ],
                ),
              ),
              Table(
                border: const TableBorder(
                  horizontalInside: BorderSide(color: Color(0xFFF1F5F9), width: 1),
                  top: BorderSide(color: AppColors.cardBorder, width: 1),
                ),
                children: [
                  TableRow(
                    decoration: const BoxDecoration(color: Color(0xFFF8FAFC)),
                    children: [
                      _buildTableHeaderCell('TICKET STATUS', align: TextAlign.left),
                      _buildTableHeaderCell('NORMAL'),
                      _buildTableHeaderCell('PRIORITY'),
                      _buildTableHeaderCell('TOTAL CASES'),
                    ],
                  ),
                  _buildSummaryTableRow('DEVELOPMENT IN PROGRESS', '2', '1', '3'),
                  _buildSummaryTableRow('HOLD', '4', '2', '6'),
                  _buildSummaryTableRow('DEVELOPMENT', '2', '0', '2'),
                  _buildSummaryTableRow('PULL REQUEST RAISED', '1', '1', '2'),
                  _buildSummaryTableRow('TEST FAILED', '1', '0', '1'),
                  _buildSummaryTableRow('TOTAL', '10', '4', '14', isBold: true),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCaseDashRow(String label, String value, {bool isDropdown = false}) {
    return Row(
      children: [
        SizedBox(
          width: 180,
          child: Text(
            label,
            style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textMuted),
          ),
        ),
        Expanded(
          child: isDropdown
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    border: Border.all(color: AppColors.cardBorder),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark)),
                      const Icon(Icons.arrow_drop_down, size: 20, color: AppColors.textMuted),
                    ],
                  ),
                )
              : Text(
                  value,
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark),
                ),
        ),
      ],
    );
  }

  TableRow _buildSummaryTableRow(String status, String normal, String priority, String total, {bool isBold = false}) {
    return TableRow(
      decoration: BoxDecoration(
        color: isBold ? const Color(0xFFF8FAFC) : Colors.white,
      ),
      children: [
        _buildTableCell(status, isBold: isBold),
        _buildTableCell(normal, align: TextAlign.center, isBold: isBold),
        _buildTableCell(priority, align: TextAlign.center, isBold: isBold),
        _buildTableCell(total, align: TextAlign.center, isBold: isBold),
      ],
    );
  }

  // ==============================================================
  // TAB 0: GENERAL OVERVIEW DASHBOARD
  // ==============================================================
  Widget _buildGeneralDashboardView() {
    final devCount = _allTickets.where((t) => t.status.contains('DEV')).length;
    final holdCount = _allTickets.where((t) => t.status.contains('HOLD')).length;
    final qaCount = _allTickets.where((t) => t.status.contains('TEST')).length;
    final resolvedCount = _allTickets.where((t) => t.status.contains('RESOLVED') || t.status.contains('CLOSED')).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildStatCard('All Open Cases', '${_allTickets.length}', AppColors.primary, Icons.assignment_outlined),
            const SizedBox(width: 14),
            _buildStatCard('Dev In Progress', '$devCount', const Color(0xFFDC2626), Icons.code_rounded),
            const SizedBox(width: 14),
            _buildStatCard('Hold Queue', '$holdCount', const Color(0xFFD97706), Icons.pause_circle_outline),
            const SizedBox(width: 14),
            _buildStatCard('QA Testing Queue', '$qaCount', const Color(0xFF0284C7), Icons.bug_report_outlined),
            const SizedBox(width: 14),
            _buildStatCard('Closed / Resolved', '$resolvedCount', const Color(0xFF10B981), Icons.check_circle_outline),
          ],
        ),
        const SizedBox(height: 20),
        _buildCasesTableView(isDevOnly: false),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cardBorder),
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
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                  Text(label, style: GoogleFonts.poppins(fontSize: 11.5, color: AppColors.textMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==============================================================
  // TABLE CELLS & FORMATTERS (Minimal & Modern)
  // ==============================================================
  Widget _buildTableHeaderCell(String text, {TextAlign align = TextAlign.center}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Text(
        text,
        textAlign: align,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.textMuted,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildTableCell(String text, {TextAlign align = TextAlign.left, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Text(
        text,
        textAlign: align,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  Widget _buildCaseNoCell(ClientTicket t) {
    return InkWell(
      onTap: () => _openTicketDetail(t.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Text(
          t.ticketNumber,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1D4ED8),
            decoration: TextDecoration.underline,
            decorationColor: const Color(0xFF93C5FD),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleCell(ClientTicket t) {
    return InkWell(
      onTap: () => _openTicketDetail(t.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              t.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: t.isCritical ? FontWeight.w700 : FontWeight.w500,
                color: t.isCritical ? const Color(0xFFB91C1C) : AppColors.textDark,
                height: 1.35,
              ),
            ),
            if (t.isCritical) ...[
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: const Color(0xFFFCA5A5), width: 0.5),
                ),
                child: Text(
                  'CRITICAL SLA',
                  style: GoogleFonts.poppins(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFDC2626),
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPillCell(ClientTicket t) {
    final statusText = t.itdsStatus;
    final color = t.statusColor;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withValues(alpha: 0.25)),
              ),
              child: Text(
                statusText,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: color,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            const SizedBox(height: 3),
            _buildSlaCountdownBadge(t),
          ],
        ),
      ),
    );
  }

  String _formatCreatedDate(DateTime dt) {
    final local = dt.toLocal();
    final months = ['01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12'];
    final hour = local.hour > 12 ? local.hour - 12 : (local.hour == 0 ? 12 : local.hour);
    final ampm = local.hour >= 12 ? 'PM' : 'AM';
    final minuteStr = local.minute.toString().padLeft(2, '0');
    final dayStr = local.day.toString().padLeft(2, '0');
    return '$dayStr-${months[local.month - 1]}-${local.year} $hour:$minuteStr $ampm';
  }
}

