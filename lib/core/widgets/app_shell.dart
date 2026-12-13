import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/snackbars.dart';
import 'package:volunteer_events_organizer/core/widgets/brand_logo.dart';

enum AppSection { home, events, profile }

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.section, required this.child});

  final AppSection section;
  final Widget child;

  static void goTo(BuildContext context, AppSection target) {
    final String route = switch (target) {
      AppSection.home => AppRoutes.home,
      AppSection.events => AppRoutes.events,
      AppSection.profile => AppRoutes.profile,
    };

    if (ModalRoute.of(context)?.settings.name == route) return;
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Sidebar(selected: section),
          Expanded(
            child: Column(
              children: [
                const _TopBar(),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.selected});

  final AppSection selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 184,
      color: AppColors.sidebarBackground,
      padding: const EdgeInsets.all(AppSpacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.small),
          const BrandLogo(showTagline: false, size: 32),
          const SizedBox(height: AppSpacing.xLarge),
          _NavItem(
            icon: Icons.home_outlined,
            label: 'Головна',
            selected: selected == AppSection.home,
            onTap: () => AppShell.goTo(context, AppSection.home),
          ),
          const SizedBox(height: AppSpacing.small),
          _NavItem(
            icon: Icons.calendar_today_outlined,
            label: 'Заходи',
            selected: selected == AppSection.events,
            onTap: () => AppShell.goTo(context, AppSection.events),
          ),
          const SizedBox(height: AppSpacing.small),
          _NavItem(
            icon: Icons.person_outline,
            label: 'Профіль',
            selected: selected == AppSection.profile,
            onTap: () => AppShell.goTo(context, AppSection.profile),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Довідка',
            onPressed: () => showComingSoon(context),
            icon: const Icon(
              Icons.help_outline,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.large);
    final color = selected ? AppColors.primary : AppColors.textSecondary;

    return Material(
      color: selected ? AppColors.primaryContainer : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: SizedBox(
          height: AppSpacing.controlHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
            child: Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: AppSpacing.small),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.large),
      decoration: const BoxDecoration(
        color: AppColors.pageBackground,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          const Icon(Icons.eco_outlined, size: 20, color: AppColors.primary),
          const SizedBox(width: AppSpacing.small),
          const Text(
            'VolunteerEvent',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Сповіщення',
            onPressed: () => showComingSoon(context),
            icon: const Icon(Icons.notifications_none_outlined),
          ),
          const SizedBox(width: AppSpacing.small),
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () => AppShell.goTo(context, AppSection.profile),
            child: const CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary,
              child: Icon(
                Icons.person_outline,
                size: 16,
                color: AppColors.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
