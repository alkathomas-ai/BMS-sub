import 'package:equatable/equatable.dart';

/// One-shot message for a toast (conflicts, network errors, confirmations).
/// [seq] makes repeated identical messages distinct for `BlocListener`s.
class UiFeedback extends Equatable {
  const UiFeedback(this.message, this.seq);
  final String message;
  final int seq;

  UiFeedback next(String message) => UiFeedback(message, seq + 1);

  @override
  List<Object?> get props => [message, seq];
}

/// Loading lifecycle of a cubit backed by repository streams.
enum LoadStatus { loading, ready, error }
