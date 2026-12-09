import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum CommandPhase { confirm, pending, ok, fail }

class CommandState extends Equatable {
  const CommandState({this.phase = CommandPhase.confirm, this.commandId, this.error, this.latency});
  final CommandPhase phase;

  /// Controller command id once acknowledged (e.g. `CMD-104`).
  final String? commandId;
  final String? error;
  final Duration? latency;

  @override
  List<Object?> get props => [phase, commandId, error, latency];
}

/// Drives one remote command through confirm → pending → ok / fail, with a
/// 15 s controller timeout. Retrying re-runs the same request.
class CommandCubit extends Cubit<CommandState> {
  CommandCubit(this._run, {this.timeout = const Duration(seconds: 15)}) : super(const CommandState());

  final Future<Result<Object?>> Function() _run;
  final Duration timeout;

  static const timeoutMessage = 'Controller didn’t respond in 15 s';

  Future<void> send() async {
    if (state.phase == CommandPhase.pending) return;
    emit(const CommandState(phase: CommandPhase.pending));
    final sw = Stopwatch()..start();
    final r = await _run().timeout(timeout, onTimeout: () => const Result.err(ConflictFailure(timeoutMessage)));
    sw.stop();
    if (isClosed) return;
    switch (r) {
      case Ok(:final value):
        emit(
          CommandState(
            phase: CommandPhase.ok,
            commandId: value is DeviceCommand ? value.id : null,
            latency: sw.elapsed,
          ),
        );
      case Err(:final failure):
        emit(CommandState(phase: CommandPhase.fail, error: failure.message));
    }
  }
}
