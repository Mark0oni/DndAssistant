import 'package:flutter/material.dart';
import '../../../domain/models/friend/friend_model.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_surface.dart';
import 'profile_collapsible_section_header.dart';
import '../../shared/widgets/request_tile.dart';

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
    return AppSurface(
      isDark: widget.isDark,
      variant: AppSurfaceVariant.card,
      padding: AppStyles.paddingMedium,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileCollapsibleSectionHeader(
            isDark: widget.isDark,
            title: AppStrings.outgoingRequests,
            leadingIcon: Icons.outbox_outlined,
            count: widget.requests.length,
            expanded: _isExpanded,
            onTap: () => setState(() => _isExpanded = !_isExpanded),
          ),
          if (_isExpanded) ...[
            AppSpacing.gap12,
            ...widget.requests.map(
              (request) => RequestTile(
                request: request,
                isDark: widget.isDark,
                isIncoming: false,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
