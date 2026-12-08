import 'package:flutter/foundation.dart';

class ClientCompanyMaster {
  final String id;
  final String name;
  final String code;
  final String contactEmail;
  final String tier; // Enterprise Platinum, Gold, Silver
  final int slaHours;
  final bool isActive;

  ClientCompanyMaster({
    required this.id,
    required this.name,
    required this.code,
    required this.contactEmail,
    required this.tier,
    required this.slaHours,
    this.isActive = true,
  });
}

class IssueTypeMaster {
  final String id;
  final String name;
  final String category;
  final String defaultPriority;
  final int slaHours;

  IssueTypeMaster({
    required this.id,
    required this.name,
    required this.category,
    required this.defaultPriority,
    required this.slaHours,
  });
}

class ModuleMaster {
  final String id;
  final String name;
  final String description;

  ModuleMaster({
    required this.id,
    required this.name,
    required this.description,
  });
}

class MastersService extends ChangeNotifier {
  static final MastersService _instance = MastersService._internal();
  factory MastersService() => _instance;

  final List<ClientCompanyMaster> _clients = [];
  final List<IssueTypeMaster> _issueTypes = [];
  final List<ModuleMaster> _modules = [];

  MastersService._internal() {
    _seedDefaults();
  }

  List<ClientCompanyMaster> get clients => List.unmodifiable(_clients);
  List<IssueTypeMaster> get issueTypes => List.unmodifiable(_issueTypes);
  List<ModuleMaster> get modules => List.unmodifiable(_modules);

  void _seedDefaults() {
    _clients.addAll([
      ClientCompanyMaster(
        id: 'client_1',
        name: 'Tata Motors Commercial Vehicles',
        code: 'TAT-01',
        contactEmail: 'logistics.support@tatamotors.com',
        tier: 'Enterprise Platinum',
        slaHours: 2,
      ),
      ClientCompanyMaster(
        id: 'client_2',
        name: 'DHL Supply Chain India',
        code: 'DHL-02',
        contactEmail: 'ops.desk@dhl-india.com',
        tier: 'Enterprise Gold',
        slaHours: 4,
      ),
      ClientCompanyMaster(
        id: 'client_3',
        name: 'BlueDart Express Ltd',
        code: 'BLU-03',
        contactEmail: 'dispatch.tech@bluedart.com',
        tier: 'Enterprise Platinum',
        slaHours: 2,
      ),
      ClientCompanyMaster(
        id: 'client_4',
        name: 'Delhivery Surface Logistics',
        code: 'DEL-04',
        contactEmail: 'tech.support@delhivery.com',
        tier: 'Enterprise Gold',
        slaHours: 6,
      ),
      ClientCompanyMaster(
        id: 'client_5',
        name: 'Mahindra Logistics Fleet',
        code: 'MAH-05',
        contactEmail: 'enterprise@mahindralogistics.com',
        tier: 'Silver Support',
        slaHours: 12,
      ),
    ]);

    _issueTypes.addAll([
      IssueTypeMaster(
        id: 'type_1',
        name: 'Software Bug / Crash',
        category: 'SOFTWARE USERS',
        defaultPriority: 'CRITICAL',
        slaHours: 2,
      ),
      IssueTypeMaster(
        id: 'type_2',
        name: 'API Gateway Failure',
        category: 'INTEGRATION',
        defaultPriority: 'CRITICAL',
        slaHours: 2,
      ),
      IssueTypeMaster(
        id: 'type_3',
        name: 'Barcode & Docket Sync Error',
        category: 'WAREHOUSE',
        defaultPriority: 'HIGH',
        slaHours: 4,
      ),
      IssueTypeMaster(
        id: 'type_4',
        name: 'Fleet Telematics GPS Disconnect',
        category: 'FLEET TRACKING',
        defaultPriority: 'HIGH',
        slaHours: 4,
      ),
      IssueTypeMaster(
        id: 'type_5',
        name: 'GST Billing Calculation Deviation',
        category: 'BILLING & INVOICING',
        defaultPriority: 'HIGH',
        slaHours: 6,
      ),
      IssueTypeMaster(
        id: 'type_6',
        name: 'Role & User Permission Grant',
        category: 'USER ACCESS',
        defaultPriority: 'MEDIUM',
        slaHours: 24,
      ),
      IssueTypeMaster(
        id: 'type_7',
        name: 'Feature Enhancement Request',
        category: 'ENHANCEMENT',
        defaultPriority: 'LOW',
        slaHours: 72,
      ),
    ]);

    _modules.addAll([
      ModuleMaster(
        id: 'mod_1',
        name: 'AWB & Consignment Management',
        description: 'Docket generation, bulk CSV airway bill processing, manifest validation',
      ),
      ModuleMaster(
        id: 'mod_2',
        name: 'Fleet Tracking & GPS Hub',
        description: 'Real-time vehicle telemetry, geofence deviation, driver routing',
      ),
      ModuleMaster(
        id: 'mod_3',
        name: 'Billing & GST Invoicing Engine',
        description: 'Dynamic freight rate matrices, tax deductions, client vouchers',
      ),
      ModuleMaster(
        id: 'mod_4',
        name: 'Driver Mobile App & POD Sync',
        description: 'Proof of Delivery signature upload, offline punch, cash-on-delivery',
      ),
      ModuleMaster(
        id: 'mod_5',
        name: 'Dispatcher Operations Command',
        description: 'Hub-to-hub transfers, sorting facility dock assignments',
      ),
    ]);
  }

  // Client Methods
  void addClient(ClientCompanyMaster client) {
    _clients.add(client);
    notifyListeners();
  }

  void removeClient(String id) {
    _clients.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  // Issue Type Methods
  void addIssueType(IssueTypeMaster issueType) {
    _issueTypes.add(issueType);
    notifyListeners();
  }

  void removeIssueType(String id) {
    _issueTypes.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // Module Methods
  void addModule(ModuleMaster module) {
    _modules.add(module);
    notifyListeners();
  }

  void removeModule(String id) {
    _modules.removeWhere((m) => m.id == id);
    notifyListeners();
  }
}
