import 'package:bms_models/bms_models.dart';

/// Where the Workflow A story starts in this app's mock data.
enum SeedStage {
  /// A1: the controller raised BMS_E12 on Station1 · C1 · Bay 4; not reported yet
  /// (Station Manager app starting point).
  beforeReport,

  /// A2 done: Sneha reported it, the bay is locked and the issue waits for the
  /// Service Manager (Service app starting point).
  issueReported,
}

/// Demo people (ids match `DemoAccounts` in bms_auth).
abstract final class People {
  static const sneha = AppUser(
    id: 'u-sneha',
    name: 'Sneha Pillai',
    phone: '+919847010000',
    role: UserRole.stationManager,
    organisation: 'GreenMile Fleet',
  );
  static const vikram = AppUser(
    id: 'u-vikram',
    name: 'Vikram Krishnan',
    phone: '+919847020001',
    role: UserRole.serviceManager,
    region: 'Kochi',
  );
  static const riya = AppUser(
    id: 'u-riya',
    name: 'Riya Nair',
    phone: '+919847020002',
    role: UserRole.serviceEngineer,
    region: 'Kochi',
  );
  static const anil = AppUser(
    id: 'u-anil',
    name: 'Anil Kumar',
    phone: '+919847022871',
    role: UserRole.serviceEngineer,
    region: 'Kochi',
  );
  static const joseph = AppUser(
    id: 'u-joseph',
    name: 'Joseph Mathew',
    phone: '+919847035560',
    role: UserRole.serviceEngineer,
    region: 'Kochi',
  );
  static const sanjay = AppUser(
    id: 'u-sanjay',
    name: 'Sanjay P',
    phone: '+919847048802',
    role: UserRole.serviceEngineer,
    region: 'Kochi',
  );
  static const inventoryManager = AppUser(
    id: 'u-inventory',
    name: 'Inventory Manager',
    phone: '',
    role: UserRole.inventoryManager,
  );
  static const all = [sneha, vikram, riya, anil, joseph, sanjay, inventoryManager];

  static AppUser byId(String id) => all.firstWhere((u) => u.id == id);
}

/// Seed data reproduced from the BMS design artifacts. Times are anchored to
/// [now] so relative labels ("4 min ago", "Due in 2 h") stay meaningful.
class Fixtures {
  Fixtures(this.now, this.stage);

  final DateTime now;
  final SeedStage stage;

  DateTime ago(int minutes) => now.subtract(Duration(minutes: minutes));
  DateTime inMin(int minutes) => now.add(Duration(minutes: minutes));

  /// Real Kochi positions of the mock stations (WGS84), for the Google maps.
  static const _stationGeo = <String, (double, double)>{
    'station1': (9.9816, 76.2999), // MG Road
    'station2': (9.9975, 76.3005), // Kaloor
    'station3': (9.9672, 76.3185), // Vyttila
    'station4': (10.0159, 76.3419), // Kakkanad
    'station5': (10.1076, 76.3517), // Aluva
    'station12': (10.0073, 76.3051), // Palarivattom
    'station27': (9.9658, 76.2421), // Fort Kochi
  };

  static const p1 = 'station1';

  // ---------------------------------------------------------------- stations
  List<Bay> _bays(String cab, List<(BayState, int, double)> data, int packBase, {int? faultBay, String? faultCode}) => [
    for (var i = 0; i < data.length; i++)
      Bay(
        cabinetId: cab,
        number: i + 1,
        state: data[i].$1,
        pack: data[i].$1 == BayState.empty
            ? null
            : Pack(
                id: 'PK-${packBase + i}',
                soc: data[i].$2,
                tempC: data[i].$3,
                soh: 89 + (i % 9),
                cycles: 600 + i * 31,
              ),
        lockedOut: false,
        faultCode: faultBay == i + 1 ? faultCode : null,
      ),
  ];

  List<(BayState, int, double)> _gen(int seed, {int faulted = 0, int empty = 0, int charging = 2}) => [
    for (var i = 0; i < 8; i++)
      i < faulted
          ? (BayState.faulted, 60, 47.0)
          : i < faulted + empty
          ? (BayState.empty, 0, 0.0)
          : i < faulted + empty + charging
          ? (BayState.charging, 40 + (seed * 7 + i * 11) % 45, 35.0)
          : (BayState.ready, 93 + (seed + i) % 8, 30.0 + (i % 3)),
  ];

