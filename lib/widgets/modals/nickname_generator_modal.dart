import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';

class NicknameGeneratorModal extends StatefulWidget {
  final String title;
  final String description;
  final String closeButtonText;
  final VoidCallback onClose;

  const NicknameGeneratorModal({
    super.key,
    required this.title,
    required this.description,
    required this.closeButtonText,
    required this.onClose,
  });

  @override
  State<NicknameGeneratorModal> createState() => _NicknameGeneratorModalState();
}

class _NicknameGeneratorModalState extends State<NicknameGeneratorModal> {
  Timer? _animationTimer;
  String _displayedNickname = "user";
  final List<String> _randomNumbers = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];

  @override
  void initState() {
    super.initState();
    _startAnimation();
  }

  @override
  void dispose() {
    _animationTimer?.cancel();
    super.dispose();
  }

  void _startAnimation() {
    _animationTimer = Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (mounted) {
        setState(() {
          // Генерируем ровно 9 случайных цифр
          final randomSuffix = List.generate(9,
            (index) => _randomNumbers[(timer.tick * 3 + index * 7) % _randomNumbers.length]
          ).join('');

          _displayedNickname = "user$randomSuffix";
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        minHeight: MediaQuery.of(context).size.height * 0.3,
        maxHeight: MediaQuery.of(context).size.height * 0.6,
      ),
      decoration: BoxDecoration(
        color: Provider.of<ThemeProvider>(context).isDarkMode ? Colors.grey.shade900 : Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Серая полоска сверху (как в iOS)
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 20),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade600,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Основной контент
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Анимированный никнейм без фонового контейнера
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                    child: Directionality(
                      textDirection: TextDirection.ltr, // Принудительно слева направо для всех языков
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Статичная часть "user"
                          Text(
                            "user",
                            style: TextStyle(
                              color: Provider.of<ThemeProvider>(context).isDarkMode ? Colors.white : Colors.black,
                              fontFamily: 'Inter',
                              fontSize: 32,
                              fontVariations: [FontVariation('wght', 600)],
                            ),
                          ),

                          // Анимированная часть
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 60),
                            child: Text(
                              _displayedNickname.substring(4), // убираем "user"
                              key: ValueKey(_displayedNickname),
                              style: TextStyle(
                                color: Provider.of<ThemeProvider>(context).isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700,
                                fontFamily: 'Inter',
                                fontSize: 32,
                                fontWeight: FontWeight.w400,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Заголовок (центрированный)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        color: Provider.of<ThemeProvider>(context).isDarkMode ? Colors.white : Colors.black,
                        fontSize: 24,
                        fontFamily: 'Inter',
                        fontVariations: [FontVariation('wght', 600)],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Описание
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      widget.description,
                      style: TextStyle(
                        color: Provider.of<ThemeProvider>(context).isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        fontFamily: 'Inter',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          // Кнопка "Понятно" - всегда внизу
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: widget.onClose,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Provider.of<ThemeProvider>(context).isDarkMode ? Colors.white : Colors.black,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  widget.closeButtonText,
                  style: TextStyle(
                    color: Provider.of<ThemeProvider>(context).isDarkMode ? Colors.black : Colors.white,
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontVariations: [FontVariation('wght', 600)],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
