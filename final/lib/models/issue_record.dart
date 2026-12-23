class IssueRecord {
  IssueRecord({
    required this.id,
    required this.studentName,
    required this.studentId,
    required this.equipmentId,
    required this.equipmentName,
    required this.quantity,
    required this.issueDate,
    this.returnDate,
    this.purpose = 'Chemistry Lab Experiment',
  });

  final String id;
  final String studentName;
  final String studentId;
  final String equipmentId;
  final String equipmentName;
  final int quantity;
  final DateTime issueDate;
  DateTime? returnDate;
  final String purpose;

  bool get isReturned => returnDate != null;

  String get formattedStatus => isReturned ? 'Returned' : 'Active Loan';

  Map<String, dynamic> toMap() => {
        'id': id,
        'studentName': studentName,
        'studentId': studentId,
        'equipmentId': equipmentId,
        'equipmentName': equipmentName,
        'quantity': quantity,
        'issueDate': issueDate.toIso8601String(),
        'returnDate': returnDate?.toIso8601String(),
        'purpose': purpose,
      };

  factory IssueRecord.fromMap(Map<String, dynamic> map) => IssueRecord(
        id: map['id'] as String,
        studentName: map['studentName'] as String,
        studentId: map['studentId'] as String,
        equipmentId: map['equipmentId'] as String,
        equipmentName: map['equipmentName'] as String,
        quantity: map['quantity'] as int,
        issueDate: DateTime.parse(map['issueDate'] as String),
        returnDate: map['returnDate'] != null ? DateTime.parse(map['returnDate'] as String) : null,
        purpose: (map['purpose'] as String?) ?? 'Chemistry Lab Experiment',
      );
}