import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:clone_app/theme/admin_colors.dart';
import 'package:clone_app/services/admin_serverpod_service.dart';
import 'package:clone_app/services/admin_auth_service.dart';

class BroadcastAnnouncementDialog extends StatefulWidget {
  final VoidCallback onPosted;

  const BroadcastAnnouncementDialog({super.key, required this.onPosted});

  @override
  State<BroadcastAnnouncementDialog> createState() => _BroadcastAnnouncementDialogState();
}

class _BroadcastAnnouncementDialogState extends State<BroadcastAnnouncementDialog> {
  final _contentController = TextEditingController();
  bool _isPosting = false;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _contentController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isPosting = true);
    try {
      final nowStr = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());
      final admin = AdminAuthService();
      await AdminServerpodService().postFeed(
        author: admin.displayName,
        authorInitials: admin.initials,
        content: text,
        postedTime: nowStr,
      );
      widget.onPosted();

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notice broadcasted to all employees successfully!'),
            backgroundColor: AdminColors.statusPresent,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to post announcement: $e'), backgroundColor: AdminColors.statusAbsent),
        );
      }
    } finally {
      if (mounted) setState(() => _isPosting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                        child: const Icon(Icons.campaign_rounded, size: 22, color: AdminColors.primaryBlue),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Broadcast Company Notice',
                        style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AdminColors.textDark),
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

              Text('Notice Content', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textDark)),
              const SizedBox(height: 6),
              TextField(
                controller: _contentController,
                maxLines: 4,
                style: GoogleFonts.poppins(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Enter official announcement, upcoming holiday updates, policy notices...',
                  hintStyle: GoogleFonts.poppins(fontSize: 13, color: AdminColors.textLight),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AdminColors.border)),
                ),
              ),
              const SizedBox(height: 24),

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
                  ElevatedButton.icon(
                    onPressed: _isPosting ? null : _submit,
                    icon: _isPosting
                        ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.send_rounded, size: 14, color: Colors.white),
                    label: Text('Broadcast Notice', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminColors.primaryBlue,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
