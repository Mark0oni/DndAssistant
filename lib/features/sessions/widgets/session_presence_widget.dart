import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';

class SessionPresenceWidget extends StatelessWidget {
  final int onlineCount;
  final int totalCount;

  const SessionPresenceWidget({
    super.key,
    required this.onlineCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.wifi_tethering_outlined),
        title: const Text(AppStrings.sessionPresenceTitle),
        subtitle: Text(
          AppStrings.sessionPresenceOnline
              .replaceAll('{online}', '$onlineCount')
              .replaceAll('{total}', '$totalCount'),
        ),
      ),
    );
  }
}
