import '../domain/team_directory.dart';

/// Directory seeded with the Kochi region team from the designs. Used until
/// the backend exposes `GET /me/team` (proposed).
class StaticTeamDirectory implements TeamDirectory {
  const StaticTeamDirectory();

  static const _vikram = TeamContact(
    id: 'u-vikram',
    name: 'Vikram Krishnan',
    phone: '+919847000000',
    role: 'Service Manager',
    region: 'Kochi region',
  );

  static const _people = [
    _vikram,
    TeamContact(id: 'u-riya', name: 'Riya Nair', phone: '+919847011234', role: 'Engineer'),
    TeamContact(id: 'u-anil', name: 'Anil Kumar', phone: '+919847022871', role: 'Engineer'),
    TeamContact(id: 'u-joseph', name: 'Joseph Mathew', phone: '+919847035560', role: 'Engineer'),
    TeamContact(id: 'u-sanjay', name: 'Sanjay P', phone: '+919847048802', role: 'Engineer'),
  ];

  @override
  TeamContact get serviceManager => _vikram;

  @override
  TeamContact? byId(String id) {
    for (final p in _people) {
      if (p.id == id) return p;
    }
    return null;
  }
}
