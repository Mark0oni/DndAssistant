import 'package:flutter/material.dart';
import '../../../domain/models/friend/friend_model.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import 'request_tile.dart';

/// Карточка исходящих заявок в друзья
class OutgoingRequestsCard extends StatefulWidget {
  final bool isDark;
  final List<Friend> requests;

  const OutgoingRequestsCard({
    super.key,
    required this.isDark,
    required this.requests,
  });

  @override
  State<OutgoingRequestsCard> createState() => _OutgoingRequestsCardState();
}

class _OutgoingRequestsCardState extends State<OutgoingRequestsCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return FantasyCard(
      isDark: widget.isDark,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            borderRadius: BorderRadius.circular(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppStyles.primary.withOpacity(widget.isDark ? 0.3 : 0.2),
                        AppStyles.primary.withOpacity(widget.isDark ? 0.2 : 0.12),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppStyles.primary.withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppStyles.primary.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(Icons.outbox,
                      color: AppStyles.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppStrings.outgoingRequests,
                    style: AppStyles.titleMedium(widget.isDark).copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppStyles.primary,
                      shadows: [
                        Shadow(
                          color: AppStyles.primary.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppStyles.primary.withOpacity(widget.isDark ? 0.3 : 0.2),
                        AppStyles.primary.withOpacity(widget.isDark ? 0.2 : 0.12),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: AppStyles.primary.withOpacity(0.4),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppStyles.primary.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '${widget.requests.length}',
                    style: TextStyle(
                      color: AppStyles.primary,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                      shadows: [
                        Shadow(
                          color: AppStyles.primary.withOpacity(0.3),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  _isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: AppStyles.primary.withOpacity(0.7),
                  size: 24,
                ),
              ],
            ),
          ),
            if (_isExpanded) ...[
              const SizedBox(height: 12),
              ...widget.requests.map((request) => RequestTile(
                    request: request,
                    isDark: widget.isDark,
                    isIncoming: false,
                  )),
            ],
          ],
      ),
    );
  }
}
