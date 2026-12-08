import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:clone_app/theme/admin_colors.dart';

class AdminTicketingOverviewScreen extends StatefulWidget {
  const AdminTicketingOverviewScreen({super.key});

  @override
  State<AdminTicketingOverviewScreen> createState() => _AdminTicketingOverviewScreenState();
}

class _AdminTicketingOverviewScreenState extends State<AdminTicketingOverviewScreen> {
  String _activeFilter = 'ALL';

  final List<AdminClientSlaModel> _clientSlas = [];
  final List<AdminDeveloperWorkloadModel> _developers = [];
  final List<AdminActiveTicketAlert> _activeAlerts = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Official ITD Logo Brand Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/itd_logo.png',
                      height: 44,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ITD Operations & SLA Command Center',
                          style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AdminColors.navyPrimary,
                          ),
                        ),
                        Text(
                          'Intelligent Technology Development • Corporate Client SLA Governance & Velocity Tracking',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: AdminColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Top Executive Summary Metrics Banner
            _buildExecutiveKpiCards(),
            const SizedBox(height: 24),

            // Middle Section: Client SLA Compliance & Developer Velocity
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 1100) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildClientSlaOverviewCard(),
                      const SizedBox(height: 20),
                      _buildDeveloperWorkloadCard(),
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 55,
                      child: _buildClientSlaOverviewCard(),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      flex: 45,
                      child: _buildDeveloperWorkloadCard(),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // Bottom Section: Live Active SLA Alert & Escalations Queue
            _buildActiveAlertsQueue(),
          ],
        ),
      ),
    );
  }

  Widget _buildExecutiveKpiCards() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 900;

        final cards = [
          _buildKpiCard(
            title: 'Total Cases Pipeline',
            value: '0',
            subtitle: '0 Resolved • 0 Active',
            icon: Icons.confirmation_number_rounded,
            color: AdminColors.primaryBlue,
          ),
          _buildKpiCard(
            title: 'Overall SLA Compliance',
            value: '100%',
            subtitle: 'Contract Target: ≥95.0%',
            icon: Icons.verified_user_rounded,
            color: AdminColors.statusPresent,
          ),
          _buildKpiCard(
            title: 'Avg. Resolution Time',
            value: '0.0 hrs',
            subtitle: 'No completed cases',
            icon: Icons.speed_rounded,
            color: AdminColors.royalIndigo,
          ),
          _buildKpiCard(
            title: 'Critical Escalations',
            value: '0 Cases',
            subtitle: 'All queues healthy',
            icon: Icons.warning_amber_rounded,
            color: AdminColors.statusAbsent,
          ),
        ];

        if (isCompact) {
          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: cards
                .map(
                  (c) => SizedBox(
                    width: (constraints.maxWidth - 16) / 2 > 240
                        ? (constraints.maxWidth - 16) / 2
                        : constraints.maxWidth,
                    child: c,
                  ),
                )
                .toList(),
          );
        }

        return Row(
          children: [
            Expanded(child: cards[0]),
            const SizedBox(width: 16),
            Expanded(child: cards[1]),
            const SizedBox(width: 16),
            Expanded(child: cards[2]),
            const SizedBox(width: 16),
            Expanded(child: cards[3]),
          ],
        );
      },
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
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
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AdminColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AdminColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: AdminColors.textLight,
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

  Widget _buildClientSlaOverviewCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Corporate Client SLA Contracts',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AdminColors.textDark,
                      ),
                    ),
                    Text(
                      'Agreed turnaround SLAs, active loads & compliance benchmark',
                      style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AdminColors.surfaceLight,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AdminColors.border),
                ),
                child: Text(
                  '${_clientSlas.length} Enterprise Accounts',
                  style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AdminColors.textBody),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          if (_clientSlas.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Column(
                  children: [
                    const Icon(Icons.business_center_outlined, color: AdminColors.textLight, size: 36),
                    const SizedBox(height: 10),
                    Text(
                      'No corporate client SLA contracts found',
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Contracts and SLAs will appear here as client accounts are onboarded.',
                      style: GoogleFonts.poppins(fontSize: 11.5, color: AdminColors.textMuted),
                    ),
                  ],
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 500),
                child: Table(
                  columnWidths: const {
                    0: FlexColumnWidth(3.5),
                    1: FlexColumnWidth(1.2),
                    2: FlexColumnWidth(1.2),
                    3: FlexColumnWidth(1.4),
                    4: FlexColumnWidth(1.6),
                  },
                  children: [
                    TableRow(
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: AdminColors.border, width: 1.5)),
                      ),
                      children: [
                        _buildTableHeadCell('CLIENT ENTERPRISE'),
                        _buildTableHeadCell('TARGET SLA'),
                        _buildTableHeadCell('ACTIVE'),
                        _buildTableHeadCell('AVG TIME'),
                        _buildTableHeadCell('COMPLIANCE'),
                      ],
                    ),
                    ..._clientSlas.map((c) {
                      return TableRow(
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: AdminColors.borderLight)),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              c.clientName,
                              style: GoogleFonts.poppins(fontSize: 12.5, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              '${c.contractedSlaHours}h',
                              style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textBody),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AdminColors.primaryBlue.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${c.openCases} Open',
                                style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: AdminColors.primaryBlue),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              '${c.avgResolutionHours} hrs',
                              style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textBody),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                Icon(Icons.check_circle, size: 14, color: c.statusColor),
                                const SizedBox(width: 4),
                                Text(
                                  '${c.complianceRate}%',
                                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: c.statusColor),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDeveloperWorkloadCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Developer Velocity & Timers',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AdminColors.textDark,
                      ),
                    ),
                    Text(
                      'Active engineers, live task elapsed & monthly output',
                      style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.bolt_rounded, color: AdminColors.accentOrange, size: 20),
            ],
          ),
          const SizedBox(height: 16),

          if (_developers.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Column(
                  children: [
                    const Icon(Icons.timer_outlined, color: AdminColors.textLight, size: 36),
                    const SizedBox(height: 10),
                    Text(
                      'No active developer timers running',
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Live task timers and developer velocity metrics will display here.',
                      style: GoogleFonts.poppins(fontSize: 11.5, color: AdminColors.textMuted),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._developers.map((dev) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AdminColors.border),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AdminColors.primaryBlue.withValues(alpha: 0.12),
                      child: Text(
                        dev.name.isNotEmpty ? dev.name[0] : 'D',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AdminColors.primaryBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                dev.name,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AdminColors.textDark,
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (dev.isTimerRunning)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECFDF5),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: const Color(0xFFA7F3D0)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.play_arrow_rounded, size: 10, color: Color(0xFF059669)),
                                      const SizedBox(width: 2),
                                      Text(
                                        dev.activeElapsed,
                                        style: GoogleFonts.poppins(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF059669),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          Text(
                            dev.currentTicket,
                            style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${dev.resolvedThisMonth} Done',
                          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: AdminColors.statusPresent),
                        ),
                        Text(
                          '${dev.activeCases} Active',
                          style: GoogleFonts.poppins(fontSize: 10.5, color: AdminColors.textLight),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildActiveAlertsQueue() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.crisis_alert_rounded, color: AdminColors.statusAbsent, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Live SLA Watchlist & Critical Escalations',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AdminColors.textDark,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  _buildAlertFilterTab('ALL'),
                  const SizedBox(width: 6),
                  _buildAlertFilterTab('NEAR BREACH'),
                  const SizedBox(width: 6),
                  _buildAlertFilterTab('CRITICAL'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_activeAlerts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Column(
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, color: AdminColors.statusPresent, size: 36),
                    const SizedBox(height: 10),
                    Text(
                      'No critical SLA alerts or breaches',
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'All client tickets and turnaround benchmarks are currently within SLA limits.',
                      style: GoogleFonts.poppins(fontSize: 11.5, color: AdminColors.textMuted),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._activeAlerts.map((alert) {
              final isBreached = alert.remainingMinutes < 0;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isBreached
                      ? const Color(0xFFFEF2F2)
                      : (alert.isNearBreach ? const Color(0xFFFFFBEB) : Colors.white),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isBreached
                        ? const Color(0xFFFECACA)
                        : (alert.isNearBreach ? const Color(0xFFFDE68A) : AdminColors.border),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AdminColors.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        alert.ticketNumber,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AdminColors.primaryBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            alert.title,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AdminColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(
                                alert.clientName,
                                style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AdminColors.textBody),
                              ),
                              const Text(' • '),
                              Text(
                                'Assignee: ${alert.assignedDev}',
                                style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted),
                              ),
                              const Text(' • '),
                              Text(
                                'Stage: ${alert.stage}',
                                style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isBreached
                            ? const Color(0xFFDC2626)
                            : (alert.isNearBreach ? const Color(0xFFD97706) : AdminColors.statusPresent),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isBreached
                            ? '🚨 BREACHED +${alert.remainingMinutes.abs()}m'
                            : (alert.isNearBreach
                                ? '⚠️ ${alert.remainingMinutes}m left'
                                : '⏳ ${alert.remainingMinutes ~/ 60}h ${alert.remainingMinutes % 60}m left'),
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildAlertFilterTab(String label) {
    final isSelected = _activeFilter == label;
    return InkWell(
      onTap: () => setState(() => _activeFilter = label),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AdminColors.navyPrimary : AdminColors.surfaceLight,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AdminColors.border),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AdminColors.textBody,
          ),
        ),
      ),
    );
  }

  Widget _buildTableHeadCell(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: AdminColors.textLight,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class AdminClientSlaModel {
  final String clientName;
  final int contractedSlaHours;
  final int openCases;
  final int resolvedCases;
  final double complianceRate;
  final double avgResolutionHours;
  final Color statusColor;

  AdminClientSlaModel({
    required this.clientName,
    required this.contractedSlaHours,
    required this.openCases,
    required this.resolvedCases,
    required this.complianceRate,
    required this.avgResolutionHours,
    required this.statusColor,
  });
}

class AdminDeveloperWorkloadModel {
  final String name;
  final String code;
  final String role;
  final int activeCases;
  final int resolvedThisMonth;
  final String currentTicket;
  final bool isTimerRunning;
  final String activeElapsed;

  AdminDeveloperWorkloadModel({
    required this.name,
    required this.code,
    required this.role,
    required this.activeCases,
    required this.resolvedThisMonth,
    required this.currentTicket,
    required this.isTimerRunning,
    required this.activeElapsed,
  });
}

class AdminActiveTicketAlert {
  final String ticketNumber;
  final String clientName;
  final String title;
  final String priority;
  final String stage;
  final String assignedDev;
  final int remainingMinutes;
  final bool isNearBreach;

  AdminActiveTicketAlert({
    required this.ticketNumber,
    required this.clientName,
    required this.title,
    required this.priority,
    required this.stage,
    required this.assignedDev,
    required this.remainingMinutes,
    required this.isNearBreach,
  });
}