  List<Station> stations() {
    final sneha = stage == SeedStage.beforeReport;
    final p1c1 = _bays(
      'C1',
      const [
        (BayState.ready, 98, 31),
        (BayState.ready, 100, 30),
        (BayState.ready, 96, 32),
        (BayState.faulted, 72, 61),
        (BayState.reserved, 97, 31),
        (BayState.ready, 94, 30),
        (BayState.charging, 64, 36),
        (BayState.ready, 99, 31),
      ],
      121,
      faultBay: 4,
      faultCode: 'BMS_E12',
    );
    // Story pack is PK-127 (Exicom, 812 cycles, 51.8 V, SoH 89 %).
    p1c1[3] = p1c1[3].copyWith(
      pack: const Pack(id: 'PK-127', soc: 72, tempC: 61, soh: 89, cycles: 812, voltage: 51.8),
      faultSince: ago(sneha ? 1 : 2),
      lockedOut: !sneha,
    );
    p1c1[4] = p1c1[4].copyWith(
      pack: const Pack(id: 'PK-221', soc: 97, tempC: 31),
      holdUntil: inMin(6),
    );
    final p1c2 = _bays(
      'C2',
      const [
        (BayState.ready, 95, 30),
        (BayState.charging, 41, 37),
        (BayState.ready, 100, 29),
        (BayState.ready, 93, 31),
        (BayState.charging, 78, 35),
        (BayState.faulted, 55, 48),
        (BayState.ready, 97, 30),
        (BayState.empty, 0, 0),
      ],
      201,
      faultBay: 6,
      faultCode: 'DOOR_LOCK',
    );
    p1c2[5] = p1c2[5].copyWith(lockedOut: true, workOrderId: 'WO-1039', faultSince: ago(152));
    p1c2[2] = p1c2[2].copyWith(
      holdUntil: inMin(12),
      state: BayState.reserved,
      pack: const Pack(id: 'PK-208', soc: 100, tempC: 29),
    );

    Station s(
      String id,
      String name,
      String area,
      List<Cabinet> cabs, {
      StationMode mode = StationMode.online,
      int swaps = 0,
      List<Charger> chargers = const [],
      int hb = 0,
    }) => Station(
      id: id,
      name: name,
      area: area,
      lat: _stationGeo[id]?.$1,
      lng: _stationGeo[id]?.$2,
      mode: mode,
      cabinets: cabs,
      chargers: chargers,
      swapsToday: swaps,
      lastHeartbeatAt: now.subtract(Duration(seconds: hb == 0 ? 4 : hb)),
    );

    Cabinet cab(String st, String id, List<Bay> bays, [String? hint]) =>
        Cabinet(id: id, stationId: st, bays: bays, locationHint: hint);

    return [
      s(
        p1,
        'Station1',
        'MG Road · Ernakulam',
        [cab(p1, 'C1', p1c1), cab(p1, 'C2', p1c2)],
        swaps: 86,
        chargers: [
          const Charger(
            id: 'Charger 1',
            stationId: p1,
            name: 'Charger 1',
            connector: 'CCS2 · 30 kW',
            powerKw: 30,
            state: ChargerState.charging,
            session: ChargingSessionInfo(vehicle: 'KL-07-CD-4410', minutes: 18, soc: 64, powerKw: 7.2),
          ),
          const Charger(
            id: 'Charger 2',
            stationId: p1,
            name: 'Charger 2',
            connector: 'Type 2 · 7 kW',
            powerKw: 7,
            state: ChargerState.available,
          ),
        ],
      ),
      s('station2', 'Station2', 'Kaloor Hub', [
        cab('station2', 'C1', _bays('C1', _gen(2, charging: 2), 231)),
        cab('station2', 'C2', _bays('C2', _gen(3, charging: 2), 241)),
      ], swaps: 64),
      s(
        'station3',
        'Station3',
        'Vyttila Hub',
        [
          cab('station3', 'C1', _bays('C1', _gen(4, empty: 4, charging: 3), 251)),
          cab('station3', 'C2', _bays('C2', _gen(5, empty: 5, charging: 2), 261)),
        ],
        swaps: 41,
        chargers: const [
          Charger(
            id: 'Charger 1',
            stationId: 'station3',
            name: 'Charger 1',
            connector: 'CCS2 · 30 kW',
            powerKw: 30,
            state: ChargerState.faulted,
          ),
        ],
      ),
      s(
        'station5',
        'Station5',
        'Aluva',
        [
          cab('station5', 'C1', _bays('C1', _gen(6, empty: 3, charging: 0), 271)),
          cab('station5', 'C2', _bays('C2', _gen(7, empty: 3, charging: 0), 281)),
        ],
        mode: StationMode.offline,
        swaps: 23,
        hb: 12 * 60,
      ),
      s('station4', 'Station4', 'Kakkanad', [
        cab('station4', 'C1', _bays('C1', _gen(8), 301)),
        cab('station4', 'C2', _bays('C2', _gen(9, faulted: 1), 311)),
      ], swaps: 52),
      s('station12', 'Station12', 'Palarivattom', [
        cab('station12', 'C1', _bays('C1', _gen(10, faulted: 1), 321)),
      ], swaps: 37),
      s('station27', 'Station27', 'Fort Kochi', [
        cab('station27', 'C1', _bays('C1', _gen(11), 331)),
        cab('station27', 'C2', _bays('C2', _gen(12, faulted: 1), 341)),
      ], swaps: 29),
    ];
  }

