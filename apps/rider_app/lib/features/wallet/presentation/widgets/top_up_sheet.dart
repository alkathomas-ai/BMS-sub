import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/wallet_models.dart';
import '../cubit/wallet_cubit.dart';

/// Opens the top-up sheet bound to [cubit].
Future<void> showTopUpSheet(BuildContext context, WalletCubit cubit) => showRiderSheet<void>(
  context,
  builder: (_) => BlocProvider.value(value: cubit, child: const TopUpSheet()),
);

class TopUpSheet extends StatefulWidget {
  const TopUpSheet({super.key});

  @override
  State<TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends State<TopUpSheet> {
  final _controller = TextEditingController(text: '500');
  double? _amount = 500;
  TopUpMethod _method = TopUpMethod.upi;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _pick(double v) {
    _controller.text = v.toStringAsFixed(0);
    setState(() {
      _amount = v;
      _error = null;
    });
  }

  Future<void> _submit() async {
    final invalid = WalletRules.validateTopUp(_amount);
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    final ok = await context.read<WalletCubit>().topUp(_amount!, _method);
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final busy = context.watch<WalletCubit>().state.busy;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Top up wallet',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: t.text),
          ),
          const SizedBox(height: 4),
          Text(
            'Money is added instantly and used for charging and extras.',
            style: TextStyle(fontSize: 13, color: t.mute),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in WalletRules.quickAmounts)
                BmsFilterChip(label: BmsFormat.inr(a), selected: _amount == a, onTap: () => _pick(a)),
            ],
          ),
          const SizedBox(height: 14),
          BmsTextField(
            label: 'Amount (₹)',
            showLabel: true,
            controller: _controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)],
            onChanged: (v) => setState(() {
              _amount = double.tryParse(v);
              _error = null;
            }),
          ),
          if (_error != null) ...[
            const SizedBox(height: 6),
            Text(
              _error!,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: t.bad),
            ),
          ],
          const SizedBox(height: 14),
          RiderSegmented<TopUpMethod>(
            semanticLabel: 'Payment method',
            track: t.surf2,
            value: _method,
            onChanged: (m) => setState(() => _method = m),
            segments: [for (final m in TopUpMethod.values) RiderSegment(m, m.label)],
          ),
          const SizedBox(height: 18),
          BmsButton(
            label: 'Add ${BmsFormat.inr(_amount ?? 0)}',
            height: 54,
            radius: 18,
            loading: busy,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
