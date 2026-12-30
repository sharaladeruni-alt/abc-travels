/// A user-created trip / itinerary entry. Stored in Cloud Firestore under
/// users/{uid}/trips/{tripId}.
class Trip {
  final String? id; // Firestore document id; null until saved
  final String userId;
  final String title;
  final int destinationId;
  final String destinationName;
  final DateTime startDate;
  final DateTime endDate;
  final String notes;

  const Trip({
    this.id,
    required this.userId,
    required this.title,
    required this.destinationId,
    required this.destinationName,
    required this.startDate,
    required this.endDate,
    this.notes = '',
  });

  int get durationDays => endDate.difference(startDate).inDays + 1;

  /// Fields saved in the Firestore document (id and user come from the path).
  Map<String, Object?> toMap() => {
        'title': title,
        'destination_id': destinationId,
        'destination_name': destinationName,
        // ISO strings sort correctly, so Firestore can order by start date.
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'notes': notes,
      };

  factory Trip.fromMap(String id, String userId, Map<String, dynamic> m) => Trip(
        id: id,
        userId: userId,
        title: m['title'] as String,
        destinationId: (m['destination_id'] as num).toInt(),
        destinationName: m['destination_name'] as String,
        startDate: DateTime.parse(m['start_date'] as String),
        endDate: DateTime.parse(m['end_date'] as String),
        notes: (m['notes'] as String?) ?? '',
      );
}
