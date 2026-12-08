import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:clone_app/theme/admin_colors.dart';
import 'package:clone_app/services/admin_auth_service.dart';

class AdminHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onAddEmployee;
  final VoidCallback onBroadcast;
  final VoidCallback onRefresh;

  const AdminHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onAddEmployee,
    required this.onBroadcast,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final todayStr = DateFormat('EEEE, d MMMM yyyy').format(DateTime.now());

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AdminColors.border),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 900;

          final titleWidget = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 6,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AdminColors.textDark,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.verified_user_rounded, size: 12, color: AdminColors.primaryBlue),
                        const SizedBox(width: 5),
                        Text(
                          'HR Operations Console',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AdminColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '$subtitle • Today: $todayStr',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AdminColors.textMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          );

          final actionsWidget = Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              // Refresh Icon
              IconButton(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh_rounded, size: 20, color: AdminColors.textMuted),
                tooltip: 'Refresh Data',
              ),

              // Broadcast Notice Button
              OutlinedButton.icon(
                onPressed: onBroadcast,
                icon: const Icon(Icons.campaign_outlined, size: 16),
                label: Text(
                  'Broadcast Notice',
                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AdminColors.navyPrimary,
                  side: const BorderSide(color: AdminColors.border),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),

              // Add Employee Button
              ElevatedButton.icon(
                onPressed: onAddEmployee,
                icon: const Icon(Icons.person_add_rounded, size: 16, color: Colors.white),
                label: Text(
                  '+ Add Employee',
                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.primaryBlue,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),

              // Admin Badge
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 1, height: 28, color: AdminColors.border),
                  const SizedBox(width: 14),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AdminColors.navySidebar,
                    child: Text(
                      AdminAuthService().initials,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AdminAuthService().displayName,
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                      ),
                      Text(
                        'HR Admin',
                        style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                titleWidget,
                const SizedBox(height: 12),
                actionsWidget,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: titleWidget),
              const SizedBox(width: 16),
              actionsWidget,
            ],
          );
        },
      ),
    );
  }
}
