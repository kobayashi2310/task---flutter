class Task {
  final int id;
  String title;
  String? description;
  bool completed;

  Task(
      {required this.id,
      required this.title,
      this.description,
      required this.completed});

  factory Task.formJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      completed: json['completed'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'completed': completed,
    };
  }
}
