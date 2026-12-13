import 'package:volunteer_events_organizer/core/services/local_storage.dart';

enum EventsFilter {
  all('Усі'),
  organized('Організовані мною'),
  joined('Я учасник');

  const EventsFilter(this.label);

  final String label;
}

enum EventsSort {
  dateAsc('Спочатку найближчі'),
  dateDesc('Спочатку найпізніші'),
  titleAsc('За назвою');

  const EventsSort(this.label);

  final String label;
}

class EventsPreferences {
  EventsPreferences(this._storage);

  final LocalStorage _storage;

  static const String _filterKey = 'events.filter';
  static const String _statusKey = 'events.status';
  static const String _sortKey = 'events.sort';

  EventsFilter get filter =>
      _readEnum(EventsFilter.values, _filterKey) ?? EventsFilter.all;

  EventsSort get sort =>
      _readEnum(EventsSort.values, _sortKey) ?? EventsSort.dateAsc;

  String? get statusName => _storage.readString(_statusKey);

  Future<void> save({
    required EventsFilter filter,
    required EventsSort sort,
    required String? statusName,
  }) async {
    await _storage.writeString(_filterKey, filter.name);
    await _storage.writeString(_sortKey, sort.name);
    if (statusName == null) {
      await _storage.remove(_statusKey);
    } else {
      await _storage.writeString(_statusKey, statusName);
    }
  }

  T? _readEnum<T extends Enum>(List<T> values, String key) {
    final name = _storage.readString(key);
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
