import 'package:flutter/material.dart';

class SessionEventLogItem extends StatelessWidget {
  final String title;
  final String description;
  final DateTime? timestamp;

  const SessionEventLogItem({
    super.key,
    required this.title,
    required this.description,
    this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    final ts = timestamp == null ? '' : ' • ${timestamp!.toLocal()}';
    return ListTile(
      leading: const Icon(Icons.event_note_outlined),
      title: Text(title),
      subtitle: Text('$description$ts'),
    );
  }
}
