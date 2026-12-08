import 'package:flutter/foundation.dart';
import 'models.dart';

const allInterests = [
  'AI / ML', 'Web Dev', 'App Dev', 'Data Science', 'Startups', 'Robotics',
  'Cyber Security', 'Design', 'Finance', 'Public Speaking', 'Research', 'Competitive Coding',
];
const allFunCategories = [
  'Cricket', 'Football', 'Music', 'Gaming', 'Movies', 'Anime', 'Chess',
  'Travel', 'Photography', 'Cooking', 'Quiz', 'Trekking',
];

/// Simple in-memory state (swap for Firebase / REST API later).
class AppState extends ChangeNotifier {
  AppState._() {
    _seed();
  }
  static final AppState I = AppState._();

  late Student me;
  final List<Student> students = [];
  final List<Meeting> meetings = [];

  void _seed() {
    me = Student(
      id: 'me', name: 'You', university: 'Your University', course: 'B.Tech',
      interests: {'AI / ML', 'App Dev'}, funCategories: {'Cricket', 'Music'},
      slots: [const Slot(6, 16, 19), const Slot(3, 18, 20)],
    );
    students.addAll([
      Student(id: 's1', name: 'Aarav Shah', university: 'IIT Bombay', course: 'CSE',
          interests: {'AI / ML', 'Research'}, funCategories: {'Cricket', 'Chess'}, slots: [const Slot(6, 15, 18)]),
      Student(id: 's2', name: 'Meera Patel', university: 'Nirma University', course: 'IT',
          interests: {'App Dev', 'Design', 'Startups'}, funCategories: {'Music', 'Photography'}, slots: [const Slot(3, 17, 21)]),
      Student(id: 's3', name: 'Rohan Mehta', university: 'St. Xavier\'s College', course: 'BCA',
          interests: {'Web Dev', 'Finance'}, funCategories: {'Gaming', 'Football'}, slots: [const Slot(7, 10, 13)]),
      Student(id: 's4', name: 'Isha Verma', university: 'Delhi University', course: 'B.Sc CS',
          interests: {'Data Science', 'AI / ML'}, funCategories: {'Music', 'Cricket', 'Movies'}, slots: [const Slot(6, 17, 20), const Slot(3, 19, 21)]),
      Student(id: 's5', name: 'Kabir Singh', university: 'VIT Vellore', course: 'ECE',
          interests: {'Robotics', 'Cyber Security'}, funCategories: {'Anime', 'Gaming'}, slots: [const Slot(5, 20, 22)]),
    ]);
  }

  void updateProfile({String? name, String? university, String? course}) {
    if (name != null) me.name = name;
    if (university != null) me.university = university;
    if (course != null) me.course = course;
    notifyListeners();
  }

  void toggleInterest(String v) {
    me.interests.contains(v) ? me.interests.remove(v) : me.interests.add(v);
    notifyListeners();
  }

  void toggleFun(String v) {
    me.funCategories.contains(v) ? me.funCategories.remove(v) : me.funCategories.add(v);
    notifyListeners();
  }

  void addSlot(Slot s) {
    me.slots.add(s);
    notifyListeners();
  }

  void removeSlot(Slot s) {
    me.slots.remove(s);
    notifyListeners();
  }

  double _jaccard(Set<String> a, Set<String> b) {
    final u = a.union(b).length;
    return u == 0 ? 0 : a.intersection(b).length / u;
  }

  /// Matching: 50% interests + 30% fun categories + 20% overlapping free time.
  List<MatchResult> matches() {
    final res = <MatchResult>[];
    for (final s in students) {
      final common = <Slot>[];
      for (final a in me.slots) {
        for (final b in s.slots) {
          final o = a.overlap(b);
          if (o != null) common.add(o);
        }
      }
      final score = (50 * _jaccard(me.interests, s.interests) +
              30 * _jaccard(me.funCategories, s.funCategories) +
              (common.isNotEmpty ? 20 : 0))
          .round();
      res.add(MatchResult(s, score, me.interests.intersection(s.interests),
          me.funCategories.intersection(s.funCategories), common));
    }
    res.sort((a, b) => b.score.compareTo(a.score));
    return res;
  }

  void schedule(MatchResult m, String topic, String fun, Slot slot) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    meetings.add(Meeting(
      id: id, topic: topic, funCategory: fun, other: m.student, slot: slot,
      when: slot.nextDate(), link: 'https://meet.jit.si/MeetMates-$id',
    ));
    meetings.sort((a, b) => a.when.compareTo(b.when));
    notifyListeners();
  }

  void cancel(Meeting m) {
    meetings.remove(m);
    notifyListeners();
  }
}
