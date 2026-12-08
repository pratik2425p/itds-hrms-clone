import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TeamPulseBentoCard extends StatelessWidget {
  final VoidCallback onViewDirectory;

  const TeamPulseBentoCard({
    super.key,
    required this.onViewDirectory,
  });

  @override
  Widget build(BuildContext context) {
    final teamMembers = <_TeamMember>[];

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.radar_rounded,
                  color: Color(0xFF059669),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Team Pulse & Presence',
                    style: GoogleFonts.poppins(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    'Who is currently working around you',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              InkWell(
                onTap: onViewDirectory,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1E3A8A),
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.chevron_right_rounded, size: 16, color: Color(0xFF1E3A8A)),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Presence Status Pills
          Row(
            children: [
              _buildPresencePill(label: '6 In Office', color: const Color(0xFF10B981)),
              const SizedBox(width: 8),
              _buildPresencePill(label: '2 WFH Remote', color: const Color(0xFF3B82F6)),
              const SizedBox(width: 8),
              _buildPresencePill(label: '1 On Leave', color: const Color(0xFFF59E0B)),
            ],
          ),

          const SizedBox(height: 18),

          // Overlapping Avatars Row
          Row(
            children: [
              SizedBox(
                height: 44,
                width: 200,
                child: Stack(
                  children: List.generate(teamMembers.length, (index) {
                    final member = teamMembers[index];
                    return Positioned(
                      left: index * 34.0,
                      child: Tooltip(
                        message: '${member.name} • ${member.role} (${member.status.toUpperCase()})',
                        textStyle: GoogleFonts.poppins(fontSize: 11, color: Colors.white),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _getAvatarBg(index),
                                border: Border.all(color: Colors.white, width: 2.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  member.initials,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            // Status Dot
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 11,
                                height: 11,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: member.status == 'office'
                                      ? const Color(0xFF10B981)
                                      : (member.status == 'wfh'
                                          ? const Color(0xFF3B82F6)
                                          : const Color(0xFFF59E0B)),
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '+4 others active',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getAvatarBg(int index) {
    const colors = [
      Color(0xFF1E3A8A),
      Color(0xFF0F172A),
      Color(0xFF059669),
      Color(0xFFD97706),
      Color(0xFF7C3AED),
    ];
    return colors[index % colors.length];
  }

  Widget _buildPresencePill({required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamMember {
  final String name;
  final String role;
  final String status;
  final String initials;

  _TeamMember({
    required this.name,
    required this.role,
    required this.status,
    required this.initials,
  });
}