  /// Stations managed by Sneha (GreenMile Fleet · 4 stations).
  static const snehaStations = {'station1', 'station2', 'station3', 'station5'};

  // ------------------------------------------------------------------ alerts
  List<Alert> alerts() => [
    Alert(
      id: 'AL-901',
      title: 'Cell over-temperature',
      stationId: p1,
      location: 'Station1 · C1 · Bay 4',
      source: AlertSource.controller,
      severity: AlertSeverity.critical,
      raisedAt: ago(stage == SeedStage.beforeReport ? 1 : 2),
      code: 'BMS_E12',
      cabinetId: 'C1',
      bayNumber: 4,
      detail: '61 °C on PK-127',
      issueId: stage == SeedStage.issueReported ? 'IS-0042' : null,
    ),
    Alert(
      id: 'AL-899',
      title: 'Door lock won’t release',
      stationId: p1,
      location: 'Station1 · C2 · Bay 6',
      source: AlertSource.controller,
      severity: AlertSeverity.warning,
      raisedAt: ago(152),
      cabinetId: 'C2',
      bayNumber: 6,
      workOrderId: 'WO-1039',
    ),
    Alert(
      id: 'AL-897',
      title: 'Station offline',
      stationId: 'station5',
      location: 'Station5 · Aluva',
      source: AlertSource.heartbeat,
      severity: AlertSeverity.info,
      raisedAt: ago(12),
      detail: 'No heartbeat · last seen 12 min ago',
    ),
  ];

  // ------------------------------------------------------------------ issues
  List<Issue> issues() => [
    if (stage == SeedStage.issueReported)
      Issue(
        id: 'IS-0042',
        asset: const AssetRef(
          stationId: p1,
          stationName: 'Station1',
          kind: AssetKind.bay,
          cabinetId: 'C1',
          bayNumber: 4,
          packId: 'PK-127',
        ),
        faultType: 'Cell over-temperature',
        priority: Priority.high,
        reportedById: People.sneha.id,
        reportedByName: People.sneha.name,
        createdAt: ago(2),
        status: IssueStatus.open,
        note: 'Bay 4 is hot to touch. Locked it out.',
        photos: const ['bay-4.jpg'],
        alertId: 'AL-901',
        threadId: 'TH-IS-0042',
        maxCellTempC: 61,
        faultCode: 'BMS_E12',
        soc: 72,
      ),
  ];

