import 'package:bms_models/bms_models.dart';

/// Fine-grained capabilities. Screens and routes check permissions, never
/// roles directly, so the mapping can evolve in one place.
enum Permission {
  // Station Manager
  viewStations,
  controlBays,
  reportIssue,
  replyToService,
  confirmResolution,
  requestInventory,
  viewSwaps,

  // Service Manager
  reviewIssues,
  createWorkOrder,
  assignEngineer,
  verifyAndClose,
  escalateWorkOrder,
  manageTeam,
  reviewOnboarding,
  viewAllWorkOrders,

  // Service Engineer
  viewAssignedJobs,
  acceptJob,
  updateJobStatus,
  performInspection,
  recordRepair,
  viewVanStock,

  // Rider
  swapBattery,
  reserveBattery,
  manageWallet,
}

abstract final class AccessPolicy {
  static const Map<UserRole, Set<Permission>> _grants = {
    UserRole.stationManager: {
      Permission.viewStations,
      Permission.controlBays,
      Permission.reportIssue,
      Permission.replyToService,
      Permission.confirmResolution,
      Permission.requestInventory,
      Permission.viewSwaps,
    },
    UserRole.serviceManager: {
      Permission.reviewIssues,
      Permission.createWorkOrder,
      Permission.assignEngineer,
      Permission.verifyAndClose,
      Permission.escalateWorkOrder,
      Permission.manageTeam,
      Permission.reviewOnboarding,
      Permission.viewAllWorkOrders,
      Permission.viewStations,
    },
    UserRole.serviceEngineer: {
      Permission.viewAssignedJobs,
      Permission.acceptJob,
      Permission.updateJobStatus,
      Permission.performInspection,
      Permission.recordRepair,
      Permission.viewVanStock,
    },
    UserRole.rider: {Permission.swapBattery, Permission.reserveBattery, Permission.manageWallet},
    UserRole.inventoryManager: {},
    UserRole.superAdmin: {},
  };

  static bool can(UserRole role, Permission p) => _grants[role]?.contains(p) ?? false;
  static bool canAll(UserRole role, Iterable<Permission> ps) => ps.every((p) => can(role, p));
  static Set<Permission> of(UserRole role) => _grants[role] ?? const {};
}
