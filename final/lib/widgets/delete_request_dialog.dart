import 'package:flutter/material.dart';
import '../models/issue_record.dart';
import '../providers/lab_data.dart';

/// Prompts for confirmation before deleting a request or returned issue record.
Future<void> showDeleteIssueRecordDialog(
  BuildContext context,
  LabData labData,
  IssueRecord rec, {
  bool showStudentName = false,
}) async {
  final target = showStudentName ? ' for ${rec.studentName}' : '';
  final message = rec.isReturned
      ? 'Remove this returned record for ${rec.equipmentName}$target from history?'
      : 'Cancel and delete the request for ${rec.quantity} x ${rec.equipmentName}$target? Available stock will be restored.';

  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      title: Row(
        children: [
          const Icon(Icons.delete_outline, color: Colors.red),
          const SizedBox(width: 8),
          Text(
            rec.isReturned ? 'Delete Record' : 'Delete Request',
            style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            await labData.deleteIssueRecord(rec);
            if (ctx.mounted) Navigator.pop(ctx);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    rec.isReturned
                        ? 'Deleted record for ${rec.equipmentName}'
                        : 'Deleted request for ${rec.equipmentName}',
                  ),
                  backgroundColor: Colors.red[700],
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red[700],
            foregroundColor: Colors.white,
          ),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}
