import 'package:flutter/material.dart';
import '../../../app/config/categories.dart';
import '../../../app/config/constants.dart';
import '../../../app/utils/launcher.dart';
import '../../../services/auth_service.dart';
import '../../../services/repository.dart';
import '../../../shared/models/booking_model.dart';
import '../../../shared/models/emergency_model.dart';
import '../../../shared/models/provider_model.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/widgets/ui.dart';
import '../../customer/booking/my_bookings_screen.dart' show bookingStatusStyle, bookingWhen;

/// Minimal provider side: see bookings and emergency requests in real time.
class ProviderDashboard extends StatefulWidget {
  final UserModel user;
  const ProviderDashboard({super.key, required this.user});

  @override
  State<ProviderDashboard> createState() => _ProviderDashboardState();
}

class _ProviderDashboardState extends State<ProviderDashboard> {
  final _repo = Repository();
  late final Stream<ProviderModel?> _profile = _repo.watchProvider(widget.user.uid);
  late final Stream<List<BookingModel>> _bookings = _repo.providerBookings(widget.user.uid);
  late final Stream<List<EmergencyRequest>> _sos = _repo.emergencyInbox(widget.user.uid);

  void _err(Object e) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AuthService.friendlyError(e))));

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: SafeArea(
          child: StreamBuilder<ProviderModel?>(
            stream: _profile,
            builder: (context, psnap) {
              final profile = psnap.data;
              return Column(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Provider dashboard', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                        Text(profile?.businessName ?? widget.user.name,
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      ]),
                    ),
                    IconButton(onPressed: AuthService().signOut, icon: const Icon(Icons.logout_rounded, color: AppColors.textDim)),
                  ]),
                ),
                if (profile != null && !profile.isVerified)
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
                    ),
                    child: const Row(children: [
                      Icon(Icons.hourglass_top_rounded, color: AppColors.gold, size: 20),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text('Your workshop is pending verification. Customers will see it once approved.',
                            style: TextStyle(color: AppColors.gold, fontSize: 12.5, height: 1.4)),
                      ),
                    ]),
                  ),
                Container(
                  margin: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TabBar(
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(gradient: AppColors.gradient, borderRadius: BorderRadius.circular(12)),
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.textDim,
                    labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                    tabs: const [Tab(text: 'Bookings'), Tab(text: 'Emergency')],
                  ),
                ),
                Expanded(
                  child: TabBarView(children: [
                    _bookingsTab(),
                    _sosTab(profile),
                  ]),
                ),
              ]);
            },
          ),
        ),
      ),
    );
  }

  Widget _bookingsTab() => StreamBuilder<List<BookingModel>>(
        stream: _bookings,
        builder: (context, snap) {
          if (snap.hasError) return const EmptyState(icon: Icons.cloud_off_rounded, title: 'Could not load', subtitle: 'Check your connection.');
          if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: AppColors.red));
          final items = snap.data!;
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.event_note_rounded,
              title: 'No bookings yet',
              subtitle: 'New customer requests will appear here instantly.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final b = items[i];
              final st = bookingStatusStyle(b.status);
              return FadeSlideIn(
                key: ValueKey(b.id),
                delayMs: 50 * (i < 6 ? i : 6),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                        child: Text(b.customerName.isEmpty ? 'Customer' : b.customerName,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      ),
                      StatusChip(label: st.label, color: st.color),
                    ]),
                    const SizedBox(height: 6),
                    Text('${categoryById(b.category)?.name ?? b.category}  -  ${bookingWhen(b.scheduledTime)}',
                        style: const TextStyle(color: AppColors.textDim, fontSize: 12.5)),
                    if (b.notes != null) ...[
                      const SizedBox(height: 6),
                      Text(b.notes!, style: const TextStyle(fontSize: 12.5, height: 1.4)),
                    ],
                    if (b.status == BookingStatus.requested) ...[
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _repo.setBookingStatus(b.id, BookingStatus.declined).catchError(_err),
                            style: OutlinedButton.styleFrom(foregroundColor: AppColors.redLight, side: const BorderSide(color: AppColors.redLight)),
                            child: const Text('Decline'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GradientButton(
                            label: 'Accept',
                            height: 44,
                            onPressed: () => _repo.setBookingStatus(b.id, BookingStatus.accepted).catchError(_err),
                          ),
                        ),
                      ]),
                    ],
                    if (b.status == BookingStatus.accepted) ...[
                      const SizedBox(height: 12),
                      GradientButton(
                        label: 'Mark completed',
                        height: 44,
                        onPressed: () => _repo.setBookingStatus(b.id, BookingStatus.completed).catchError(_err),
                      ),
                    ],
                  ]),
                ),
              );
            },
          );
        },
      );

  Widget _sosTab(ProviderModel? profile) => StreamBuilder<List<EmergencyRequest>>(
        stream: _sos,
        builder: (context, snap) {
          if (snap.hasError) return const EmptyState(icon: Icons.cloud_off_rounded, title: 'Could not load', subtitle: 'Check your connection.');
          if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: AppColors.red));
          final items = snap.data!
              .where((r) => r.status == SosStatus.open || r.providerId == widget.user.uid)
              .toList();
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.sos_rounded,
              title: 'No emergency requests',
              subtitle: 'Nearby SOS alerts from customers appear here the moment they are sent.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final r = items[i];
              final mine = r.providerId == widget.user.uid;
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: r.status == SosStatus.open ? AppColors.red : AppColors.border),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.sos_rounded, color: AppColors.redLight),
                    const SizedBox(width: 10),
                    Expanded(child: Text(r.issue, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                    StatusChip(
                      label: r.status == SosStatus.open ? 'NEW' : r.status.name.toUpperCase(),
                      color: r.status == SosStatus.open ? AppColors.redLight : AppColors.green,
                    ),
                  ]),
                  const SizedBox(height: 8),
                  Text('${r.customerName}  -  ${r.areaLabel}', style: const TextStyle(color: AppColors.textDim, fontSize: 12.5)),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => openDirections(context, r.lat, r.lng),
                        icon: const Icon(Icons.directions_rounded, size: 18),
                        label: const Text('Route'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => callNumber(context, r.customerPhone),
                        icon: const Icon(Icons.call_rounded, size: 18),
                        label: const Text('Call'),
                      ),
                    ),
                  ]),
                  if (r.status == SosStatus.open && profile != null) ...[
                    const SizedBox(height: 10),
                    GradientButton(
                      label: 'Accept this request',
                      height: 46,
                      onPressed: () => _repo.claimEmergency(r.id, profile).catchError(_err),
                    ),
                  ],
                  if (mine && r.status == SosStatus.claimed) ...[
                    const SizedBox(height: 10),
                    GradientButton(
                      label: 'Mark completed',
                      height: 46,
                      onPressed: () => _repo.setEmergencyStatus(r.id, SosStatus.completed).catchError(_err),
                    ),
                  ],
                ]),
              );
            },
          );
        },
      );
}