  // ------------------------------------------------------------- work orders
  WorkOrder _wo(
    String id,
    WorkOrderStatus status,
    String title,
    AssetRef asset,
    Priority p, {
    required int createdAgoMin,
    String? who,
    int? dueOverrideMin,
    List<WorkOrderEvent> events = const [],
    Resolution? resolution,
    String? holdReason,
    String? holdFinding,
    String? escalationReason,
    String? reopenReason,
    WorkOrderKind kind = WorkOrderKind.repair,
  }) {
    final created = ago(createdAgoMin);
    final eng = who == null ? null : People.byId(who);
    return WorkOrder(
      id: id,
      title: title,
      asset: asset,
      priority: p,
      status: status,
      createdAt: created,
      dueAt: dueOverrideMin == null ? created.add(p.sla) : inMin(dueOverrideMin),
      createdById: People.vikram.id,
      assigneeId: eng?.id,
      assigneeName: eng?.name,
      kind: kind,
      events: events.isEmpty
          ? [
              WorkOrderEvent(
                at: created,
                title: 'Created · ${p.label}',
                actorName: 'Vikram',
                status: WorkOrderStatus.unassigned,
              ),
              if (eng != null)
                WorkOrderEvent(
                  at: created.add(const Duration(minutes: 4)),
                  title: 'Assigned to ${eng.name}',
                  actorName: 'Vikram',
                  status: WorkOrderStatus.assigned,
                ),
            ]
          : events,
      resolution: resolution,
      holdReason: holdReason,
      holdFinding: holdFinding,
      escalationReason: escalationReason,
      reopenReason: reopenReason,
      threadId: 'TH-$id',
    );
  }

  AssetRef _bay(String st, String name, String cab, int bay) =>
      AssetRef(stationId: st, stationName: name, kind: AssetKind.bay, cabinetId: cab, bayNumber: bay);

  List<WorkOrder> workOrders() => [
    _wo(
      'WO-1047',
      WorkOrderStatus.unassigned,
      'Comms loss on bay',
      _bay('station12', 'Station12', 'C1', 2),
      Priority.medium,
      createdAgoMin: 60,
    ),
    _wo(
      'WO-1046',
      WorkOrderStatus.unassigned,
      'Door lock cycles slowly',
      _bay('station4', 'Station4', 'C2', 6),
      Priority.low,
      createdAgoMin: 180,
    ),
    _wo(
      'WO-1045',
      WorkOrderStatus.assigned,
      'Pack not detected',
      _bay('station27', 'Station27', 'C2', 4),
      Priority.medium,
      createdAgoMin: 90,
      who: People.riya.id,
    ),
    _wo(
      'WO-1044',
      WorkOrderStatus.onHold,
      'Cell over-temperature',
      _bay('station3', 'Station3', 'C2', 3),
      Priority.high,
      createdAgoMin: 120,
      who: People.anil.id,
      holdReason: 'Needs a part',
      holdFinding: 'Fan seized, no spare 92 mm fan in van',
      events: [
        WorkOrderEvent(at: ago(120), title: 'Created · High', actorName: 'Vikram'),
        WorkOrderEvent(at: ago(115), title: 'Assigned to Anil Kumar', actorName: 'Vikram'),
        WorkOrderEvent(at: ago(60), title: 'Repair started', actorName: 'Anil Kumar'),
        WorkOrderEvent(
          at: ago(35),
          title: 'On hold · Needs a part',
          detail: '“Fan seized, no spare 92 mm fan in van”',
          actorName: 'Anil Kumar',
          status: WorkOrderStatus.onHold,
        ),
      ],
    ),
    _wo(
      'WO-1039',
      WorkOrderStatus.escalated,
      'Door lock won’t release',
      _bay(p1, 'Station1', 'C2', 6),
      Priority.medium,
      createdAgoMin: 152,
      who: People.anil.id,
      dueOverrideMin: -60,
      escalationReason: 'Overdue, needs a specialist',
    ),
    _wo(
      'WO-1035',
      WorkOrderStatus.repairing,
      'Comms loss on bay',
      _bay(p1, 'Station1', 'C2', 7),
      Priority.medium,
      createdAgoMin: 180,
      who: People.anil.id,
    ),
    _wo(
      'WO-1040',
      WorkOrderStatus.enRoute,
      'Pack not detected',
      _bay('station4', 'Station4', 'C2', 1),
      Priority.high,
      createdAgoMin: 20,
      who: People.joseph.id,
    ),
    _wo(
      'WO-1038',
      WorkOrderStatus.accepted,
      'Door lock cycles slowly',
      _bay('station2', 'Station2', 'C2', 6),
      Priority.medium,
      createdAgoMin: 120,
      who: People.riya.id,
    ),
    _wo(
      'WO-1033',
      WorkOrderStatus.reopened,
      'Fan noise, high cabinet temp',
      const AssetRef(stationId: 'station2', stationName: 'Station2', kind: AssetKind.cabinet, cabinetId: 'C1'),
      Priority.low,
      createdAgoMin: 240,
      who: People.riya.id,
      reopenReason: 'Still overheating in the charge test',
    ),
    _wo(
      'WO-1037',
      WorkOrderStatus.resolved,
      'Charger no output',
      const AssetRef(stationId: 'station3', stationName: 'Station3', kind: AssetKind.charger, chargerId: 'Charger 1'),
      Priority.low,
      createdAgoMin: 200,
      who: People.joseph.id,
      resolution: const Resolution(
        summary: 'Output relay replaced, fuses changed',
        parts: ['Output relay 40 A × 1', 'Fuse 10 A × 2'],
        photoCount: 3,
        minutes: 84,
        rootCause: 'Power supply',
      ),
    ),
    _wo(
      'WO-1036',
      WorkOrderStatus.resolved,
      'Door lock cycles slowly',
      _bay('station5', 'Station5', 'C2', 3),
      Priority.medium,
      createdAgoMin: 160,
      who: People.riya.id,
      resolution: const Resolution(
        summary: 'Latch cleaned and re-tensioned',
        photoCount: 2,
        minutes: 52,
        rootCause: 'Worn latch',
      ),
    ),
    _wo(
      'WO-1031',
      WorkOrderStatus.confirmed,
      'Fan failure',
      const AssetRef(stationId: p1, stationName: 'Station1', kind: AssetKind.cabinet, cabinetId: 'C2'),
      Priority.medium,
      createdAgoMin: 60 * 26,
      who: People.anil.id,
      resolution: const Resolution(
        summary: 'Fan replaced',
        parts: ['Cabinet fan 92 mm × 1'],
        photoCount: 2,
        minutes: 41,
        rootCause: 'Fan failure',
      ),
    ),
    _wo(
      'WO-1028',
      WorkOrderStatus.confirmed,
      'Loose DC connector',
      _bay('station3', 'Station3', 'C1', 6),
      Priority.high,
      createdAgoMin: 60 * 50,
      who: People.joseph.id,
      resolution: const Resolution(
        summary: 'Connector re-crimped',
        photoCount: 2,
        minutes: 47,
        rootCause: 'Loose connector',
      ),
    ),
    _wo(
      'WO-1019',
      WorkOrderStatus.confirmed,
      'Worn latch, Bay 2',
      _bay('station2', 'Station2', 'C1', 2),
      Priority.low,
      createdAgoMin: 60 * 72,
      who: People.riya.id,
      resolution: const Resolution(summary: 'Latch replaced', photoCount: 2, minutes: 38, rootCause: 'Worn latch'),
    ),
    _wo(
      'PM-0412',
      WorkOrderStatus.confirmed,
      'Quarterly cabinet check',
      const AssetRef(stationId: 'station2', stationName: 'Station2', kind: AssetKind.station),
      Priority.low,
      createdAgoMin: 60 * 96,
      who: People.riya.id,
      kind: WorkOrderKind.maintenance,
      resolution: const Resolution(summary: 'All checks passed', photoCount: 4, minutes: 65),
    ),
  ];

