import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/events/bloc/events_bloc.dart';
import 'package:volunteer_events_organizer/features/events/data/events_preferences.dart';
import 'package:volunteer_events_organizer/features/events/domain/event.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/event_card.dart';

class EventsListScreen extends StatefulWidget {
  const EventsListScreen({super.key});

  @override
  State<EventsListScreen> createState() => _EventsListScreenState();
}

class _EventsListScreenState extends State<EventsListScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<EventsBloc>();
    _searchController = TextEditingController(text: bloc.state.query);
    bloc.add(const EventsLoadRequested());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCreate() => Navigator.of(context).pushNamed(AppRoutes.eventCreate);

  @override
  Widget build(BuildContext context) {
    return AppShell(
      section: AppSection.events,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: BlocBuilder<EventsBloc, EventsState>(
            builder: (context, state) {
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.large,
                      AppSpacing.large,
                      AppSpacing.large,
                      AppSpacing.medium,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _Toolbar(
                        controller: _searchController,
                        state: state,
                        onCreate: _openCreate,
                      ),
                    ),
                  ),
                  ..._buildContent(state),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent(EventsState state) {
    final bloc = context.read<EventsBloc>();

    if (state.status == EventsStatus.initial ||
        state.status == EventsStatus.loading) {
      return const [
        SliverToBoxAdapter(child: LoadingView(label: 'Завантаження заходів…')),
      ];
    }
    if (state.status == EventsStatus.failure) {
      return [
        SliverToBoxAdapter(
          child: ErrorStateView(
            message: state.errorMessage ?? 'Не вдалося завантажити заходи',
            onRetry: () => bloc.add(const EventsLoadRequested()),
          ),
        ),
      ];
    }

    final events = state.visibleEvents;
    if (events.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: state.hasActiveFilters
              ? EmptyStateView(
                  icon: Icons.search_off,
                  title: 'Нічого не знайдено',
                  message:
                      'Спробуйте змінити пошуковий запит або скинути фільтри.',
                  actionLabel: 'Скинути фільтри',
                  onAction: () {
                    _searchController.clear();
                    bloc
                      ..add(const EventsSearchChanged(''))
                      ..add(const EventsFilterChanged(EventsFilter.all));
                    final status = state.statusFilter;
                    if (status != null)
                      bloc.add(EventsStatusFilterToggled(status));
                  },
                )
              : EmptyStateView(
                  icon: Icons.event_available_outlined,
                  title: 'У вас поки немає заходів',
                  message:
                      'Створіть перший захід і запросіть до нього волонтерів.',
                  actionLabel: 'Створити захід',
                  onAction: _openCreate,
                ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.large,
          0,
          AppSpacing.large,
          AppSpacing.large,
        ),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 336,
            mainAxisExtent: 320,
            crossAxisSpacing: AppSpacing.medium,
            mainAxisSpacing: AppSpacing.medium,
          ),
          delegate: SliverChildBuilderDelegate((context, index) {
            final summary = events[index];
            return EventCard(
              summary: summary,
              onTap: () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.eventDetails, arguments: summary.event.id),
            );
          }, childCount: events.length),
        ),
      ),
    ];
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.controller,
    required this.state,
    required this.onCreate,
  });

  final TextEditingController controller;
  final EventsState state;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<EventsBloc>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: (value) => bloc.add(EventsSearchChanged(value)),
                decoration: InputDecoration(
                  hintText: 'Пошук заходів',
                  filled: true,
                  fillColor: AppColors.surface,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: state.query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Очистити пошук',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            controller.clear();
                            bloc.add(const EventsSearchChanged(''));
                          },
                        ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.medium,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.large),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.medium),
            AppFilledButton(
              label: 'Створити захід',
              icon: Icons.add,
              onPressed: onCreate,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.medium),
        Wrap(
          spacing: AppSpacing.small,
          runSpacing: AppSpacing.small,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final filter in EventsFilter.values)
              AppFilterChip(
                label: filter.label,
                selected: state.filter == filter,
                onSelected: () => bloc.add(EventsFilterChanged(filter)),
              ),
            const SizedBox(
              height: AppSpacing.large,
              child: VerticalDivider(width: AppSpacing.medium),
            ),
            for (final status in EventStatus.values)
              AppFilterChip(
                label: status.label,
                selected: state.statusFilter == status,
                onSelected: () => bloc.add(EventsStatusFilterToggled(status)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.small),
        Row(
          children: [
            Expanded(
              child: Text(
                'Знайдено: ${state.visibleEvents.length}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const Icon(Icons.sort, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.small),
            DropdownButtonHideUnderline(
              child: DropdownButton<EventsSort>(
                value: state.sort,
                borderRadius: BorderRadius.circular(AppSpacing.medium),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                items: [
                  for (final sort in EventsSort.values)
                    DropdownMenuItem(value: sort, child: Text(sort.label)),
                ],
                onChanged: (sort) {
                  if (sort != null) bloc.add(EventsSortChanged(sort));
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
