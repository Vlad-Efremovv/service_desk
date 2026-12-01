class TicketModel {
  final int id;
  final String author;
  final String cabinet;
  final String category;
  final String urgency;
  final String status;
  final String? assignee;
  final String? description;
  final String? createdAt;

  const TicketModel({
    required this.id,
    required this.author,
    required this.cabinet,
    required this.category,
    required this.urgency,
    required this.status,
    this.assignee,
    this.description,
    this.createdAt,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: json['id'] as int,
      author: (json['author'] ?? '') as String,
      cabinet: (json['cabinet'] ?? '').toString(),
      category: (json['category'] ?? 'other') as String,
      urgency: (json['urgency'] ?? 'normal') as String,
      status: (json['status'] ?? 'open') as String,
      assignee: json['assignee'] as String?,
      description: json['description'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }
}