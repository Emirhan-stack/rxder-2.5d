import 'package:flutter/material.dart';

import 'rider_game.dart';
import 'skins.dart';

class MenuOverlay extends StatelessWidget {
  const MenuOverlay({super.key, required this.game});

  final RiderGame game;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RiderGame.neonBackground.withValues(alpha: 0.45),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
          child: Column(
            children: [
              // Üst bilgi satırı
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ValueListenableBuilder<int>(
                    valueListenable: game.bestScoreNotifier,
                    builder: (_, best, __) => _NeonStatChip(
                      label: 'BEST',
                      value: '$best',
                      color: RiderGame.neonBlue,
                    ),
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: game.totalGemsNotifier,
                    builder: (_, gems, __) => _NeonStatChip(
                      label: 'GEMS',
                      value: '$gems',
                      color: RiderGame.neonPink,
                      icon: Icons.diamond_outlined,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // Üretilen Neon Logo Banner
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 130, maxWidth: 420),
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Text(
                    'NEON RIDER',
                    style: TextStyle(
                      color: RiderGame.neonBlue,
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 6,
                      shadows: [
                        Shadow(color: RiderGame.neonBlue, blurRadius: 20),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // PLAY ve GARAGE butonları
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _NeonButton(
                    label: 'PLAY',
                    color: RiderGame.neonBlue,
                    filled: true,
                    onTap: game.startGame,
                  ),
                  const SizedBox(width: 20),
                  _NeonButton(
                    label: 'GARAGE',
                    color: RiderGame.neonPink,
                    filled: false,
                    onTap: game.openGarage,
                  ),
                ],
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class GarageOverlay extends StatelessWidget {
  const GarageOverlay({super.key, required this.game});

  final RiderGame game;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RiderGame.neonBackground.withValues(alpha: 0.90),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _NeonButton(
                    label: 'BACK',
                    color: Colors.white70,
                    filled: false,
                    compact: true,
                    onTap: game.closeGarage,
                  ),
                  const Text(
                    'NEON GARAGE',
                    style: TextStyle(
                      color: RiderGame.neonBlue,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                      shadows: [
                        Shadow(color: RiderGame.neonBlue, blurRadius: 14),
                      ],
                    ),
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: game.totalGemsNotifier,
                    builder: (_, gems, __) => _NeonStatChip(
                      label: 'GEMS',
                      value: '$gems',
                      color: RiderGame.neonPink,
                      icon: Icons.diamond_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: ValueListenableBuilder<String>(
                  valueListenable: game.selectedSkinIdNotifier,
                  builder: (_, selectedId, __) {
                    return ValueListenableBuilder<Set<String>>(
                      valueListenable: game.unlockedSkinsNotifier,
                      builder: (_, unlockedIds, __) {
                        return ValueListenableBuilder<int>(
                          valueListenable: game.totalGemsNotifier,
                          builder: (_, totalGems, __) {
                            return ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: BikeSkin.catalog.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 16),
                              itemBuilder: (_, index) {
                                final skin = BikeSkin.catalog[index];
                                final isUnlocked = unlockedIds.contains(skin.id);
                                final isSelected = selectedId == skin.id;
                                final canAfford = totalGems >= skin.price;

                                return _SkinCard(
                                  skin: skin,
                                  isUnlocked: isUnlocked,
                                  isSelected: isSelected,
                                  canAfford: canAfford,
                                  onAction: () => game.selectOrBuySkin(skin),
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkinCard extends StatelessWidget {
  const _SkinCard({
    required this.skin,
    required this.isUnlocked,
    required this.isSelected,
    required this.canAfford,
    required this.onAction,
  });

  final BikeSkin skin;
  final bool isUnlocked;
  final bool isSelected;
  final bool canAfford;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected
        ? skin.primaryColor
        : (isUnlocked ? Colors.white24 : Colors.white12);

    String buttonLabel;
    Color buttonColor;
    if (isSelected) {
      buttonLabel = 'EQUIPPED';
      buttonColor = skin.primaryColor;
    } else if (isUnlocked) {
      buttonLabel = 'SELECT';
      buttonColor = RiderGame.neonBlue;
    } else {
      buttonLabel = 'UNLOCK  ◆ ${skin.price}';
      buttonColor = canAfford ? RiderGame.neonPink : Colors.white30;
    }

    return Container(
      width: 210,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0B12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: skin.primaryColor.withValues(alpha: 0.30),
                  blurRadius: 18,
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          Text(
            skin.name,
            style: TextStyle(
              color: skin.primaryColor,
              fontSize: 15,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            skin.tagline,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 11,
            ),
          ),
          Expanded(
            child: CustomPaint(
              painter: _BikePreviewPainter(skin: skin),
              size: const Size(double.infinity, double.infinity),
            ),
          ),
          GestureDetector(
            onTap: onAction,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 9),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? skin.primaryColor.withValues(alpha: 0.18)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: buttonColor, width: 1.4),
              ),
              child: Text(
                buttonLabel,
                style: TextStyle(
                  color: buttonColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BikePreviewPainter extends CustomPainter {
  _BikePreviewPainter({required this.skin});

  final BikeSkin skin;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.56);
    const scale = 32.0;
    canvas.scale(scale, scale);

    // Arka ve ön tekerlek
    canvas.save();
    canvas.translate(-1.15, 0.72);
    BikeArtRenderer.paintWheel(canvas, skin, 0.52);
    canvas.restore();

    canvas.save();
    canvas.translate(1.15, 0.72);
    BikeArtRenderer.paintWheel(canvas, skin, 0.52);
    canvas.restore();

    // Şasi ve kask
    BikeArtRenderer.paintChassis(canvas, skin);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BikePreviewPainter oldDelegate) {
    return oldDelegate.skin.id != skin.id;
  }
}

class HudOverlay extends StatelessWidget {
  const HudOverlay({super.key, required this.game});

  final RiderGame game;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        child: Stack(
          children: [
            // Sol üst: Skor & Takla sayısı
            IgnorePointer(
              child: Align(
                alignment: Alignment.topLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ValueListenableBuilder<int>(
                      valueListenable: game.scoreNotifier,
                      builder: (_, score, __) => Text(
                        '$score',
                        style: const TextStyle(
                          color: RiderGame.neonBlue,
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          shadows: [
                            Shadow(
                              color: RiderGame.neonBlue,
                              blurRadius: 14,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    ValueListenableBuilder<int>(
                      valueListenable: game.flipsNotifier,
                      builder: (_, flips, __) => Text(
                        'FLIPS: $flips',
                        style: const TextStyle(
                          color: RiderGame.neonPink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          shadows: [
                            Shadow(
                              color: RiderGame.neonPink,
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Sağ üst: Elmas, Best Skor ve Pause Butonu
            Align(
              alignment: Alignment.topRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IgnorePointer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ValueListenableBuilder<int>(
                          valueListenable: game.bestScoreNotifier,
                          builder: (_, best, __) => Text(
                            'BEST $best',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        ValueListenableBuilder<int>(
                          valueListenable: game.totalGemsNotifier,
                          builder: (_, gems, __) => Text(
                            '◆ $gems',
                            style: const TextStyle(
                              color: RiderGame.neonBlue,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  IconButton(
                    onPressed: game.togglePause,
                    icon: const Icon(
                      Icons.pause_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                      side: const BorderSide(color: Colors.white24),
                    ),
                  ),
                ],
              ),
            ),

            // Orta üst: Flip / Perfect Landing bildirimi
            IgnorePointer(
              child: Align(
                alignment: Alignment.topCenter,
                child: ValueListenableBuilder<String?>(
                  valueListenable: game.trickMessageNotifier,
                  builder: (_, message, __) {
                    if (message == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        message,
                        style: const TextStyle(
                          color: RiderGame.neonOrange,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          shadows: [
                            Shadow(
                              color: RiderGame.neonOrange,
                              blurRadius: 18,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Alt orta: Kontrol ipucu
            IgnorePointer(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Text(
                  'HOLD TO GAS / BACKFLIP',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.35),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({super.key, required this.game});

  final RiderGame game;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RiderGame.neonBackground.withValues(alpha: 0.80),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'PAUSED',
            style: TextStyle(
              color: RiderGame.neonBlue,
              fontSize: 38,
              fontWeight: FontWeight.w900,
              letterSpacing: 5,
              shadows: [
                Shadow(color: RiderGame.neonBlue, blurRadius: 20),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _NeonButton(
                label: 'RESUME',
                color: RiderGame.neonBlue,
                filled: true,
                onTap: game.togglePause,
              ),
              const SizedBox(width: 14),
              _NeonButton(
                label: 'RESTART',
                color: RiderGame.neonPink,
                filled: false,
                onTap: game.resetGame,
              ),
              const SizedBox(width: 14),
              _NeonButton(
                label: 'MENU',
                color: Colors.white70,
                filled: false,
                onTap: game.returnToMenu,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay({super.key, required this.game});

  final RiderGame game;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: game.resetGame,
      child: Container(
        color: RiderGame.neonBackground.withValues(alpha: 0.78),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'GAME OVER',
              style: TextStyle(
                color: RiderGame.neonPink,
                fontSize: 44,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
                shadows: [
                  Shadow(
                    color: RiderGame.neonPink,
                    blurRadius: 24,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ValueListenableBuilder<int>(
              valueListenable: game.scoreNotifier,
              builder: (_, score, __) => Text(
                'SCORE: $score   •   FLIPS: ${game.flipsNotifier.value}   •   ◆ +${game.runGemsNotifier.value}',
                style: const TextStyle(
                  color: RiderGame.neonBlue,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                  shadows: [
                    Shadow(
                      color: RiderGame.neonBlue,
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: RiderGame.neonBlue, width: 1.5),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: RiderGame.neonBlue.withValues(alpha: 0.35),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: const Text(
                'TAP ANYWHERE TO RESTART',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _NeonButton(
                  label: 'GARAGE',
                  color: RiderGame.neonPink,
                  filled: false,
                  compact: true,
                  onTap: game.openGarage,
                ),
                const SizedBox(width: 14),
                _NeonButton(
                  label: 'MENU',
                  color: Colors.white70,
                  filled: false,
                  compact: true,
                  onTap: game.returnToMenu,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NeonStatChip extends StatelessWidget {
  const _NeonStatChip({
    required this.label,
    required this.value,
    required this.color,
    this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: RiderGame.neonBackground.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.65)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
          ],
          Text(
            '$label: $value',
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _NeonButton extends StatelessWidget {
  const _NeonButton({
    required this.label,
    required this.color,
    required this.filled,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final Color color;
  final bool filled;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 18 : 30,
          vertical: compact ? 8 : 12,
        ),
        decoration: BoxDecoration(
          color: filled ? color.withValues(alpha: 0.22) : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: color, width: 1.6),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.30),
              blurRadius: 14,
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: filled ? Colors.white : color,
            fontSize: compact ? 13 : 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.2,
          ),
        ),
      ),
    );
  }
}