  // ---------------------------------------------------------------- threads
  Map<String, List<ChatMessage>> threads() => {
    if (stage == SeedStage.issueReported)
      'TH-IS-0042': [
        ChatMessage(
          id: 'm1',
          threadId: 'TH-IS-0042',
          kind: MessageKind.system,
          sentAt: ago(2),
          text: 'Sneha reported Cell over-temperature at Station1 · C1 · Bay 4. Bay locked for riders.',
        ),
        ChatMessage(
          id: 'm2',
          threadId: 'TH-IS-0042',
          kind: MessageKind.user,
          sentAt: ago(2),
          text: 'Bay 4 is hot to touch. Locked it out.',
          senderId: People.sneha.id,
          senderName: 'Sneha',
          photo: 'bay-4.jpg',
          receipt: MessageReceipt.read,
        ),
      ],
  };

  // -------------------------------------------------------------- engineers
  List<Engineer> engineers() => const [
    Engineer(
      id: 'u-riya',
      name: 'Riya Nair',
      phone: '98470 20002',
      availability: EngineerAvailability.available,
      skills: ['BMS diagnostics', 'Cabinet electrical'],
      distanceKm: 1.2,
      base: 'Kaloor depot',
      rating: 4.9,
    ),
    Engineer(
      id: 'u-anil',
      name: 'Anil Kumar',
      phone: '98470 22871',
      availability: EngineerAvailability.busy,
      skills: ['Cabinet electrical', 'Door locks'],
      activeJobs: 2,
      distanceKm: 3.8,
      base: 'Vyttila depot',
      rating: 4.6,
    ),
    Engineer(
      id: 'u-joseph',
      name: 'Joseph Mathew',
      phone: '98470 35560',
      availability: EngineerAvailability.busy,
      skills: ['BMS diagnostics', 'AC chargers'],
      activeJobs: 1,
      distanceKm: 5.1,
      base: 'Kaloor depot',
      rating: 4.7,
    ),
    Engineer(
      id: 'u-sanjay',
      name: 'Sanjay P',
      phone: '98470 48802',
      availability: EngineerAvailability.offline,
      skills: ['Door locks'],
      distanceKm: 14,
      base: 'Aluva depot',
      rating: 4.5,
    ),
  ];

