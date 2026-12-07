import 'package:flutter/material.dart'; // Подключение базового пакета интерфейса Flutter
import 'package:provider/provider.dart'; // Подключение пакета управления состоянием Provider
import '../providers/chat_provider.dart'; // Подключение пакета управления состоянием Provider
import '../services/database_service.dart'; // Импорт сервиса для работы с базой данных
import 'api_key_screen.dart'; // Импорт экрана ввода API ключа
import 'chat_screen.dart'; // Экран непосредственного общения в чате

class PinScreen extends StatefulWidget {
  // Экран ввода и проверки PIN-кода (StatefulWidget)
  final String correctPin;
  final String apiKey;
  final String baseUrl;
  final String provider;

  const PinScreen({
    super.key,
    required this.correctPin,
    required this.apiKey,
    required this.baseUrl,
    required this.provider,
  });

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  // Состояние экрана ввода PIN-кода
  final TextEditingController _pinController = TextEditingController();
  final DatabaseService _db = DatabaseService();
  String? _errorMessage;
  bool _isLoading = false;

  @override
  void dispose() {
    // Освобождение ресурсов экрана при уничтожении
    _pinController.dispose();
    super.dispose();
  }

  void _verifyPin() async {
    final enteredPin = _pinController.text.trim();
    if (enteredPin.length != 4) {
      setState(() {
        _errorMessage = 'Введите 4-значный PIN';
      });
      return;
    }

    if (enteredPin == widget.correctPin) {
      setState(() {
        _errorMessage = null;
        _isLoading = true;
      });

      await context
          .read<ChatProvider>()
          .updateApiKeyAndBaseUrl(widget.apiKey, widget.baseUrl);

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ChatScreen()),
      );
    } else {
      setState(() {
        _errorMessage = 'Неверный PIN! Попробуйте снова.';
      });
      _pinController.clear();
    }
  }

  Future<void> _resetKey() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF262626),
          title: const Text('Сброс API-ключа',
              style: TextStyle(color: Colors.white, fontSize: 18)),
          content: const Text(
            'Вы уверены, что хотите сбросить сохраненный ключ и PIN? Потребуется ввести ключ заново.',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext)
                  .pop(false), // Обработчик нажатия на кнопку подтверждения
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              // Кнопка подтверждения введенного PIN-кода
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext)
                  .pop(true), // Обработчик нажатия на кнопку подтверждения
              child: const Text('Сбросить'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await _db.clearAuthData();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ApiKeyScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Метод отрисовки интерфейса экрана
    return Scaffold(
      // Создание основы экрана приложения с разметкой
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text(
          'Вход в AI Chat',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF262626),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                color: const Color(0xFF262626),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFF333333)),
                ),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 56,
                        color: Color(0xFF1A73E8),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Введите PIN-код',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Для доступа к провайдеру ${widget.provider}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 24),
                      _buildPinField(),
                      _buildErrorMessage(),
                      const SizedBox(height: 24),
                      _buildSubmitButton(),
                      const SizedBox(height: 16),
                      _buildResetButton(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPinField() {
    return TextField(
      controller: _pinController,
      keyboardType:
          TextInputType.number, // Настройка клавиатуры только для ввода цифр
      maxLength: 4, // Ограничение длины вводимого PIN-кода
      obscureText: true, // Скрытие символов при вводе для безопасности
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 28,
        letterSpacing: 16,
        fontWeight: FontWeight.bold,
      ),
      decoration: InputDecoration(
        counterText: '',
        hintText: '••••',
        hintStyle: const TextStyle(color: Colors.white24, letterSpacing: 16),
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF444444)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1A73E8), width: 1.5),
        ),
      ),
      onSubmitted: (_) => _verifyPin(),
    );
  }

  Widget _buildErrorMessage() {
    if (_errorMessage == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF442222),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.redAccent),
      ),
      child: Text(
        _errorMessage!,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 46,
      child: ElevatedButton(
        // Кнопка подтверждения введенного PIN-кода
        onPressed: _isLoading
            ? null
            : _verifyPin, // Обработчик нажатия на кнопку подтверждения
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1A73E8),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text(
                'Войти',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Widget _buildResetButton() {
    return TextButton.icon(
      onPressed: _isLoading
          ? null
          : _resetKey, // Обработчик нажатия на кнопку подтверждения
      icon: const Icon(Icons.refresh, size: 18, color: Colors.redAccent),
      label: const Text(
        'Сбросить ключ',
        style: TextStyle(color: Colors.redAccent, fontSize: 13),
      ),
    );
  }
}
