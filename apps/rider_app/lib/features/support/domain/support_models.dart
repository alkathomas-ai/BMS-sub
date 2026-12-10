import 'package:equatable/equatable.dart';

import '../../../core/json.dart';

enum IssueCategory {
  doorDidNotOpen('Door did not open'),
  wrongChargeLevel('Wrong charge level'),
  stationOffline('Station offline'),
  paymentProblem('Payment problem'),
  batteryOverheating('Battery overheating'),
  other('Something else')
  ;

  const IssueCategory(this.label);
  final String label;

  /// A door fault only makes sense with the cabinet it happened at.
  bool get needsCabinet => this == doorDidNotOpen;

  /// Charge and heat problems are about one specific pack.
  bool get needsPack => this == wrongChargeLevel || this == batteryOverheating;

  /// Whether the cabinet / bay picker is offered at all.
  bool get asksCabinet => this != paymentProblem && this != stationOffline;

  /// Whether the battery picker is offered at all.
  bool get asksPack => this != stationOffline && this != paymentProblem;
}

/// Everything the station manager needs to act on a rider's report: what
/// went wrong, where (station, cabinet, bay) and with which pack.
class IssueReport extends Equatable {
  const IssueReport({
    required this.category,
    required this.stationId,
    required this.stationName,
    this.cabinetId,
    this.bayNumber,
    this.packId,
    this.note,
  });

  final IssueCategory category;
  final String stationId;
  final String stationName;
  final String? cabinetId;
  final int? bayNumber;
  final String? packId;
  final String? note;

  /// Null when the report can be sent, otherwise what is missing.
  String? get missing {
    if (category.needsCabinet && cabinetId == null) return 'Pick the cabinet';
    if (category.needsPack && packId == null) return 'Pick the battery';
    return null;
  }

  Json toJson() => {
    'category': category.name,
    'stationId': stationId,
    'cabinetId': ?cabinetId,
    'bayNumber': ?bayNumber,
    'packId': ?packId,
    'note': ?note,
  };

  @override
  List<Object?> get props => [category, stationId, stationName, cabinetId, bayNumber, packId, note];
}

enum CallbackSlot {
  asap('ASAP', 'Soonest'),
  morning('Morning', '9–12'),
  afternoon('Afternoon', '12–5'),
  evening('Evening', '5–8')
  ;

  const CallbackSlot(this.label, this.sub);
  final String label;
  final String sub;
}

enum TicketStatus {
  received('Received'),
  inProgress('In progress'),
  fixed('Fixed')
  ;

  const TicketStatus(this.label);
  final String label;
}

class SupportTicket extends Equatable {
  const SupportTicket({
    required this.id,
    required this.category,
    required this.stationName,
    required this.status,
    required this.openedAt,
    this.note,
    this.cabinetId,
    this.bayNumber,
    this.packId,
  });

  factory SupportTicket.fromJson(Json j) => SupportTicket(
    id: j.str('id'),
    category: j.enumOf('category', IssueCategory.values, IssueCategory.other),
    stationName: j.str('stationName'),
    status: j.enumOf('status', TicketStatus.values, TicketStatus.received),
    openedAt: j.date('openedAt'),
    note: j.strOrNull('note'),
    cabinetId: j.strOrNull('cabinetId'),
    bayNumber: j.intOrNull('bayNumber'),
    packId: j.strOrNull('packId'),
  );

  final String id;
  final IssueCategory category;
  final String stationName;
  final TicketStatus status;
  final DateTime openedAt;
  final String? note;
  final String? cabinetId;
  final int? bayNumber;
  final String? packId;

  /// `Kaloor Hub · C1 · Bay 4 · PK-2041`
  String get whereLabel => [
    stationName,
    ?cabinetId,
    if (bayNumber != null) 'Bay $bayNumber',
    ?packId,
  ].join(' · ');

  double get progress => switch (status) {
    TicketStatus.received => 0.15,
    TicketStatus.inProgress => 0.55,
    TicketStatus.fixed => 1,
  };

  @override
  List<Object?> get props => [id, category, stationName, status, openedAt, note, cabinetId, bayNumber, packId];
}

class SupportContact extends Equatable {
  const SupportContact({required this.supportPhone, required this.riderPhone, required this.hours});

  factory SupportContact.fromJson(Json j) =>
      SupportContact(supportPhone: j.str('supportPhone'), riderPhone: j.str('riderPhone'), hours: j.str('hours'));

  final String supportPhone;
  final String riderPhone;
  final String hours;

  @override
  List<Object?> get props => [supportPhone, riderPhone, hours];
}
