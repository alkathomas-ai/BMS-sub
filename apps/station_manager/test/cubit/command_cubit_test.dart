import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bms_core/bms_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:station_manager/features/bay_control/presentation/cubit/command_cubit.dart';

void main() {
  blocTest<CommandCubit, CommandState>(
    'confirm → pending → ok',
    build: () => CommandCubit(() async => const Result<Object?>.ok(null)),
    act: (c) => c.send(),
    expect: () => [
      const CommandState(phase: CommandPhase.pending),
      isA<CommandState>().having((s) => s.phase, 'phase', CommandPhase.ok),
    ],
  );

  blocTest<CommandCubit, CommandState>(
    'a failure shows the reason and can be retried',
    build: () {
      var calls = 0;
      return CommandCubit(
        () async => calls++ == 0 ? const Result<Object?>.err(NetworkFailure()) : const Result<Object?>.ok(null),
      );
    },
    act: (c) async {
      await c.send();
      await c.send();
    },
    expect: () => [
      const CommandState(phase: CommandPhase.pending),
      isA<CommandState>().having((s) => s.phase, 'phase', CommandPhase.fail).having((s) => s.error, 'error', isNotNull),
      const CommandState(phase: CommandPhase.pending),
      isA<CommandState>().having((s) => s.phase, 'phase', CommandPhase.ok),
    ],
  );

  blocTest<CommandCubit, CommandState>(
    'the controller timing out fails the command',
    build: () => CommandCubit(
      () => Completer<Result<Object?>>().future,
      timeout: const Duration(milliseconds: 10),
    ),
    act: (c) => c.send(),
    expect: () => [
      const CommandState(phase: CommandPhase.pending),
      const CommandState(phase: CommandPhase.fail, error: CommandCubit.timeoutMessage),
    ],
  );
}
