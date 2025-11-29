import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../state/app_state.dart';

class HeaderGreeting extends StatelessWidget {
  final VoidCallback?  onBellTap;
  final String?  farmerName;
  final String?  farmerInitials;
  final String? customSubtitle;

  const HeaderGreeting({
    super.key,
    this.onBellTap,
    this.farmerName,
    this.farmerInitials,
    this. customSubtitle,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context). textTheme;

    final name = farmerName ?? appState. farmerName;
    final initials = farmerInitials ?? appState.farmerInitials;
    String subtitle = customSubtitle ?? _buildDefaultSubtitle();

    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final unreadCount = appState.unreadNotificationCount;

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF4CAF50), // Medium green
                const Color(0xFF66BB6A), // Lighter green
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4CAF50). withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors. black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(2),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFFFFE0B2), // Soft orange
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Color(0xFFFF9800),
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, $name',
                        style: t.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors. white,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: t.bodySmall?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onBellTap != null)
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white. withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          onPressed: onBellTap,
                          icon: const Icon(Icons.notifications),
                          color: Colors.white,
                          iconSize: 24,
                        ),
                      ),
                      if (unreadCount > 0)
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEF5350),
                              shape: BoxShape. circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFEF5350). withOpacity(0.4),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            child: Center(
                              child: Text(
                                unreadCount > 9 ? '9+' : '$unreadCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _buildDefaultSubtitle() {
    final now = DateTime.now();
    final panen = appState.batch.estimasiPanen;
    final diff = panen. difference(now).inDays;

    if (diff < 0) {
      return '🎉 Siap Panen Hari Ini';
    } else if (diff == 0) {
      return '🎉 Hari Ini Panen! ';
    } else if (diff <= 7) {
      return '⏰ Panen dalam $diff Hari';
    } else {
      return DateFormat('EEEE, dd MMMM yyyy').format(now);
    }
  }
}