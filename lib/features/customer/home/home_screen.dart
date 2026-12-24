import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/config/categories.dart';
import '../../../app/config/constants.dart';
import '../../../app/data/islamabad_areas.dart';
import '../../../app/utils/geo.dart';
import '../../../app/utils/routes.dart';
import '../../../services/location_controller.dart';
import '../../../services/repository.dart';
import '../../../shared/models/provider_model.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/widgets/ui.dart';
import '../booking/provider_detail_screen.dart';
import '../booking/provider_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onOpenTab;
  const HomeScreen({super.key, required this.onOpenTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = Repository();
  late final Stream<List<ProviderModel>> _providers = _repo.verifiedProviders();

  void _openArea() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AreaPicker(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocationController>();
    final user = context.watch<UserModel>();
    final firstName = user.name.trim().split(' ').first;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: FadeSlideIn(
                child: Row(
                  children: [
                    Expanded(
                      child: Pressable(
                        onTap: _openArea,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Icon(loc.isGps ? Icons.my_location_rounded : Icons.location_on_rounded,
                                  size: 14, color: AppColors.redLight),
                              const SizedBox(width: 5),
                              Text(loc.loading ? 'LOCATING...' : 'YOUR LOCATION',
                                  style: const TextStyle(
                                      fontSize: 10, letterSpacing: 1.4, color: AppColors.textDim, fontWeight: FontWeight.w700)),
                            ]),
                            const SizedBox(height: 3),
                            Row(children: [
                              Flexible(
                                child: Text(loc.label,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                              ),
                              const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.redLight),
                            ]),
                          ],
                        ),
                      ),
                    ),
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.red,
                      child: Text(user.initials, style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (loc.outsideIslamabad)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.info_outline_rounded, color: AppColors.gold, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('Your GPS is outside Islamabad. Tap the location above to browse an Islamabad area instead.',
                          style: TextStyle(color: AppColors.gold.withValues(alpha: 0.95), fontSize: 12, height: 1.4)),
                    ),
                  ]),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: FadeSlideIn(
                delayMs: 60,
                child: Text('Hi, $firstName.\nWhat does your car need?',
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, height: 1.2)),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: FadeSlideIn(
                delayMs: 120,
                child: Pressable(
                  onTap: () => Navigator.push(context, AppRoutes.push(const ProviderListScreen())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(children: [
                      Icon(Icons.search_rounded, color: AppColors.textDim),
                      SizedBox(width: 12),
                      Text('Search workshops, services, areas', style: TextStyle(color: AppColors.textDim)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: FadeSlideIn(delayMs: 180, child: _sosCard()),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: FadeSlideIn(delayMs: 240, child: _aiCard()),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 28, 20, 14),
              child: Text('Services', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.92,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) => FadeSlideIn(
                  delayMs: 80 * (i % 8),
                  child: _CategoryTile(category: serviceCategories[i]),
                ),
                childCount: serviceCategories.length,
              ),
            ),
          ),
          SliverToBoxAdapter(child: _nearest(loc)),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }

  Widget _sosCard() => Pressable(
        onTap: () => widget.onOpenTab(2),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFB3121F), Color(0xFF5E0A12)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: AppColors.red.withValues(alpha: 0.3), blurRadius: 22, offset: const Offset(0, 10))],
          ),
          child: Row(children: [
            PulseRings(
              size: 64,
              color: Colors.white,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.sos_rounded, color: AppColors.red, size: 26),
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Roadside emergency?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                SizedBox(height: 3),
                Text('Share your live location and alert the nearest verified providers.',
                    style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4)),
              ]),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          ]),
        ),
      );

  Widget _aiCard() => Pressable(
        onTap: () => widget.onOpenTab(3),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(gradient: AppColors.gradient, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Ask PitStop AI', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                SizedBox(height: 2),
                Text('Describe the problem, get the right service.',
                    style: TextStyle(color: AppColors.textDim, fontSize: 12)),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textDim),
          ]),
        ),
      );

  Widget _nearest(LocationController loc) => StreamBuilder<List<ProviderModel>>(
        stream: _providers,
        builder: (context, snap) {
          if (snap.hasError) return const SizedBox.shrink();
          if (!snap.hasData) {
            return const Padding(
              padding: EdgeInsets.fromLTRB(20, 28, 20, 0),
              child: ShimmerBox(height: 150, radius: 20),
            );
          }
          final ranked = rankByDistance(snap.data!, loc.lat, loc.lng).take(8).toList();
          if (ranked.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 30, 20, 14),
                child: Text('Nearest workshops', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
              ),
              SizedBox(
                height: 168,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: ranked.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => FadeSlideIn(
                    delayMs: 60 * i,
                    from: const Offset(0.2, 0),
                    child: _MiniProviderCard(item: ranked[i]),
                  ),
                ),
              ),
            ],
          );
        },
      );
}

