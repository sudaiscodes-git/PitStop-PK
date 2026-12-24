import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/config/categories.dart';
import '../../../app/config/constants.dart';
import '../../../app/utils/geo.dart';
import '../../../app/utils/routes.dart';
import '../../../services/location_controller.dart';
import '../../../services/repository.dart';
import '../../../shared/models/provider_model.dart';
import '../../../shared/widgets/ui.dart';
import 'provider_detail_screen.dart';

/// Live list of verified workshops from Firestore, sorted by real distance.
/// [category] == null means "all services".
class ProviderListScreen extends StatefulWidget {
  final ServiceCategory? category;
  const ProviderListScreen({super.key, this.category});

  @override
  State<ProviderListScreen> createState() => _ProviderListScreenState();
}

class _ProviderListScreenState extends State<ProviderListScreen> {
  final _repo = Repository();
  late final Stream<List<ProviderModel>> _stream = _repo.verifiedProviders();
  String _query = '';
  String _filter = 'Nearest';

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocationController>();
    final cat = widget.category;

    return Scaffold(
      body: StreamBuilder<List<ProviderModel>>(
        stream: _stream,
        builder: (context, snap) {
          Widget body;
          if (snap.hasError) {
            body = SliverToBoxAdapter(
              child: SizedBox(
                height: 360,
                child: EmptyState(
                  icon: Icons.cloud_off_rounded,
                  title: 'Could not load workshops',
                  subtitle: 'Check your internet connection and Firestore rules, then try again.',
                ),
              ),
            );
          } else if (!snap.hasData) {
            body = SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => const Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 14),
                  child: ShimmerBox(height: 132, radius: 22),
                ),
                childCount: 4,
              ),
            );
          } else {
            var items = rankByDistance(snap.data!, loc.lat, loc.lng, categoryId: cat?.id);
            final q = _query.trim().toLowerCase();
            if (q.isNotEmpty) {
              items = items
                  .where((i) =>
                      i.provider.businessName.toLowerCase().contains(q) ||
                      i.provider.area.toLowerCase().contains(q) ||
                      i.provider.categories.any((c) => (categoryById(c)?.name ?? '').toLowerCase().contains(q)))
                  .toList();
            }
            if (_filter == 'Open now') items = items.where((i) => i.provider.isOpenNow).toList();
            if (_filter == 'Top rated') {
              items.sort((a, b) => b.provider.ratingAvg.compareTo(a.provider.ratingAvg));
            }
            if (items.isEmpty) {
              body = SliverToBoxAdapter(
                child: SizedBox(
                  height: 360,
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No workshops found',
                    subtitle: snap.data!.isEmpty
                        ? 'No verified providers have joined yet. Check back soon.'
                        : 'Try a different search, filter or area.',
                  ),
                ),
              );
            } else {
              body = SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                    child: FadeSlideIn(
                      key: ValueKey('${items[i].provider.userId}-$_filter-$q'),
                      delayMs: 60 * (i < 6 ? i : 6),
                      child: ProviderCard(
                        item: items[i],
                        onTap: () => Navigator.push(
                          context,
                          AppRoutes.push(ProviderDetailScreen(provider: items[i].provider, distanceKm: items[i].km)),
                        ),
                      ),
                    ),
                  ),
                  childCount: items.length,
                ),
              );
            }
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 190,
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
                  titlePadding: const EdgeInsetsDirectional.only(start: 60, bottom: 14),
                  title: Text(cat?.name ?? 'All services', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                  background: Stack(fit: StackFit.expand, children: [
                    if (cat != null)
                      Hero(tag: 'cat-${cat.id}', child: NetImage(url: cat.image, fallbackIcon: cat.icon))
                    else
                      Container(decoration: const BoxDecoration(gradient: AppColors.gradient)),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.black.withValues(alpha: 0.25), AppColors.bg],
                          stops: const [0.3, 1],
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Icon(Icons.near_me_rounded, size: 14, color: AppColors.redLight),
                      const SizedBox(width: 6),
                      Text('Sorted from ${loc.label}',
                          style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
                    ]),
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: (v) => setState(() => _query = v),
                      decoration: const InputDecoration(
                        hintText: 'Search workshop or area...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['Nearest', 'Open now', 'Top rated'].map((f) {
                          final sel = _filter == f;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(f),
                              selected: sel,
                              showCheckmark: false,
                              selectedColor: AppColors.red,
                              backgroundColor: AppColors.card,
                              labelStyle: TextStyle(
                                color: sel ? Colors.white : AppColors.textDim,
                                fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                                fontSize: 12.5,
                              ),
                              side: BorderSide(color: sel ? AppColors.red : AppColors.border),
                              onSelected: (_) => setState(() => _filter = f),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ]),
                ),
              ),
              body,
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          );
        },
      ),
    );
  }
}

class ProviderCard extends StatelessWidget {
  final NearbyProvider item;
  final VoidCallback onTap;
  const ProviderCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = item.provider;
    final firstCat = p.categories.isNotEmpty ? categoryById(p.categories.first) : null;
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(firstCat?.icon ?? Icons.build_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text(p.businessName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                  ),
                  if (p.isVerified) const Icon(Icons.verified_rounded, color: Color(0xFF4DA3FF), size: 18),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textDim),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(p.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
                  ),
                ]),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            const Icon(Icons.star_rounded, color: AppColors.gold, size: 17),
            const SizedBox(width: 3),
            Text(p.ratingAvg.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            Text(' (${p.totalReviews})', style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
            const SizedBox(width: 12),
            StatusChip(label: formatKm(item.km), color: AppColors.redLight, icon: Icons.near_me_rounded),
            const SizedBox(width: 8),
            StatusChip(
              label: p.isOpenNow ? 'OPEN' : 'CLOSED',
              color: p.isOpenNow ? AppColors.green : AppColors.textDim,
            ),
            const Spacer(),
            if (p.is24h) const StatusChip(label: '24/7', color: AppColors.gold),
          ]),
          if (p.categories.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: p.categories.take(4).map((id) {
                final c = categoryById(id);
                if (c == null) return const SizedBox.shrink();
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: AppColors.cardHi, borderRadius: BorderRadius.circular(20)),
                  child: Text(c.name, style: const TextStyle(fontSize: 10.5, color: AppColors.textDim)),
                );
              }).toList(),
            ),
          ],
        ]),
      ),
    );
  }
}
