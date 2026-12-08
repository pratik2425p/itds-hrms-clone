import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:clone_app/services/admin_auth_service.dart';
import 'package:clone_app/widgets/sidebar_navigation.dart';

class AdminSidebar extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const AdminSidebar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  State<AdminSidebar> createState() => _AdminSidebarState();
}

class _AdminSidebarState extends State<AdminSidebar> {
  bool _isCollapsed = false;

  // Executive Enterprise Dark Navy Blue
  static const Color darkBlue = Color(0xFF0A1E4A);
  static const Color textDark = Color(0xFF0F172A);

  @override
  Widget build(BuildContext context) {
    final navWidth = _isCollapsed ? 76.0 : 236.0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeInOutCubic,
          width: navWidth,
          margin: const EdgeInsets.fromLTRB(14, 14, 0, 14),
          decoration: BoxDecoration(
            color: darkBlue,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: darkBlue.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(3, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 28),

              // Brand Title ("LOGO" from reference screenshot)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: _isCollapsed ? 16 : 24),
                child: _isCollapsed
                    ? Center(
                        child: Text(
                          'L',
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 1.2,
                          ),
                        ),
                      )
                    : Row(
                        children: [
                          Text(
                            'LOGO',
                            style: GoogleFonts.poppins(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'ADMIN',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),

              const SizedBox(height: 24),

              // Clean Navigation Items
              Expanded(
                child: ListView(
                  clipBehavior: Clip.none,
                  padding: EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: _isCollapsed ? 10 : 0,
                  ),
                  children: [
                    _buildNavItem(
                      index: 0,
                      icon: Icons.grid_view_rounded,
                      title: 'Overview',
                      hasChevron: false,
                    ),
                    _buildNavItem(
                      index: 1,
                      icon: Icons.table_chart_rounded,
                      title: 'Muster Roll',
                      hasChevron: true,
                    ),
                    _buildNavItem(
                      index: 2,
                      icon: Icons.approval_rounded,
                      title: 'Approvals',
                      hasChevron: true,
                    ),
                    _buildNavItem(
                      index: 3,
                      icon: Icons.badge_rounded,
                      title: 'Employees',
                      hasChevron: true,
                    ),
                    _buildNavItem(
                      index: 4,
                      icon: Icons.payments_rounded,
                      title: 'Payroll',
                      hasChevron: true,
                    ),
                    _buildNavItem(
                      index: 5,
                      icon: Icons.policy_rounded,
                      title: 'Policies',
                      hasChevron: true,
                    ),
                    _buildNavItem(
                      index: 6,
                      icon: Icons.confirmation_number_rounded,
                      title: 'Operations',
                      hasChevron: true,
                    ),
                  ],
                ),
              ),

              // Bottom White Profile & Help Card
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: _isCollapsed ? 10 : 14,
                  vertical: 16,
                ),
                child: _buildBottomProfileCard(context),
              ),
            ],
          ),
        ),

        // Floating Small Round Toggle Button (< / >)
        Positioned(
          top: 42,
          right: -10,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                setState(() {
                  _isCollapsed = !_isCollapsed;
                });
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    _isCollapsed ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                    size: 16,
                    color: darkBlue,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Pure White Curved Cutout Tab with Inverted Concave Corners when active
  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String title,
    bool hasChevron = false,
  }) {
    final isSelected = widget.selectedIndex == index;

    if (_isCollapsed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Material(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
          elevation: isSelected ? 3 : 0,
          shadowColor: Colors.black.withValues(alpha: 0.15),
          child: InkWell(
            onTap: () => widget.onDestinationSelected(index),
            borderRadius: BorderRadius.circular(28),
            child: Container(
              height: 46,
              width: 46,
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 21,
                color: isSelected ? darkBlue : Colors.white,
              ),
            ),
          ),
        ),
      );
    }

    if (isSelected) {
      const double curveRadius = 18.0;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3.0),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Top Inverted Concave Fillet (Smooth Scoop from Blue Sidebar down into White Tab)
            const Positioned(
              top: -curveRadius,
              right: 0,
              width: curveRadius,
              height: curveRadius,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: TopInvertedCornerPainter(color: Colors.white),
                ),
              ),
            ),

            // Bottom Inverted Concave Fillet (Smooth Scoop from White Tab into Blue Sidebar)
            const Positioned(
              bottom: -curveRadius,
              right: 0,
              width: curveRadius,
              height: curveRadius,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: BottomInvertedCornerPainter(color: Colors.white),
                ),
              ),
            ),

            // Active White Container with rounded pill left and flush right edge
            Container(
              margin: const EdgeInsets.only(left: 14, right: 0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(26),
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => widget.onDestinationSelected(index),
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(26),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Icon(
                          icon,
                          size: 20,
                          color: darkBlue,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            title,
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: darkBlue,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Inactive Nav Item
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Container(
        margin: const EdgeInsets.only(left: 14, right: 18),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            onTap: () => widget.onDestinationSelected(index),
            borderRadius: BorderRadius.circular(24),
            hoverColor: Colors.white.withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (hasChevron)
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: Colors.white.withValues(alpha: 0.75),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomProfileCard(BuildContext context) {
    final auth = AdminAuthService();
    final name = auth.displayName.isNotEmpty ? auth.displayName : 'Administrator';
    final email = auth.email.isNotEmpty ? auth.email : 'admin@itdhrms.com';
    final initials = auth.initials;

    if (_isCollapsed) {
      return Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 3,
        shadowColor: Colors.black.withValues(alpha: 0.15),
        child: InkWell(
          onTap: () => _handleLogout(context),
          customBorder: const CircleBorder(),
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: darkBlue.withValues(alpha: 0.12),
                  child: Text(
                    initials,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: darkBlue,
                    ),
                  ),
                ),
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Circular Avatar with online indicator
          Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: darkBlue.withValues(alpha: 0.12),
                child: Text(
                  initials,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: darkBlue,
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // User Name
          Text(
            name,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: textDark,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          // User Email
          Text(
            email,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF64748B),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 6),

          // Logout Row
          InkWell(
            onTap: () => _handleLogout(context),
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.logout_rounded,
                    size: 14,
                    color: Color(0xFFEF4444),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Logout',
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFEF4444),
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

  void _handleLogout(BuildContext context) {
    AdminAuthService().logout();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Admin signed out successfully'),
        backgroundColor: Color(0xFF1E293B),
      ),
    );
  }
}