  // -------------------------------------------------------------- inventory
  List<StationStock> stock() => const [
    StationStock(stationId: 'station3', stationName: 'Station3 · Vyttila Hub', ready: 2, charging: 5, empty: 9, fault: 0),
    StationStock(stationId: 'station1', stationName: 'Station1 · MG Road', ready: 9, charging: 4, empty: 1, fault: 2),
    StationStock(stationId: 'station2', stationName: 'Station2 · Kaloor Hub', ready: 12, charging: 4, empty: 0, fault: 0),
    StationStock(
      stationId: 'station5',
      stationName: 'Station5 · Aluva',
      ready: 10,
      charging: 0,
      empty: 6,
      fault: 0,
      online: false,
    ),
  ];

  List<PackRequest> requests() => [
    PackRequest(
      id: 'REQ-226',
      transferId: 'TR-218',
      stationId: 'station3',
      stationName: 'Station3',
      quantity: 4,
      requestedById: People.sneha.id,
      requestedAt: ago(60 * 18),
      approvedAt: ago(60 * 17),
      stage: TransferStage.onTheWay,
      vehicle: 'Van KL-07-T-118',
      eta: inMin(45),
      packs: const [
        TransferPack(packId: 'PK-301', received: true),
        TransferPack(packId: 'PK-302', received: true),
        TransferPack(packId: 'PK-305'),
        TransferPack(packId: 'PK-309'),
      ],
    ),
    PackRequest(
      id: 'REQ-219',
      transferId: 'TR-214',
      stationId: p1,
      stationName: 'Station1',
      quantity: 6,
      requestedById: People.sneha.id,
      requestedAt: ago(60 * 24 * 11),
      approvedAt: ago(60 * 24 * 11 - 60),
      receivedAt: ago(60 * 24 * 10),
      stage: TransferStage.received,
      packs: [for (var i = 0; i < 6; i++) TransferPack(packId: 'PK-1${40 + i}', received: true)],
    ),
  ];

  // ------------------------------------------------------------------ swaps
  List<SwapRecord> swaps() => [
    SwapRecord(
      id: 'SW-5531',
      stationId: p1,
      riderName: 'Rahul Sharma',
      vehicle: 'KL-07-AB-2231',
      at: ago(8),
      status: SwapStatus.completed,
      packInId: 'PK-097',
      packInSoc: 14,
      packOutId: 'PK-123',
      packOutSoc: 96,
      amount: 65,
      bayLabel: 'C1 · Bay 3',
    ),
    SwapRecord(
      id: 'SW-5530',
      stationId: p1,
      riderName: 'Anjali Joseph',
      vehicle: 'KL-07-BD-1180',
      at: ago(22),
      status: SwapStatus.completed,
      packInId: 'PK-262',
      packInSoc: 21,
      packOutId: 'PK-140',
      packOutSoc: 99,
      amount: 65,
      bayLabel: 'C2 · Bay 1',
    ),
    SwapRecord(
      id: 'SW-5529',
      stationId: p1,
      riderName: 'Nikhil V',
      vehicle: 'KL-39-F-0912',
      at: ago(47),
      status: SwapStatus.rejected,
      packInId: 'PK-188',
      packInSoc: 18,
      reason: 'Rider has unpaid dues',
    ),
    SwapRecord(
      id: 'SW-5528',
      stationId: p1,
      riderName: 'Fathima A',
      vehicle: 'KL-07-CX-5521',
      at: ago(63),
      status: SwapStatus.interrupted,
      packInId: 'PK-311',
      packInSoc: 25,
      reason: 'Door not closed within 60 s',
    ),
    SwapRecord(
      id: 'SW-5527',
      stationId: p1,
      riderName: 'Arjun Kumar',
      vehicle: 'KL-07 EV 2041',
      at: ago(80),
      status: SwapStatus.completed,
      packInId: 'PK-2041',
      packInSoc: 18,
      packOutId: 'PK-103',
      packOutSoc: 98,
      bayLabel: 'C2 · Bay 7',
    ),
    SwapRecord(
      id: 'SW-5526',
      stationId: 'station2',
      riderName: 'Joel M',
      vehicle: 'KL-07-AA-7781',
      at: ago(95),
      status: SwapStatus.completed,
      packInId: 'PK-301',
      packInSoc: 19,
      packOutId: 'PK-232',
      packOutSoc: 97,
      amount: 65,
      bayLabel: 'C1 · Bay 2',
    ),
  ];

