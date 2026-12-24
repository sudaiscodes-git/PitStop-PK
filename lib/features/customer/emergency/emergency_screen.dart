import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../../../app/config/constants.dart';
import '../../../app/utils/geo.dart';
import '../../../app/utils/launcher.dart';
import '../../../services/auth_service.dart';
import '../../../services/location_controller.dart';
import '../../../services/repository.dart';
import '../../../shared/models/emergency_model.dart';
import '../../../shared/models/provider_model.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/widgets/ui.dart';

const _issues = <(String, IconData)>[
  ('Flat tyre', Icons.tire_repair_rounded),
  ('Battery dead', Icons.battery_alert_rounded),
  ('Overheating', Icons.thermostat_rounded),
  ('Towing needed', Icons.rv_hookup_rounded),
  ('Out of fuel', Icons.local_gas_station_rounded),
  ('Locked out', Icons.key_off_rounded),
  ('Accident', Icons.car_crash_rounded),
  ('Other', Icons.help_outline_rounded),
];

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  final _repo = Repository();
  late final Stream<List<ProviderModel>> _providers = _repo.verifiedProviders();
  StreamSubscription<Position>? _sub;
  String _issue = _issues.first.$1;
  bool _sending = false;
  bool _tracking = false;
  String? _requestId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startTracking());
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  /// Gets a fresh GPS fix, then keeps following the user so distances stay accurate.
  Future<void> _startTracking() async {
    final loc = context.read<LocationController>();
    await loc.useGps();
    if (!mounted || loc.error != null || _sub != null) return;
    _sub = LocationService.stream().listen(
      (p) => loc.updateFromPosition(p),
      onError: (_) {},
    );
    setState(() => _tracking = true);
  }

  Future<void> _send(List<NearbyProvider> targets) async {
    final loc = context.read<LocationController>();
    final profile = context.read<UserModel>();
    final user = FirebaseAuth.instance.currentUser!;
    if (!loc.isGps) {
      final go = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Location is approximate'),
          content: const Text(
            'We do not have your live GPS position, so providers would receive only the area you selected. '
            'Turn on GPS for an accurate request.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Fix location')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Send anyway')),
          ],
        ),
      );
      if (go != true) {
        _startTracking();
        return;
      }
    }
    setState(() => _sending = true);
    try {
      final id = await _repo.createEmergency(
        customerId: user.uid,
        customerName: profile.name,
        customerPhone: profile.phoneNumber,
        issue: _issue,
        lat: loc.lat,
        lng: loc.lng,
        areaLabel: loc.label,
        targetProviderIds: targets.map((t) => t.provider.userId).toList(),
      );
      if (mounted) setState(() => _requestId = id);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AuthService.friendlyError(e))));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        switchInCurve: Curves.easeOutCubic,
        child: _requestId == null
            ? _form(context)
            : _TrackingView(
                key: ValueKey(_requestId),
                requestId: _requestId!,
                repo: _repo,
                onDone: () => setState(() => _requestId = null),
              ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final loc = context.watch<LocationController>();
    return StreamBuilder<List<ProviderModel>>(
      key: const ValueKey('form'),
      stream: _providers,
      builder: (context, snap) {
        final all = snap.data ?? const <ProviderModel>[];
        final ranked = rankByDistance(all, loc.lat, loc.lng, categoryId: 'roadside');
        final within = ranked.where((r) => r.km <= AppConfig.sosRadiusKm).toList();
        final targets = (within.isNotEmpty ? within : ranked).take(AppConfig.maxSosTargets).toList();
        final canSend = targets.isNotEmpty && !loc.loading;

        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
          children: [
            FadeSlideIn(
              child: Row(children: [
                PulseRings(
                  size: 74,
                  child: Container(
                    padding: const EdgeInsets.all(13),
                    decoration: const BoxDecoration(gradient: AppColors.gradient, shape: BoxShape.circle),
                    child: const Icon(Icons.sos_rounded, color: Colors.white, size: 26),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Emergency help', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                    Text('We alert the nearest verified roadside providers.',
                        style: TextStyle(color: AppColors.textDim, fontSize: 12.5)),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 18),
            FadeSlideIn(delayMs: 60, child: _locationCard(loc)),
            const SizedBox(height: 22),
            const Text('What happened?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            FadeSlideIn(
              delayMs: 120,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _issues.map((i) {
                  final sel = _issue == i.$1;
                  return GestureDetector(
                    onTap: () => setState(() => _issue = i.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      decoration: BoxDecoration(
                        gradient: sel ? AppColors.gradient : null,
                        color: sel ? null : AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: sel ? Colors.transparent : AppColors.border),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(i.$2, size: 17, color: sel ? Colors.white : AppColors.textDim),
                        const SizedBox(width: 7),
                        Text(i.$1,
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: sel ? Colors.white : AppColors.textDim)),
                      ]),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 26),
            Row(children: [
              const Expanded(
                child: Text('Nearest roadside providers', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
              if (_tracking) const StatusChip(label: 'LIVE', color: AppColors.green, icon: Icons.circle),
            ]),
            const SizedBox(height: 12),
            if (snap.hasError)
              const _Notice(
                icon: Icons.cloud_off_rounded,
                text: 'Could not load providers. Check your connection - you can still call the emergency numbers below.',
              )
            else if (!snap.hasData)
              const ShimmerBox(height: 90, radius: 18)
            else if (targets.isEmpty)
              const _Notice(
                icon: Icons.info_outline_rounded,
                text: 'No verified roadside providers are registered yet. Please call Rescue 1122 or the Motorway helpline below.',
              )
            else ...[
              if (within.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: _Notice(
                    icon: Icons.near_me_disabled_rounded,
                    text: 'No provider within 15 km of your location. Showing the closest available ones.',
                  ),
                ),
              for (var i = 0; i < targets.length; i++)
                FadeSlideIn(
                  key: ValueKey(targets[i].provider.userId),
                  delayMs: 60 * i,
                  child: _SosProviderTile(item: targets[i], isNearest: i == 0),
                ),
            ],
            const SizedBox(height: 22),
            const Text('Emergency numbers', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Row(children: [
              _numberTile(context, 'Rescue', '1122'),
              const SizedBox(width: 10),
              _numberTile(context, 'Police', '15'),
              const SizedBox(width: 10),
              _numberTile(context, 'Motorway', '130'),
            ]),
            const SizedBox(height: 22),
            GradientButton(
              label: targets.isEmpty
                  ? 'No providers to alert'
                  : 'Alert ${targets.length} nearby provider${targets.length == 1 ? '' : 's'}',
              icon: Icons.sos_rounded,
              height: 58,
              loading: _sending,
              onPressed: canSend ? () => _send(targets) : null,
            ),
            const SizedBox(height: 14),
            const Text(
              AppDisclaimers.emergencyDisclaimer,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textDim, fontSize: 11, height: 1.5),
            ),
          ],
        );
      },
    );
  }

  Widget _locationCard(LocationController loc) {
    final err = loc.error;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: err != null ? AppColors.redLight.withValues(alpha: 0.5) : AppColors.border),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: (err != null ? AppColors.redLight : AppColors.green).withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: loc.loading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: AppColors.red))
              : Icon(err != null ? Icons.location_off_rounded : Icons.my_location_rounded,
                  size: 20, color: err != null ? AppColors.redLight : AppColors.green),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              loc.loading
                  ? 'Finding your location...'
                  : err != null
                      ? 'Location unavailable'
                      : loc.label,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 2),
            Text(
              err != null
                  ? err.message
                  : loc.isGps
                      ? 'GPS fix${loc.accuracy != null ? ' - accurate to ~${loc.accuracy!.round()} m' : ''}'
                      : 'Approximate area (GPS off)',
              style: const TextStyle(color: AppColors.textDim, fontSize: 12, height: 1.35),
            ),
            if (loc.outsideIslamabad)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text('You are outside Islamabad - providers shown are the closest registered ones.',
                    style: TextStyle(color: AppColors.gold, fontSize: 11.5, height: 1.35)),
              ),
          ]),
        ),
        if (err != null)
          TextButton(
            onPressed: () async {
              await LocationService.openSettings(err);
              _startTracking();
            },
            child: const Text('Fix', style: TextStyle(color: AppColors.redLight, fontWeight: FontWeight.w700)),
          )
        else
          IconButton(
            onPressed: loc.loading ? null : _startTracking,
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textDim),
          ),
      ]),
    );
  }

  Widget _numberTile(BuildContext context, String label, String number) => Expanded(
        child: Pressable(
          onTap: () => callNumber(context, number),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(children: [
              const Icon(Icons.call_rounded, color: AppColors.redLight, size: 20),
              const SizedBox(height: 6),
              Text(number, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              Text(label, style: const TextStyle(color: AppColors.textDim, fontSize: 11)),
            ]),
          ),
        ),
      );
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Notice({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: AppColors.gold, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(color: AppColors.gold, fontSize: 12, height: 1.45))),
        ]),
      );
}

