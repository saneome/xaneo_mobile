import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class AnimatedUpdateNotification extends StatefulWidget {
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const AnimatedUpdateNotification({
    super.key,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  State<AnimatedUpdateNotification> createState() => _AnimatedUpdateNotificationState();
}

class _AnimatedUpdateNotificationState extends State<AnimatedUpdateNotification>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Получаем полный размер экрана без учета клавиатуры
    final screenSize = View.of(context).physicalSize / View.of(context).devicePixelRatio;

    return Positioned(
      top: screenSize.height - 100, // Фиксированная позиция от верха экрана
      left: 16,
      right: 16,
      child: IgnorePointer(
        ignoring: false,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return SlideTransition(
                position: _slideAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: FadeTransition(
                    opacity: _animationController,
                    child: Material(
                      elevation: 0.5, // Минимальная высота - ниже всех элементов
                      color: Colors.transparent,
                      type: MaterialType.card,
                      child: GestureDetector(
                        onTap: () {
                          // Сразу вызываем callback без ожидания анимации
                          widget.onTap();
                        },
                        child: Container(
                          constraints: const BoxConstraints(
                            maxWidth: 280,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade900,
                            borderRadius: BorderRadius.circular(12),
                            // Убрали тень полностью для минимального слоя
                          ),
                          child: IntrinsicWidth(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.system_update,
                                    color: Colors.black,
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Flexible(
                                  child: Text(
                                    AppLocalizations.of(context).updateAvailable,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontFamily: 'Inter',
                                      fontVariations: [FontVariation('wght', 600)],
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
