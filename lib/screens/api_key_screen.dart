import 'package:flutter/material.dart'; // Подключение базовой библиотеки графических виджетов Flutter (Material Design)
import 'package:flutter/services.dart'; // Доступ к системным сервисам платформы (например, буфер обмена, звуки, клавиатура)
import 'dart:math'; // Встроенная библиотека Dart для математических вычислений, генерации случайных чисел и тригонометрии
import 'package:provider/provider.dart'; // Библиотека управления состоянием приложения и внедрения зависимостей
import '../api/openrouter_client.dart'; // Клиент для отправки запросов к API OpenRouter
import '../providers/chat_provider.dart'; // Провайдер управления бизнес-логикой и состоянием чата
import '../services/database_service.dart'; // Сервис локальной базы данных для сохранения сообщений и ключей
import 'chat_screen.dart'; // Экран непосредственного общения в чате

class ApiKeyScreen extends StatefulWidget {
  const ApiKeyScreen({super.key});

  @override
  State<ApiKeyScreen> createState() => _ApiKeyScreenState();
}

class _ApiKeyScreenState extends State<ApiKeyScreen> {
  final TextEditingController _keyController = TextEditingController();
  final DatabaseService _db = DatabaseService();

  bool _isLoading = false;
  bool _obscureKey = true;
  String? _errorMessage;
  String? _detectedProvider;

  @override
  void initState() {
    super.initState();
    _keyController.addListener(_onKeyChanged);
  }

  @override
  void dispose() {
    _keyController.removeListener(_onKeyChanged);
    _keyController.dispose();
    super.dispose();
  }

  void _onKeyChanged() {
    final text = _keyController.text.trim();
    String? provider;
    if (text.startsWith('sk-or-vv-')) {
      provider = 'VseGPT';
    } else if (text.startsWith('sk-or-v1-')) {
      provider = 'OpenRouter';
    }

    if (provider != _detectedProvider) {
      setState(() {
        _detectedProvider = provider;
        _errorMessage = null;
      });
    }
  }

  String _generatePin() {
    final random = Random();
    final pinNum = random.nextInt(10000);
    return pinNum.toString().padLeft(4, '0');
  }

  Future<void> _submitApiKey() async {
    final apiKey = _keyController.text.trim();
    if (apiKey.isEmpty) {
      setState(() {
        _errorMessage = 'Пожалуйста, введите API-ключ';
      });
      return;
    }

    String provider;
    String baseUrl;

    if (apiKey.startsWith('sk-or-vv-')) {
      provider = 'VseGPT';
      baseUrl = 'https://api.vsegpt.ru/v1';
    } else if (apiKey.startsWith('sk-or-v1-')) {
      provider = 'OpenRouter';
      baseUrl = 'https://openrouter.ai/api/v1';
    } else {
      setState(() {
        _errorMessage =
            'Неверный префикс API-ключа!\nПоддерживаются ключи:\n• VseGPT (sk-or-vv-...)\n• OpenRouter (sk-or-v1-...)';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final balance = await OpenRouterClient.verifyApiKeyAndGetBalance(
        apiKey: apiKey,
        baseUrl: baseUrl,
      );

      final pin = _generatePin();

      await _db.saveAuthData(
        apiKey: apiKey,
        pin: pin,
        provider: provider,
        baseUrl: baseUrl,
      );

      if (!mounted) return;
      await context
          .read<ChatProvider>()
          .updateApiKeyAndBaseUrl(apiKey, baseUrl);

      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });

      await _showPinDialog(pin, provider, balance);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage =
            'Ошибка проверки ключа: ${e.toString().replaceAll('Exception: ', '')}';
      });
    }
  }

  Future<void> _showPinDialog(
      String pin, String provider, double balance) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF262626),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Color(0xFF33CC33), size: 28),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Ключ подтвержден!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Провайдер: $provider\nБаланс: ${provider == 'VseGPT' ? '${balance.toStringAsFixed(2)}₽' : '\$${balance.toStringAsFixed(2)}'}',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 16),
              const Text(
                'Ваш 4-значный PIN для входа в приложение:',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              const SizedBox(height: 12),
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: const Color(0xFF1A73E8), width: 2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        pin,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          letterSpacing: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        icon: const Icon(Icons.copy, color: Color(0xFF1A73E8)),
                        tooltip: 'Скопировать PIN',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: pin));
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            const SnackBar(
                              content: Text('PIN скопирован в буфер обмена'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Запомните или запишите этот PIN. Он понадобится при следующих запусках.',
                style: TextStyle(color: Colors.orangeAccent, fontSize: 12),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A73E8),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const ChatScreen()),
                );
              },
              child: const Text('Перейти в чат',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text(
          'Авторизация по API-ключу',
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
              constraints: const BoxConstraints(maxWidth: 480),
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
                        Icons.vpn_key_rounded,
                        size: 56,
                        color: Color(0xFF1A73E8),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Вход в AI Chat',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Введите API-ключ VseGPT или OpenRouter для начала работы с приложением.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 24),
                      _buildTextField(),
                      const SizedBox(height: 12),
                      _buildProviderBadge(),
                      _buildErrorWidget(),
                      const SizedBox(height: 24),
                      _buildSubmitButton(),
                      const SizedBox(height: 16),
                      const Text(
                        'Поддерживаемые префиксы:\n• sk-or-vv-... → VseGPT\n• sk-or-v1-... → OpenRouter',
                        style: TextStyle(color: Colors.white38, fontSize: 11),
                        textAlign: TextAlign.center,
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
  }

  Widget _buildTextField() {
    return TextField(
      controller: _keyController,
      obscureText: _obscureKey,
      enabled: !_isLoading,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: 'API-ключ',
        labelStyle: const TextStyle(color: Colors.white70),
        hintText: 'sk-or-vv-... или sk-or-v1-...',
        hintStyle: const TextStyle(color: Colors.white30, fontSize: 13),
        prefixIcon: const Icon(Icons.key, color: Colors.white70),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureKey ? Icons.visibility_off : Icons.visibility,
            color: Colors.white70,
          ),
          onPressed: () {
            setState(() {
              _obscureKey = !_obscureKey;
            });
          },
        ),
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
    );
  }

  Widget _buildProviderBadge() {
    if (_detectedProvider == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline,
              color: Color(0xFF33CC33), size: 16),
          const SizedBox(width: 6),
          Text(
            'Определен провайдер: $_detectedProvider',
            style: const TextStyle(
              color: Color(0xFF33CC33),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    if (_errorMessage == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF442222),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.redAccent),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitApiKey,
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
                'Проверить и продолжить',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }
}