class _SosProviderTile extends StatelessWidget {
  final NearbyProvider item;
  final bool isNearest;
  const _SosProviderTile({required this.item, required this.isNearest});

  @override
  Widget build(BuildContext context) {
    final p = item.provider;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isNearest ? AppColors.red.withValues(alpha: 0.6) : AppColors.border),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: AppColors.red.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(13)),
          child: const Icon(Icons.emergency_rounded, color: AppColors.redLight, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(
                child: Text(p.businessName,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              if (isNearest) ...[const SizedBox(width: 6), const StatusChip(label: 'NEAREST', color: AppColors.redLight)],
            ]),
            const SizedBox(height: 4),
            Row(children: [
              Text('~${formatKm(item.km)} away', style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
              const SizedBox(width: 8),
              StatusChip(
                label: p.isOpenNow ? 'AVAILABLE' : 'CLOSED',
                color: p.isOpenNow ? AppColors.green : AppColors.textDim,
              ),
            ]),
          ]),
        ),
        IconButton(
          onPressed: () => openDirections(context, p.latitude, p.longitude),
          icon: const Icon(Icons.directions_rounded, color: AppColors.textDim),
        ),
        IconButton(
          onPressed: () => callNumber(context, p.phone),
          style: IconButton.styleFrom(backgroundColor: AppColors.red),
          icon: const Icon(Icons.call_rounded, color: Colors.white, size: 20),
        ),
      ]),
    );
  }
}

