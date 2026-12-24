import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../app/config/categories.dart';
import '../../../app/config/constants.dart';
import '../../../services/auth_service.dart';
import '../../../services/repository.dart';
import '../../../shared/models/booking_model.dart';
import '../../../shared/widgets/ui.dart';

String bookingWhen(DateTime d) {
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final mm = d.minute.toString().padLeft(2, '0');
  return '${d.day} ${m[d.month - 1]}, $h:$mm ${d.hour >= 12 ? 'PM' : 'AM'}';
}

({String label, Color color}) bookingStatusStyle(BookingStatus s) {
  switch (s) {
    case BookingStatus.requested:
      return (label: 'PENDING', color: AppColors.gold);
    case BookingStatus.accepted:
      return (label: 'CONFIRMED', color: AppColors.green);
    case BookingStatus.declined:
      return (label: 'DECLINED', color: AppColors.redLight);
    case BookingStatus.completed:
      return (label: 'COMPLETED', color: const Color(0xFF4DA3FF));
    case BookingStatus.cancelled:
      return (label: 'CANCELLED', color: AppColors.textDim);
  }
}

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final _repo = Repository();
  late final Stream<List<BookingModel>> _stream =
      _repo.customerBookings(FirebaseAuth.instance.currentUser!.uid);

  Future<void> _cancel(BookingModel b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Cancel booking?'),
        content: Text('Your request with ${b.providerName} will be cancelled.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel booking', style: TextStyle(color: AppColors.redLight)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _repo.setBookingStatus(b.id, BookingStatus.cancelled);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AuthService.friendlyError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: DefaultTabController(
        length: 2,
        child: Column(children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('My bookings', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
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
              tabs: const [Tab(text: 'Active'), Tab(text: 'History')],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<List<BookingModel>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return const EmptyState(
                    icon: Icons.cloud_off_rounded,
                    title: 'Could not load bookings',
                    subtitle: 'Check your connection and try again.',
                  );
                }
                if (!snap.hasData) {
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                    children: const [
                      ShimmerBox(height: 120, radius: 20),
                      SizedBox(height: 14),
                      ShimmerBox(height: 120, radius: 20),
                    ],
                  );
                }
                final all = snap.data!;
                return TabBarView(children: [
                  _list(all.where((b) => b.isActive).toList(), active: true),
                  _list(all.where((b) => !b.isActive).toList(), active: false),
                ]);
              },
            ),
          ),
        ]),
      ),
    );
  }

  Widget _list(List<BookingModel> items, {required bool active}) {
    if (items.isEmpty) {
      return EmptyState(
        icon: active ? Icons.event_available_rounded : Icons.history_rounded,
        title: active ? 'No active bookings' : 'No past bookings',
        subtitle: active
            ? 'Book a workshop from the Home tab and it will show up here in real time.'
            : 'Completed and cancelled bookings will appear here.',
      );
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final b = items[i];
        final st = bookingStatusStyle(b.status);
        final cat = categoryById(b.category);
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
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.red.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(13)),
                  child: Icon(cat?.icon ?? Icons.build_rounded, color: AppColors.redLight, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(b.providerName.isEmpty ? 'Workshop' : b.providerName,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(cat?.name ?? b.category, style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
                  ]),
                ),
                StatusChip(label: st.label, color: st.color),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                const Icon(Icons.schedule_rounded, size: 15, color: AppColors.textDim),
                const SizedBox(width: 6),
                Text(bookingWhen(b.scheduledTime), style: const TextStyle(fontSize: 13)),
              ]),
              if (b.isActive) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => _cancel(b),
                    child: const Text('Cancel', style: TextStyle(color: AppColors.redLight)),
                  ),
                ),
              ],
            ]),
          ),
        );
      },
    );
  }
}
