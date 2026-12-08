const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String hourLabel(int h) {
  final suffix = h >= 12 ? 'PM' : 'AM';
  final hh = h % 12 == 0 ? 12 : h % 12;
  return '$hh $suffix';
}

/// A weekly free-time slot. day: 1=Mon..7=Sun, hours in 0..24.
class Slot {
  final int day, start, end;
  const Slot(this.day, this.start, this.end);

  String get label => '${dayNames[day - 1]} ${hourLabel(start)}-${hourLabel(end)}';

  Slot? overlap(Slot o) {
    if (day != o.day) return null;
    final s = start > o.start ? start : o.start;
    final e = end < o.end ? end : o.end;
    return s < e ? Slot(day, s, e) : null;
  }

  /// Next calendar date (after now) on which this slot starts.
  DateTime nextDate() {
    final now = DateTime.now();
    var d = DateTime(now.year, now.month, now.day, start);
    while (d.weekday != day || d.isBefore(now)) {
      d = d.add(const Duration(days: 1));
    }
    return d;
  }
}

class Student {
  final String id;
  String name, university, course;
  Set<String> interests, funCategories;
  List<Slot> slots;
  Student({
    required this.id,
    required this.name,
    required this.university,
    this.course = '',
    Set<String>? interests,
    Set<String>? funCategories,
    List<Slot>? slots,
  })  : interests = interests ?? {},
        funCategories = funCategories ?? {},
        slots = slots ?? [];
}

class MatchResult {
  final Student student;
  final int score; // 0..100
  final Set<String> sharedInterests, sharedFun;
  final List<Slot> commonSlots;
  MatchResult(this.student, this.score, this.sharedInterests, this.sharedFun, this.commonSlots);
}

class Meeting {
  final String id, topic, funCategory, link;
  final Student other;
  final Slot slot;
  final DateTime when;
  Meeting({
    required this.id,
    required this.topic,
    required this.funCategory,
    required this.other,
    required this.slot,
    required this.when,
    required this.link,
  });
}