/// Live status of a sent request (open -> claimed -> completed / cancelled).
class _TrackingView extends StatelessWidget {
  final String requestId;
  final Repository repo;
  final VoidCallback onDone;
  const _TrackingView({super.key, required this.requestId, required this.repo, required this.onDone});

  Future<void> _cancel(BuildContext context) async {
    try {
      await repo.setEmergencyStatus(requestId, SosStatus.cancelled);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AuthService.friendlyError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<EmergencyRequest?>(
      stream: repo.watchEmergency(requestId),
      builder: (context, snap) {
        final r = snap.data;
        if (r == null) {
          return const Center(child: CircularProgressIndicator(color: AppColors.red));
        }
        final open = r.status == SosStatus.open;
        final claimed = r.status == SosStatus.claimed;
        final done = r.status == SosStatus.completed;

        final String title = open
            ? 'Alert sent'
            : claimed
                ? 'Help is on the way'
                : done
                    ? 'Marked as completed'
                    : 'Request cancelled';
        final String subtitle = open
            ? 'Waiting for a nearby provider to accept. You will see them here the moment they do.'
            : claimed
                ? '${r.providerName ?? 'A provider'} accepted your request. Call them to share details.'
                : done
                    ? 'The provider marked this request as completed.'
                    : 'You cancelled this emergency request.';

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 30, 20, 130),
          children: [
            Center(
              child: open
                  ? PulseRings(
                      size: 190,
                      child: Container(
                        padding: const EdgeInsets.all(26),
                        decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: AppColors.red.withValues(alpha: 0.5), blurRadius: 30)],
                        ),
                        child: const Icon(Icons.wifi_tethering_rounded, color: Colors.white, size: 44),
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: (claimed || done ? AppColors.green : AppColors.textDim).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        claimed || done ? Icons.check_circle_rounded : Icons.cancel_rounded,
                        size: 64,
                        color: claimed || done ? AppColors.green : AppColors.textDim,
                      ),
                    ),
            ),
            const SizedBox(height: 26),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(subtitle,
                textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textDim, height: 1.5)),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(children: [
                _row(Icons.report_problem_outlined, 'Issue', r.issue),
                const SizedBox(height: 10),
                _row(Icons.location_on_outlined, 'Location', r.areaLabel),
                const SizedBox(height: 10),
                _row(Icons.notifications_active_outlined, 'Providers alerted', '${r.targetProviderIds.length}'),
              ]),
            ),
            if (claimed) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.green.withValues(alpha: 0.35)),
                ),
                child: Row(children: [
                  const Icon(Icons.support_agent_rounded, color: AppColors.green, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(r.providerName ?? 'Provider', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                  IconButton(
                    onPressed: () => callNumber(context, r.providerPhone ?? ''),
                    style: IconButton.styleFrom(backgroundColor: AppColors.green),
                    icon: const Icon(Icons.call_rounded, color: Colors.white),
                  ),
                ]),
              ),
            ],
            const SizedBox(height: 22),
            if (open || claimed)
              OutlinedButton(
                onPressed: () => _cancel(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.redLight,
                  side: const BorderSide(color: AppColors.redLight),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Cancel request'),
              )
            else
              GradientButton(label: 'Done', onPressed: onDone),
            const SizedBox(height: 14),
            const Text(
              AppDisclaimers.emergencyDisclaimer,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textDim, fontSize: 11, height: 1.5),
            ),
          ],
        );
      },
    );
  }

  Widget _row(IconData icon, String k, String v) => Row(children: [
        Icon(icon, size: 18, color: AppColors.redLight),
        const SizedBox(width: 10),
        Text(k, style: const TextStyle(color: AppColors.textDim, fontSize: 13)),
        const Spacer(),
        Flexible(child: Text(v, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
      ]);
}
