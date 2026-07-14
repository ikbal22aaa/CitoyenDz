import 'package:flutter/material.dart';
import '../models/badge_model.dart' as model;

class BadgeWidget extends StatelessWidget {
  final model.Badge badge;
  final bool isEarned;
  final double size;

  const BadgeWidget({
    super.key,
    required this.badge,
    this.isEarned = true,
    this.size = 60,
  });

  IconData _getIcon() {
    switch (badge.icon) {
      case 'emoji_events': return Icons.emoji_events;
      case 'star': return Icons.star;
      case 'shield': return Icons.shield;
      case 'visibility': return Icons.visibility;
      case 'eco': return Icons.eco;
      default: return Icons.emoji_events;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isEarned ? 1.0 : 0.3,
      child: Tooltip(
        message: '${badge.name}\n${badge.description}',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: isEarned
                    ? Colors.amber.shade100
                    : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(size / 4),
                border: isEarned
                    ? Border.all(color: Colors.amber.shade600, width: 2)
                    : null,
              ),
              child: Icon(
                _getIcon(),
                size: size * 0.5,
                color: isEarned ? Colors.amber.shade700 : Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              badge.name,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isEarned ? FontWeight.w600 : FontWeight.normal,
                color: isEarned ? Colors.black87 : Colors.grey,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
