import 'package:equatable/equatable.dart';

/// Someone the Station Manager works with (Service Manager, engineers).
class TeamContact extends Equatable {
  const TeamContact({required this.id, required this.name, required this.phone, required this.role, this.region});
  final String id;
  final String name;
  final String phone;
  final String role;
  final String? region;

  String get firstName => name.split(' ').first;

  @override
  List<Object?> get props => [id, name, phone, role, region];
}

/// The Station Manager's contacts. No shared repository exposes "my Service
/// Manager" yet, so the app owns this contract (see the final report).
abstract interface class TeamDirectory {
  /// The Service Manager responsible for the signed-in user's stations.
  TeamContact get serviceManager;

  /// Looks up a person by user id (chat senders, assignees).
  TeamContact? byId(String id);
}
