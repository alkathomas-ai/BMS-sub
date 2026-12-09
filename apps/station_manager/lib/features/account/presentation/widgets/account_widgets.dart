import 'package:bms_models/bms_models.dart';
import 'package:bms_realtime/bms_realtime.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../stations/domain/station_health.dart';
import '../../domain/team_directory.dart';
import '../cubit/notification_prefs_cubit.dart';

/// Profile hero: avatar, name, role · phone, organisation and station pills.
class ProfileHero extends StatelessWidget {
  const ProfileHero({super.key, required this.user, required this.stations});
  final AppUser user;
  final List<Station> stations;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: t.hero,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: t.hLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: 14,
            children: [
              Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
                child: Text(
                  user.initials,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.onAcc),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(user.name, style: BmsType.subtitle.copyWith(color: t.hText, fontSize: 19)),
                    Text(
                      '${user.role.label} · ${SmFormat.phone(user.phone)}',
                      style: BmsType.meta.copyWith(color: t.hMute, fontWeight: FontWeight.w500),
                    ),
                    if (user.organisation != null)
                      SmTag(
                        label: user.organisation!,
                        tone: BmsTone.mute,
                        icon: BmsIcons.users,
                        background: t.hTint,
                        foreground: t.hText,
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (stations.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 6,
                children: [
                  for (final s in stations)
                    Semantics(
                      label: '${s.name}, ${StationHealth.labelFor(s)}',
                      excludeSemantics: true,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: t.hTint, borderRadius: BorderRadius.circular(999)),
                        child: Row(
                          spacing: 6,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(color: _dot(t, s), shape: BoxShape.circle),
                            ),
                            Text(
                              s.name,
                              style: BmsType.caption.copyWith(color: t.hText, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static Color _dot(BmsTokens t, Station s) => switch (StationHealth.of(s)) {
    StationHealth.faults => t.bad,
    StationHealth.lowStock => t.warn,
    StationHealth.offline => t.mute,
    StationHealth.healthy => t.hRing,
  };
}

/// "Your Service Manager" card with a Call button.
class ServiceManagerCard extends StatelessWidget {
  const ServiceManagerCard({super.key, required this.contact, required this.onCall});
  final TeamContact contact;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SmCard(
      child: Row(
        spacing: 12,
        children: [
          SmAvatar(SmFormat.initials(contact.name), size: 46, fontSize: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  'Your Service Manager',
                  style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                ),
                Text(
                  [contact.firstName, ?contact.region].join(' · '),
                  style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          SmPrimaryButton.compact(
            label: 'Call',
            icon: BmsIcons.phone,
            expand: false,
            onPressed: onCall,
          ),
        ],
      ),
    );
  }
}

/// Live / reconnecting status strip.
class ConnectionStatus extends StatelessWidget {
  const ConnectionStatus({super.key, required this.connection});
  final RealtimeConnection connection;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final live = connection == RealtimeConnection.connected;
    final dot = Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: live ? t.hRing : t.warn, shape: BoxShape.circle),
    );
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: live ? t.chip : t.warnBg, borderRadius: BorderRadius.circular(18)),
        child: Row(
          spacing: 12,
          children: [
            if (live) Pulse(color: t.hRing, circle: true, child: dot) else Blink(child: dot),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    live
                        ? 'Live · connected'
                        : connection == RealtimeConnection.connecting
                        ? 'Connecting…'
                        : 'Reconnecting…',
                    style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    live
                        ? 'Bays, alerts and notifications update as they happen'
                        : 'Updates resume automatically once you’re back online',
                    style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            BmsIcon(live ? BmsIcons.signal : BmsIcons.cycle, size: 18, color: t.mute, strokeWidth: 1.9),
          ],
        ),
      ),
    );
  }
}

/// Topic metadata for the "Notify me about" switches.
(String, String, BmsTone) topicStyle(NotifyTopic topic) => switch (topic) {
  NotifyTopic.faults => ('Bay and charger faults', BmsIcons.alert, BmsTone.bad),
  NotifyTopic.offline => ('Station offline', BmsIcons.signal, BmsTone.mute),
  NotifyTopic.stock => ('Low stock', BmsIcons.box, BmsTone.warn),
  NotifyTopic.transfers => ('Transfers arriving', BmsIcons.truck, BmsTone.info),
};

/// "Notify me about" card with artifact-style switches.
class NotifyCard extends StatelessWidget {
  const NotifyCard({super.key, required this.prefs, required this.onToggle});
  final NotificationPrefs prefs;
  final ValueChanged<NotifyTopic> onToggle;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    const topics = NotifyTopic.values;
    return SmCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < topics.length; i++)
            Builder(
              builder: (context) {
                final topic = topics[i];
                final (label, icon, tone) = topicStyle(topic);
                final on = prefs.isOn(topic);
                return Semantics(
                  toggled: on,
                  label: label,
                  excludeSemantics: true,
                  onTap: () => onToggle(topic),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onToggle(topic),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: i == topics.length - 1 ? null : Border(bottom: BorderSide(color: t.line)),
                      ),
                      child: Row(
                        spacing: 12,
                        children: [
                          SmIconTile(icon: icon, tone: tone, size: 34, radius: 11, iconSize: 17),
                          Expanded(
                            child: Text(
                              label,
                              style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w600),
                            ),
                          ),
                          _Switch(on: on),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final duration = reduceMotion(context) ? Duration.zero : const Duration(milliseconds: 180);
    return AnimatedContainer(
      duration: duration,
      width: 50,
      height: 30,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: on ? t.accText : t.line2, borderRadius: BorderRadius.circular(15)),
      child: AnimatedAlign(
        duration: duration,
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Color(0x400A0C0F), blurRadius: 3, offset: Offset(0, 1))],
          ),
        ),
      ),
    );
  }
}
