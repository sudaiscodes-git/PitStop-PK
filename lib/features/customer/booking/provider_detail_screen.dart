import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../app/config/categories.dart';
import '../../../app/config/constants.dart';
import '../../../app/utils/geo.dart';
import '../../../app/utils/launcher.dart';
import '../../../services/auth_service.dart';
import '../../../services/repository.dart';
import '../../../shared/models/booking_model.dart';
import '../../../shared/models/provider_model.dart';
import '../../../shared/widgets/ui.dart';

class ProviderDetailScreen extends StatelessWidget {
  final ProviderModel provider;
  final double distanceKm;
  const ProviderDetailScreen({super.key, required this.provider, required this.distanceKm});

  @override
  Widget build(BuildContext context) {
    final p = provider;
    final first = p.categories.isNotEmpty ? categoryById(p.categories.first) : null;

    return Scaffold(
      body: Stack(children: [
        CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 230,
              backgroundColor: AppColors.bg,
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: Pressable(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  ),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(fit: StackFit.expand, children: [
                  if (first != null)
                    NetImage(url: first.image, fallbackIcon: first.icon)
                  else
                    Container(decoration: const BoxDecoration(gradient: AppColors.gradient)),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black.withValues(alpha: 0.2), AppColors.bg],
                        stops: const [0.3, 1],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 140),
                child: FadeSlideIn(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                        child: Text(p.businessName,
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.2)),
                      ),
                      if (p.isVerified)
                        const StatusChip(label: 'VERIFIED', color: Color(0xFF4DA3FF), icon: Icons.verified_rounded),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.star_rounded, color: AppColors.gold, size: 18),
                      const SizedBox(width: 4),
                      Text(p.ratingAvg.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('  (${p.totalReviews} reviews)', style: const TextStyle(color: AppColors.textDim, fontSize: 13)),
                    ]),
                    const SizedBox(height: 18),
                    Row(children: [
                      _stat(Icons.near_me_rounded, formatKm(distanceKm), 'Away'),
                      const SizedBox(width: 10),
                      _stat(Icons.schedule_rounded, p.isOpenNow ? 'Open' : 'Closed', p.hoursLabel,
                          color: p.isOpenNow ? AppColors.green : AppColors.textDim),
                      const SizedBox(width: 10),
                      _stat(Icons.payments_outlined, 'Cash', 'On service'),
                    ]),
                    const SizedBox(height: 22),
                    _info(Icons.location_on_outlined, 'Address', p.address),
                    if (p.priceRange.isNotEmpty) _info(Icons.sell_outlined, 'Price range', p.priceRange),
                    const SizedBox(height: 10),
                    const Text('Services', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: p.categories.map((id) {
                        final c = categoryById(id);
                        if (c == null) return const SizedBox.shrink();
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(c.icon, size: 16, color: AppColors.redLight),
                            const SizedBox(width: 6),
                            Text(c.name, style: const TextStyle(fontSize: 12.5)),
                          ]),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    Row(children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => openDirections(context, p.latitude, p.longitude),
                          icon: const Icon(Icons.directions_rounded, size: 18),
                          label: const Text('Directions'),
                          style: _outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => callNumber(context, p.phone),
                          icon: const Icon(Icons.call_rounded, size: 18),
                          label: const Text('Call'),
                          style: _outlined,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 22),
                    const Text(
                      'PitStop PK is a connector and does not guarantee service quality or arrival time. '
                      'Payment is made in cash directly to the provider.',
                      style: TextStyle(color: AppColors.textDim, fontSize: 11.5, height: 1.5),
                    ),
                  ]),
                ),
              ),
            ),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + MediaQuery.of(context).padding.bottom),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: const Border(top: BorderSide(color: AppColors.border)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 20)],
            ),
            child: GradientButton(
              label: 'Book this workshop',
              icon: Icons.event_available_rounded,
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => _BookingSheet(provider: p),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  static final ButtonStyle _outlined = OutlinedButton.styleFrom(
    foregroundColor: AppColors.text,
    side: const BorderSide(color: AppColors.border),
    padding: const EdgeInsets.symmetric(vertical: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  );

  Widget _stat(IconData icon, String value, String label, {Color color = AppColors.redLight}) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 2),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textDim, fontSize: 10.5)),
          ]),
        ),
      );

  Widget _info(IconData icon, String title, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: AppColors.redLight),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: AppColors.textDim, fontSize: 11.5)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14, height: 1.4)),
            ]),
          ),
        ]),
      );
}

class _BookingSheet extends StatefulWidget {
  final ProviderModel provider;
  const _BookingSheet({required this.provider});

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  late String _category = widget.provider.categories.isNotEmpty ? widget.provider.categories.first : 'other';
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 11, minute: 0);
  final _notes = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  DateTime get _scheduled => DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);

  String _fmtDate(DateTime d) {
    const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t != null) setState(() => _time = t);
  }

  Future<void> _confirm() async {
    final messenger = ScaffoldMessenger.of(context);
    if (!_scheduled.isAfter(DateTime.now())) {
      messenger.showSnackBar(const SnackBar(content: Text('Pick a time in the future.')));
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      await Repository().createBooking(BookingModel(
        id: '',
        customerId: user.uid,
        customerName: user.displayName ?? '',
        providerId: widget.provider.userId,
        providerName: widget.provider.businessName,
        category: _category,
        status: BookingStatus.requested,
        scheduledTime: _scheduled,
        createdAt: DateTime.now(),
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      ));
      if (!mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(const SnackBar(content: Text('Booking request sent. You will see updates under Bookings.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(AuthService.friendlyError(e))));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(
            child: Container(width: 44, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4))),
          ),
          const SizedBox(height: 18),
          const Text('Book a service', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(widget.provider.businessName, style: const TextStyle(color: AppColors.textDim)),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.provider.categories.map((id) {
              final c = categoryById(id);
              if (c == null) return const SizedBox.shrink();
              final sel = _category == id;
              return ChoiceChip(
                label: Text(c.name),
                selected: sel,
                showCheckmark: false,
                selectedColor: AppColors.red,
                backgroundColor: AppColors.card,
                labelStyle: TextStyle(color: sel ? Colors.white : AppColors.textDim, fontSize: 12.5),
                side: BorderSide(color: sel ? AppColors.red : AppColors.border),
                onSelected: (_) => setState(() => _category = id),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _pickerTile(Icons.calendar_today_rounded, _fmtDate(_date), _pickDate)),
            const SizedBox(width: 12),
            Expanded(child: _pickerTile(Icons.schedule_rounded, _time.format(context), _pickTime)),
          ]),
          const SizedBox(height: 14),
          TextField(
            controller: _notes,
            maxLines: 2,
            decoration: const InputDecoration(hintText: 'Notes (car model, problem...) - optional'),
          ),
          const SizedBox(height: 18),
          GradientButton(label: 'Send booking request', loading: _saving, onPressed: _confirm),
          const SizedBox(height: 10),
          const Center(
            child: Text('Pay in cash on service. The provider will confirm your slot.',
                style: TextStyle(color: AppColors.textDim, fontSize: 11.5)),
          ),
        ]),
      ),
    );
  }

  Widget _pickerTile(IconData icon, String text, VoidCallback onTap) => Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(children: [
            Icon(icon, size: 18, color: AppColors.redLight),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5))),
          ]),
        ),
      );
}
