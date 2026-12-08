import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/services/serverpod_service.dart';
import 'package:clone_app/services/masters_service.dart';
import 'package:clone_app/services/live_notification_service.dart';
import 'package:clone_app/utils/web_file_downloader.dart';
import 'package:clone_app/theme/app_colors.dart';

class CreateTicketDialog extends StatefulWidget {
  final VoidCallback onTicketCreated;

  const CreateTicketDialog({
    super.key,
    required this.onTicketCreated,
  });

  @override
  State<CreateTicketDialog> createState() => _CreateTicketDialogState();
}

class _CreateTicketDialogState extends State<CreateTicketDialog> {
  final _formKey = GlobalKey<FormState>();
  final _mastersService = MastersService();

  late final TextEditingController _clientNameController;
  late final TextEditingController _clientEmailController;
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  String _category = 'API & Performance';
  String _priority = 'HIGH';
  bool _isLoading = false;
  WebPickedFile? _attachedFile;

  final List<String> _priorities = ['CRITICAL', 'HIGH', 'MEDIUM', 'LOW'];

  @override
  void initState() {
    super.initState();
    final defaultClient = _mastersService.clients.isNotEmpty
        ? _mastersService.clients.first
        : null;
    _clientNameController = TextEditingController(text: defaultClient?.name ?? 'Tata Motors Commercial Vehicles');
    _clientEmailController = TextEditingController(text: defaultClient?.contactEmail ?? 'logistics.support@tatamotors.com');
  }

  List<String> get _categories {
    final list = _mastersService.issueTypes.map((t) => t.category).toSet().toList();
    if (!list.contains('API & Performance')) list.insert(0, 'API & Performance');
    if (!list.contains('Billing & Invoicing')) list.add('Billing & Invoicing');
    if (!list.contains('Fleet Tracking & GPS')) list.add('Fleet Tracking & GPS');
    return list;
  }

  @override
  void dispose() {
    _clientNameController.dispose();
    _clientEmailController.dispose();
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submitTicket() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final fullDescription = _attachedFile != null
        ? '${_descController.text.trim()}\n\n[Attachment: ${_attachedFile!.name} (${_attachedFile!.readableSize})]'
        : _descController.text.trim();

    final payload = {
      'clientName': _clientNameController.text.trim(),
      'clientEmail': _clientEmailController.text.trim(),
      'title': _titleController.text.trim(),
      'description': fullDescription,
      'category': _category,
      'priority': _priority,
    };

    final result = await ServerpodService().createClientTicket(payload);

    setState(() => _isLoading = false);

    if (result['success'] == true) {
      final tNumber = result['ticketNumber'] ?? '';

      // Trigger Live Real-time SLA Notification
      LiveNotificationService().addNotification(
        title: 'New Incident Case Logged',
        message: 'Ticket #$tNumber was logged by ${_clientNameController.text.trim()} and routed to Operations Manager.',
        ticketNumber: tNumber,
        type: NotificationType.assignment,
      );

      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onTicketCreated();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ Ticket $tNumber generated successfully! Routed to Manager.',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
          backgroundColor: AppColors.presentGreen,
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create ticket: ${result['message']}', style: GoogleFonts.poppins(fontSize: 13)),
          backgroundColor: AppColors.absentRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 12,
      child: Container(
        width: 580,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.confirmation_number_outlined,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Generate New Client Ticket',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Create an issue ticket to begin the resolution flow',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: AppColors.textMuted, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(height: 1),
              const SizedBox(height: 18),

              // Quick Client Selector from Masters
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Select Registered Client from Masters:',
                    style: GoogleFonts.poppins(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textDark),
                  ),
                  DropdownButton<String>(
                    isDense: true,
                    underline: const SizedBox(),
                    hint: Text('Quick Pick Client', style: GoogleFonts.poppins(fontSize: 11.5, color: AppColors.primary)),
                    items: _mastersService.clients.map((c) {
                      return DropdownMenuItem<String>(
                        value: c.id,
                        child: Text('${c.name} (${c.code})', style: GoogleFonts.poppins(fontSize: 12)),
                      );
                    }).toList(),
                    onChanged: (id) {
                      final found = _mastersService.clients.firstWhere((c) => c.id == id);
                      setState(() {
                        _clientNameController.text = found.name;
                        _clientEmailController.text = found.contactEmail;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Client details row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Client Organization *',
                          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _clientNameController,
                          style: GoogleFonts.poppins(fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'e.g. DHL Supply Chain India',
                            hintStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.cardBorder),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Client name required' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Contact Email *',
                          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _clientEmailController,
                          style: GoogleFonts.poppins(fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'e.g. support@client.com',
                            hintStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.cardBorder),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Email required' : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Title
              Text(
                'Ticket Title / Summary *',
                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                style: GoogleFonts.poppins(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'e.g. GPS Tracking Hub live timeout during batch sync',
                  hintStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Please enter ticket title' : null,
              ),
              const SizedBox(height: 14),

              // Category and Priority
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Category *',
                          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _category,
                          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textDark),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.cardBorder),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _category = val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Priority Level *',
                          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _priority,
                          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textDark),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.cardBorder),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          items: _priorities.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _priority = val);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Detailed Description
              Text(
                'Issue Description *',
                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descController,
                maxLines: 3,
                style: GoogleFonts.poppins(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Describe the issue or client requirement...',
                  hintStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Description required' : null,
              ),
              const SizedBox(height: 14),

              // Attachment / Screenshot Field
              Text(
                'Attachment / Screenshot (Optional)',
                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
              ),
              const SizedBox(height: 6),
              if (_attachedFile == null)
                OutlinedButton.icon(
                  onPressed: () async {
                    final file = await WebFileDownloader.pickFile();
                    if (file != null) {
                      setState(() => _attachedFile = file);
                    }
                  },
                  icon: const Icon(Icons.attach_file, size: 16, color: AppColors.primary),
                  label: Text('Upload Screenshot or Log File', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w500)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary, width: 1.2),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _attachedFile!.isImage ? Icons.image_outlined : Icons.insert_drive_file_outlined,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _attachedFile!.name,
                              style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              _attachedFile!.readableSize,
                              style: GoogleFonts.poppins(fontSize: 10.5, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 16, color: Colors.red),
                        onPressed: () => setState(() => _attachedFile = null),
                        tooltip: 'Remove Attachment',
                        splashRadius: 18,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),

              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      side: const BorderSide(color: AppColors.cardBorder),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text('Cancel', style: GoogleFonts.poppins(color: AppColors.textBody, fontSize: 12.5)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _submitTicket,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.send_rounded, size: 16),
                    label: Text(
                      _isLoading ? 'Submitting...' : 'Generate & Submit Ticket',
                      style: GoogleFonts.poppins(fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 2,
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