class _CategoryTile extends StatelessWidget {
  final ServiceCategory category;
  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () => Navigator.push(context, AppRoutes.push(ProviderListScreen(category: category))),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 14, offset: const Offset(0, 6))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(fit: StackFit.expand, children: [
              Hero(tag: 'cat-${category.id}', child: NetImage(url: category.image, fallbackIcon: category.icon)),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withValues(alpha: 0.05), AppColors.bg.withValues(alpha: 0.95)],
                    stops: const [0.25, 1],
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.red,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(category.tag,
                      style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1, color: Colors.white)),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), shape: BoxShape.circle),
                  child: Icon(category.icon, size: 16, color: Colors.white),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                    const SizedBox(height: 2),
                    Text(category.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textDim, fontSize: 10.5, height: 1.3)),
                  ],
                ),
              ),
            ]),
          ),
        ),
      );
}

class _MiniProviderCard extends StatelessWidget {
  final NearbyProvider item;
  const _MiniProviderCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final p = item.provider;
    return Pressable(
      onTap: () => Navigator.push(context, AppRoutes.push(ProviderDetailScreen(provider: p, distanceKm: item.km))),
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(color: AppColors.red.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
              child: Icon(categoryById(p.categories.isNotEmpty ? p.categories.first : '')?.icon ?? Icons.build_rounded,
                  color: AppColors.redLight, size: 20),
            ),
            const Spacer(),
            StatusChip(
              label: p.isOpenNow ? 'OPEN' : 'CLOSED',
              color: p.isOpenNow ? AppColors.green : AppColors.textDim,
            ),
          ]),
          const Spacer(),
          Text(p.businessName, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.star_rounded, color: AppColors.gold, size: 15),
            const SizedBox(width: 3),
            Text(p.ratingAvg.toStringAsFixed(1), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(width: 10),
            const Icon(Icons.near_me_rounded, color: AppColors.textDim, size: 13),
            const SizedBox(width: 3),
            Text(formatKm(item.km), style: const TextStyle(fontSize: 12, color: AppColors.textDim)),
          ]),
        ]),
      ),
    );
  }
}

class _AreaPicker extends StatefulWidget {
  const _AreaPicker();

  @override
  State<_AreaPicker> createState() => _AreaPickerState();
}

class _AreaPickerState extends State<_AreaPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final loc = context.read<LocationController>();
    final areas = islamabadAreas.where((a) => a.name.toLowerCase().contains(_q.toLowerCase())).toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(children: [
          const SizedBox(height: 10),
          Container(width: 44, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4))),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Choose location', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
            child: TextField(
              onChanged: (v) => setState(() => _q = v),
              decoration: const InputDecoration(hintText: 'Search sector or area (F-10, DHA, Bahria...)', prefixIcon: Icon(Icons.search_rounded)),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.my_location_rounded, color: AppColors.redLight),
            title: const Text('Use my current location', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('GPS', style: TextStyle(color: AppColors.textDim)),
            onTap: () {
              loc.useGps();
              Navigator.pop(context);
            },
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: ListView.builder(
              itemCount: areas.length,
              itemBuilder: (_, i) => ListTile(
                leading: const Icon(Icons.location_on_outlined, color: AppColors.textDim),
                title: Text(areas[i].name),
                onTap: () {
                  loc.setArea(areas[i]);
                  Navigator.pop(context);
                },
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
