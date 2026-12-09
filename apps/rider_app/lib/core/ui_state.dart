import 'package:equatable/equatable.dart';

enum LoadStatus { loading, ready, failure }

/// One-shot feedback (toast) carried in cubit state; [id] makes repeats distinct.
class UiMessage extends Equatable {
  const UiMessage(this.text, {this.error = false, required this.id});
  final String text;
  final bool error;
  final int id;

  @override
  List<Object?> get props => [text, error, id];
}

/// Counter for [UiMessage.id].
int _messageSeq = 0;
UiMessage uiMessage(String text, {bool error = false}) => UiMessage(text, error: error, id: ++_messageSeq);
