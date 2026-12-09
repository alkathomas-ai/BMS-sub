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
  });

  factory SupportTicket.fromJson(Json j) => SupportTicket(
    id: j.str('id'),
    category: j.enumOf('category', IssueCategory.values, IssueCategory.other),
    stationName: j.str('stationName'),
    status: j.enumOf('status', TicketStatus.values, TicketStatus.received),
    openedAt: j.date('openedAt'),
    note: j.strOrNull('note'),
  );

  final String id;
  final IssueCategory category;
  final String stationName;
  final TicketStatus status;
  final DateTime openedAt;
  final String? note;

  double get progress => switch (status) {
    TicketStatus.received => 0.15,
    TicketStatus.inProgress => 0.55,
    TicketStatus.fixed => 1,
  };

  @override
  List<Object?> get props => [id, category, stationName, status, openedAt, note];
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
