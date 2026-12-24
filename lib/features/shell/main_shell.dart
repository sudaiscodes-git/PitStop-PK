import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/config/constants.dart';
import '../../services/location_controller.dart';
import '../customer/ai/ai_chat_screen.dart';
import '../customer/booking/my_bookings_screen.dart';
import '../customer/emergency/emergency_screen.dart';
import '../customer/home/home_screen.dart';
import '../customer/profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  final Set<int> _visited = {0};

  @override
  void initState() {
    super.initState();
    // Ask for GPS once, silently falls back to the Islamabad centre.
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<LocationController>().useGps());
  }

  void _go(int i) => setState(() {
        _index = i;
        _visited.add(i);
      });

  Widget _page(int i) {
    // Tabs are built lazily the first time they are opened, then kept alive.
    if (!_visited.contains(i)) return const SizedBox.shrink();
    switch (i) {
      case 0:
        return HomeScreen(onOpenTab: _go);
      case 1:
        return const MyBookingsScreen();
      case 2:
        return const EmergencyScreen();
      case 3:
        return const AiChatScreen();
      default:
        return const ProfileScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          for (var i = 0; i < 5; i++)
            Positioned.fill(
              child: IgnorePointer(
                ignoring: _index != i,
                child: AnimatedOpacity(
                  opacity: _index == i ? 1 : 0,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOut,
                  child: AnimatedSlide(
                    offset: _index == i ? Offset.zero : const Offset(0, 0.02),
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOut,
                    child: _page(i),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _NavBar(index: _index, onTap: _go),
    );
  }
}

class _NavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _NavBar({required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_rounded, 'Home'),
      (Icons.event_note_rounded, 'Bookings'),
      (Icons.sos_rounded, 'SOS'),
      (Icons.auto_awesome_rounded, 'AI'),
      (Icons.person_rounded, 'Profile'),
    ];
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.97),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 24, offset: const Offset(0, 8))],
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: _NavItem(
                    icon: items[i].$1,
                    label: items[i].$2,
                    selected: index == i,
                    isSos: i == 2,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool isSos;
  const _NavItem({required this.icon, required this.label, required this.selected, required this.isSos});

  @override
  Widget build(BuildContext context) {
    final active = selected || isSos;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        gradient: isSos ? AppColors.gradient : null,
        color: (!isSos && selected) ? AppColors.red.withValues(alpha: 0.16) : null,
        borderRadius: BorderRadius.circular(18),
        boxShadow: isSos
            ? [BoxShadow(color: AppColors.red.withValues(alpha: selected ? 0.55 : 0.3), blurRadius: 16, offset: const Offset(0, 4))]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedScale(
            scale: selected ? 1.15 : 1,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutBack,
            child: Icon(icon, size: 23, color: isSos ? Colors.white : (selected ? AppColors.redLight : AppColors.textDim)),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: isSos ? Colors.white : (selected ? AppColors.redLight : AppColors.textDim),
            ),
          ),
        ],
      ),
    );
  }
}
