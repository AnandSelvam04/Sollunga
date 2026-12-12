import 'package:flutter/material.dart';

import '../models/game_mode.dart';

/// A colourful tappable card representing one [GameMode] on the home screen.
class GameModeCard extends StatelessWidget {
  const GameModeCard({
    super.key,
    required this.mode,
    required this.best,
    required this.locked,
    required this.onTap,
    this.lockedLabel = 'Reach a higher level',
  });

  final GameMode mode;
  final int best;
  final bool locked;

  /// Shown in the badge instead of the best score while [locked].
  final String lockedLabel;

  /// Called on tap, locked or not, so the screen can explain a locked card.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gradient = mode.gradient;
    return Semantics(
      button: true,
      label: locked
          ? '${mode.title}, locked. $lockedLabel'
          : '${mode.title}. ${mode.description}. Best score $best',
      excludeSemantics: true,
      child: Opacity(
        opacity: locked ? 0.55 : 1,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(22),
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: gradient.last.withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(mode.icon, color: Colors.white, size: 30),
                      if (locked)
                        const Icon(Icons.lock_rounded,
                            color: Colors.white, size: 20),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    mode.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    mode.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12.5,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      locked ? lockedLabel : 'Best: $best',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
