import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/view_status.dart';
import '../cubit/swaps_cubit.dart';
import '../widgets/swap_widgets.dart';

/// 08 Swaps today — summary + filtered swap log for one station.
class SwapsPage extends StatelessWidget {
  const SwapsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = GetIt.I<Clock>().now();
    return BlocBuilder<SwapsCubit, SwapsState>(
      builder: (context, s) {
        final cubit = context.read<SwapsCubit>();
        final name = s.station?.name ?? '';
        return SmScrollPage(
          gap: 14,
          children: [
            FadeUp(
              child: SmDetailHeader(
                title: 'Swaps today',
                subtitle: [if (name.isNotEmpty) name, SmFormat.dayMonth(now)].join(' · '),
                backLabel: name.isEmpty ? 'Back' : 'Back to $name',
                onBack: () => context.canPop() ? context.pop() : context.go(Routes.station(cubit.stationId)),
              ),
            ),
            ...switch (s.status) {
              ViewStatus.loading => [const SmLoading(count: 3, height: 110)],
              ViewStatus.error => [SmError(message: s.error ?? 'Couldn’t load today’s swaps.', onRetry: cubit.retry)],
              ViewStatus.ready => [
                FadeUp(index: 1, child: SwapSummaryHero(summary: s.summary)),
                FadeUp(
                  index: 2,
                  child: SmSegmented<SwapStatus?>(
                    semanticLabel: 'Filter swaps',
                    value: s.filter,
                    onChanged: cubit.setFilter,
                    segments: [
                      SmSegment(null, 'All', icon: BmsIcons.cycle, count: s.records.length),
                      SmSegment(
                        SwapStatus.completed,
                        'Done',
                        icon: BmsIcons.check,
                        count: s.countOf(SwapStatus.completed),
                      ),
                      SmSegment(
                        SwapStatus.rejected,
                        'Rejected',
                        icon: BmsIcons.close,
                        count: s.countOf(SwapStatus.rejected),
                      ),
                      SmSegment(
                        SwapStatus.interrupted,
                        'Stopped',
                        icon: SmIcons.pause,
                        count: s.countOf(SwapStatus.interrupted),
                      ),
                    ],
                  ),
                ),
                if (s.visible.isEmpty) const SwapsEmpty(),
                for (final r in s.visible) SwapRow(record: r),
              ],
            },
          ],
        );
      },
    );
  }
}