  // ----------------------------------------------------------- notifications
  Map<String, List<AppNotification>> notifications() => {
    People.sneha.id: [
      AppNotification(
        id: 'n-s1',
        kind: NotificationKind.alert,
        title: 'Cell over-temperature at Station1',
        body: 'C1 · Bay 4 · 61 °C on PK-127 · BMS_E12',
        createdAt: ago(1),
        tone: 'bad',
        deepLink: '/stations/station1/bays/C1/4',
      ),
      AppNotification(
        id: 'n-s2',
        kind: NotificationKind.inventory,
        title: 'TR-218 is on its way to Station3',
        body: 'Van KL-07-T-118 · 4 packs',
        createdAt: ago(40),
        tone: 'info',
        deepLink: '/inventory',
      ),
      AppNotification(
        id: 'n-s3',
        kind: NotificationKind.workOrder,
        title: 'WO-1039 escalated',
        body: 'Door lock won’t release · Station1 · C2 · Bay 6',
        createdAt: ago(70),
        read: true,
        tone: 'warn',
        deepLink: '/work-orders/WO-1039',
      ),
      AppNotification(
        id: 'n-s4',
        kind: NotificationKind.alert,
        title: 'Station5 went offline',
        body: 'No heartbeat for 12 min',
        createdAt: ago(12),
        read: true,
        tone: 'mute',
        deepLink: '/stations/station5',
      ),
    ],
    People.vikram.id: [
      if (stage == SeedStage.issueReported)
        AppNotification(
          id: 'n-v1',
          kind: NotificationKind.workOrder,
          title: 'New issue at Station1',
          body: 'C1 · Bay 4 · cell over-temperature · from Sneha',
          createdAt: ago(2),
          tone: 'bad',
          deepLink: '/issues/IS-0042',
        ),
      AppNotification(
        id: 'n-v2',
        kind: NotificationKind.workOrder,
        title: 'Anil can’t fix WO-1044 · on hold',
        body: 'Needs a part · “Fan seized, no spare 92 mm fan in van”',
        createdAt: ago(35),
        tone: 'warn',
        deepLink: '/work-orders/WO-1044',
      ),
      AppNotification(
        id: 'n-v3',
        kind: NotificationKind.workOrder,
        title: 'WO-1039 is overdue · escalate?',
        body: 'Door lock won’t release · Station1',
        createdAt: ago(60),
        read: true,
        tone: 'bad',
        deepLink: '/work-orders/WO-1039',
      ),
      AppNotification(
        id: 'n-v4',
        kind: NotificationKind.workOrder,
        title: 'Joseph resolved WO-1037 · verify',
        body: 'Charger no output · Station3',
        createdAt: ago(90),
        read: true,
        tone: 'ok',
        deepLink: '/work-orders/WO-1037/verify',
      ),
    ],
    People.riya.id: [
      AppNotification(
        id: 'n-r1',
        kind: NotificationKind.workOrder,
        title: 'WO-1033 reopened by Vikram',
        body: '“Still overheating in the charge test”',
        createdAt: ago(50),
        tone: 'warn',
        deepLink: '/jobs/WO-1033',
      ),
      AppNotification(
        id: 'n-r2',
        kind: NotificationKind.workOrder,
        title: 'WO-1029 closed, bay back in service',
        body: 'Station2 · C2 · Bay 1',
        createdAt: ago(60 * 20),
        read: true,
        tone: 'ok',
      ),
    ],
  };
}
