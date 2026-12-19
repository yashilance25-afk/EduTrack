import 'package:cloud_firestore/cloud_firestore.dart';

abstract class Entity {
  String get id;
  Map<String, dynamic> toMap(String uid);
}

DateTime _date(dynamic v) => v is Timestamp ? v.toDate() : DateTime.now();

class Module implements Entity {
  @override
  final String id;
  final String code, name, description;
  const Module({this.id = '', required this.code, required this.name, this.description = ''});

  factory Module.fromMap(String id, Map<String, dynamic> m) => Module(
      id: id,
      code: m['moduleCode'] ?? '',
      name: m['moduleName'] ?? '',
      description: m['description'] ?? '');

  @override
  Map<String, dynamic> toMap(String uid) =>
      {'ownerUid': uid, 'moduleCode': code, 'moduleName': name, 'description': description};
}

class Assignment implements Entity {
  @override
  final String id;
  final String moduleId, title, description, priority, status;
  final DateTime dueDate;
  const Assignment({
    this.id = '',
    this.moduleId = '',
    required this.title,
    this.description = '',
    required this.dueDate,
    this.priority = 'Medium',
    this.status = 'todo',
  });

  bool get done => status == 'done';

  factory Assignment.fromMap(String id, Map<String, dynamic> m) => Assignment(
      id: id,
      moduleId: m['moduleId'] ?? '',
      title: m['title'] ?? '',
      description: m['description'] ?? '',
      dueDate: _date(m['dueDate']),
      priority: m['priority'] ?? 'Medium',
      status: m['status'] ?? 'todo');

  Assignment copyWith({String? status}) => Assignment(
      id: id, moduleId: moduleId, title: title, description: description,
      dueDate: dueDate, priority: priority, status: status ?? this.status);

  @override
  Map<String, dynamic> toMap(String uid) => {
        'ownerUid': uid,
        'moduleId': moduleId,
        'title': title,
        'description': description,
        'dueDate': Timestamp.fromDate(dueDate),
        'priority': priority,
        'status': status,
      };
}

class StudySession implements Entity {
  @override
  final String id;
  final String title, description, startTime, endTime;
  final DateTime sessionDate;
  const StudySession({
    this.id = '',
    required this.title,
    this.description = '',
    required this.sessionDate,
    required this.startTime,
    required this.endTime,
  });

  factory StudySession.fromMap(String id, Map<String, dynamic> m) => StudySession(
      id: id,
      title: m['title'] ?? '',
      description: m['description'] ?? '',
      sessionDate: _date(m['sessionDate']),
      startTime: m['startTime'] ?? '00:00',
      endTime: m['endTime'] ?? '00:00');

  @override
  Map<String, dynamic> toMap(String uid) => {
        'ownerUid': uid,
        'title': title,
        'description': description,
        'sessionDate': Timestamp.fromDate(sessionDate),
        'startTime': startTime,
        'endTime': endTime,
      };
}

class Note implements Entity {
  @override
  final String id;
  final String title, content;
  final DateTime updatedAt;
  Note({this.id = '', required this.title, required this.content, DateTime? updatedAt})
      : updatedAt = updatedAt ?? DateTime.now();

  factory Note.fromMap(String id, Map<String, dynamic> m) => Note(
      id: id,
      title: m['title'] ?? '',
      content: m['content'] ?? '',
      updatedAt: _date(m['updatedAt']));

  @override
  Map<String, dynamic> toMap(String uid) =>
      {'ownerUid': uid, 'title': title, 'content': content};
}
