import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';

class PasswordConfirmationModalContent extends StatefulWidget {
  final String originalPassword;
  final String confirmPasswordTitle;
  final String confirmPasswordDescription;
  final String confirmPasswordFieldHint;
  final String passwordMismatchError;
  final String confirmButton;
  final VoidCallback onConfirmed;

  const PasswordConfirmationModalContent({
    super.key,
    required this.originalPassword,
    required this.confirmPasswordTitle,
    required this.confirmPasswordDescription,
    required this.confirmPasswordFieldHint,
    required this.passwordMismatchError,
    required this.confirmButton,
    required this.onConfirmed,
  });

  @override
  State<PasswordConfirmationModalContent> createState() => _PasswordConfirmationModalContentState();
}

class _PasswordConfirmationModalContentState extends State<PasswordConfirmationModalContent> {
  final TextEditingController _localConfirmPasswordController = TextEditingController();
  Timer? _localDebounce;
  bool _isFieldEmpty = true;
  bool _passwordsMatch = false; // Изначально пароли НЕ совпадают
  bool _showMismatchError = false;
  bool _isPasswordVisible = false; // Переменная для показа/скрытия пароля в модальном окне

  @override
  void initState() {
    super.initState();

    // Локальный слушатель с оптимизированным дебаунсом
    _localConfirmPasswordController.addListener(() {
      final confirmPassword = _localConfirmPasswordController.text;

      // Отменяем предыдущий таймер
      _localDebounce?.cancel();

      // Мгновенно обновляем состояние пустого поля
      final isEmpty = confirmPassword.isEmpty;
      if (_isFieldEmpty != isEmpty) {
        setState(() {
          _isFieldEmpty = isEmpty;
          if (isEmpty) {
            _passwordsMatch = false; // Пароли НЕ совпадают, если поле пустое
            _showMismatchError = false;
          }
        });
      }

      // Если поле не пустое, проверяем совпадение с минимальным дебаунсом
      if (!isEmpty) {
        _localDebounce = Timer(const Duration(milliseconds: 30), () {
          if (mounted) {
            final matches = widget.originalPassword == confirmPassword;
            if (_passwordsMatch != matches || _showMismatchError == matches) {
              setState(() {
                _passwordsMatch = matches;
                _showMismatchError = !matches;
              });
            }
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _localDebounce?.cancel();
    _localConfirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final availableHeight = MediaQuery.of(context).size.height - keyboardHeight;

    return Padding(
      padding: EdgeInsets.only(
        bottom: keyboardHeight,
      ),
      child: Material(
        elevation: 6.0, // Elevation для модального окна подтверждения пароля
        color: Colors.transparent,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: availableHeight * 0.9,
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
                margin: const EdgeInsets.only(top: 12, bottom: 30),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade600,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Иконка пароля
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey.shade800,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.lock_outline,
                  color: Colors.white,
                  size: 40,
                ),
              ),

              const SizedBox(height: 24),

              // Контент с автоматическим размером
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Заголовок
                      Text(
                        widget.confirmPasswordTitle,
                        style: TextStyle(
                          color: Provider.of<ThemeProvider>(context).isDarkMode ? Colors.white : Colors.black,
                          fontFamily: 'Inter',
                          fontSize: 24,
                          fontVariations: [FontVariation('wght', 600)],
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 12),

                      // Описание
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          widget.confirmPasswordDescription,
                          style: TextStyle(
                            color: Provider.of<ThemeProvider>(context).isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                            fontFamily: 'Inter',
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Поле для подтверждения пароля
                      Container(
                        decoration: BoxDecoration(
                          color: Provider.of<ThemeProvider>(context).isDarkMode ? Colors.grey.shade900 : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.shade700,
                            width: 1,
                          ),
                        ),
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            textSelectionTheme: TextSelectionThemeData(
                              selectionColor: Colors.grey.shade400.withOpacity(0.3),
                              selectionHandleColor: Colors.grey.shade400,
                            ),
                          ),
                          child: TextField(
                            controller: _localConfirmPasswordController,
                            cursorColor: Colors.grey.shade400,
                            obscureText: !_isPasswordVisible,
                            autofocus: true,
                            style: TextStyle(
                              color: Provider.of<ThemeProvider>(context).isDarkMode ? Colors.white : Colors.black,
                              fontFamily: 'Inter',
                              fontSize: 16,
                            ),
                            decoration: InputDecoration(
                              hintText: widget.confirmPasswordFieldHint,
                              hintStyle: TextStyle(
                                color: Provider.of<ThemeProvider>(context).isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                                fontFamily: 'Inter',
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              prefixIcon: Icon(
                                Icons.lock_outline,
                                color: Provider.of<ThemeProvider>(context).isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                  color: Provider.of<ThemeProvider>(context).isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPasswordVisible = !_isPasswordVisible;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Блок отображения ошибки "Пароли не совпадают"
                      if (_showMismatchError)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Colors.red.shade400,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  widget.passwordMismatchError,
                                  style: TextStyle(
                                    color: Colors.red.shade400,
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 32),

                      // Кнопка "Подтвердить"
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: (!_isFieldEmpty && _passwordsMatch) ? widget.onConfirmed : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: (!_isFieldEmpty && _passwordsMatch) ? (Provider.of<ThemeProvider>(context).isDarkMode ? Colors.white : Colors.black) : Colors.grey.shade700,
                            foregroundColor: (!_isFieldEmpty && _passwordsMatch) ? Colors.black : Colors.grey.shade400,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            widget.confirmButton,
                            style: TextStyle(
                              color: (!_isFieldEmpty && _passwordsMatch) ? (Provider.of<ThemeProvider>(context).isDarkMode ? Colors.black : Colors.white) : Colors.grey.shade400,
                              fontFamily: 'Inter',
                              fontSize: 16,
                              fontVariations: [FontVariation('wght', 600)],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Отступ снизу для безопасной зоны
              SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
            ],
          ),
        ),
      ),
    );
  }
}
