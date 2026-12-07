import 'package:flutter/material.dart'; // Импорт основных виджетов Flutter
import 'package:flutter/services.dart'; // Импорт для работы с системными сервисами (буфер обмена)
import 'package:provider/provider.dart'; // Импорт для работы с провайдерами состояния
import 'package:google_fonts/google_fonts.dart'; // Импорт для работы со шрифтами Google
import '../providers/chat_provider.dart'; // Импорт провайдера чата
import '../models/message.dart'; // Импорт модели сообщения
import '../services/database_service.dart'; // Импорт сервиса базы данных
import 'api_key_screen.dart'; // Импорт экрана ввода API ключа

// Виджет для обработки ошибок в UI
class ErrorBoundary extends StatelessWidget {
  final Widget child; // Определение неизменяемой переменной

  const ErrorBoundary(
      {super.key, required this.child}); // Определение константного значения

  @override // Выполнение операции в строке
  Widget build(BuildContext context) {
    // Построение структуры виджета (UI)
    return Builder(
      // Возврат значения
      builder: (context) {
        try {
          return child; // Возврат значения
        } catch (error, stackTrace) {
          debugPrint(
              'Error in ErrorBoundary: $error'); // Выполнение операции в строке
          debugPrint(
              'Stack trace: $stackTrace'); // Выполнение операции в строке
          return Container(
            // Возврат значения
            padding:
                const EdgeInsets.all(12), // Определение константного значения
            color: Colors.red, // Выполнение операции в строке
            child: Text(
              // Дочерний элемент контейнера/виджета
              'Error: $error', // Выполнение операции в строке
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12), // Определение константного значения
            ), // Выполнение операции в строке
          ); // Выполнение операции в строке
        }
      }, // Выполнение операции в строке
    ); // Выполнение операции в строке
  }
}

// Виджет для отображения отдельного сообщения в чате
class _MessageBubble extends StatelessWidget {
  final ChatMessage message; // Определение неизменяемой переменной
  final List<ChatMessage> messages; // Определение неизменяемой переменной
  final int index; // Определение неизменяемой переменной

  const _MessageBubble({
    required this.message, // Выполнение операции в строке
    required this.messages, // Выполнение операции в строке
    required this.index, // Выполнение операции в строке
  }); // Выполнение операции в строке

  @override // Выполнение операции в строке
  Widget build(BuildContext context) {
    // Построение структуры виджета (UI)
    return Align(
      // Возврат значения
      alignment: message.isUser
          ? Alignment.centerRight
          : Alignment.centerLeft, // Выполнение операции в строке
      child: Column(
        // Дочерний элемент контейнера/виджета
        crossAxisAlignment: // Выполнение операции в строке
            message.isUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start, // Выполнение операции в строке
        mainAxisSize: MainAxisSize.min, // Выполнение операции в строке
        children: [
          // Выполнение операции в строке
          Container(
            // Выполнение операции в строке
            constraints: BoxConstraints(
              // Выполнение операции в строке
              maxWidth: MediaQuery.of(context).size.width *
                  0.75, // Выполнение операции в строке
            ), // Выполнение операции в строке
            margin: const EdgeInsets.symmetric(
                vertical: 6.0), // Определение константного значения
            padding:
                const EdgeInsets.all(10.0), // Определение константного значения
            decoration: BoxDecoration(
              // Стилизация и оформление элемента
              color: message.isUser // Выполнение операции в строке
                  ? const Color(0xFF1A73E8) // Определение константного значения
                  : const Color(
                      0xFF424242), // Определение константного значения
              borderRadius:
                  BorderRadius.circular(16), // Выполнение операции в строке
            ), // Выполнение операции в строке
            child: SelectableText(
              // Дочерний элемент контейнера/виджета
              message.cleanContent, // Выполнение операции в строке
              style: GoogleFonts.roboto(
                // Выполнение операции в строке
                color: Colors.white, // Выполнение операции в строке
                fontSize: 13, // Выполнение операции в строке
                locale: const Locale(
                    'ru', 'RU'), // Определение константного значения
              ), // Выполнение операции в строке
            ), // Выполнение операции в строке
          ), // Выполнение операции в строке
          if (message.tokens != null ||
              message.cost != null) // Выполнение операции в строке
            Padding(
              // Выполнение операции в строке
              padding: const EdgeInsets.only(
                  top: 4), // Определение константного значения
              child: Row(
                // Дочерний элемент контейнера/виджета
                mainAxisSize: MainAxisSize.min, // Выполнение операции в строке
                children: [
                  // Выполнение операции в строке
                  if (message.tokens != null) // Выполнение операции в строке
                    Text(
                      // Выполнение операции в строке
                      'Токенов: ${message.tokens}', // Выполнение операции в строке
                      style: const TextStyle(
                        // Определение константного значения
                        color: Colors.white54, // Выполнение операции в строке
                        fontSize: 11, // Выполнение операции в строке
                      ), // Выполнение операции в строке
                    ), // Выполнение операции в строке
                  if (message.tokens != null &&
                      message.cost != null) // Выполнение операции в строке
                    const SizedBox(
                        width: 8), // Определение константного значения
                  if (message.cost != null) // Выполнение операции в строке
                    Consumer<ChatProvider>(
                      // Выполнение операции в строке
                      builder: (context, chatProvider, child) {
                        final isVsetgpt = // Определение неизменяемой переменной
                            chatProvider.baseUrl?.contains(
                                    'vsetgpt.ru') == // Выполнение операции в строке
                                true; // Выполнение операции в строке
                        return Text(
                          // Возврат значения
                          message.cost! < 0.001 // Выполнение операции в строке
                              ? isVsetgpt // Выполнение операции в строке
                                  ? 'Стоимость: <0.001₽' // Выполнение операции в строке
                                  : 'Стоимость: <\$0.001' // Выполнение операции в строке
                              : isVsetgpt // Выполнение операции в строке
                                  ? 'Стоимость: ${message.cost!.toStringAsFixed(3)}₽' // Выполнение операции в строке
                                  : 'Стоимость: \$${message.cost!.toStringAsFixed(3)}', // Выполнение операции в строке
                          style: const TextStyle(
                            // Определение константного значения
                            color:
                                Colors.white54, // Выполнение операции в строке
                            fontSize: 11, // Выполнение операции в строке
                          ), // Выполнение операции в строке
                        ); // Выполнение операции в строке
                      }, // Выполнение операции в строке
                    ), // Выполнение операции в строке
                  IconButton(
                    // Интерактивная кнопка с иконкой
                    icon: const Icon(Icons.copy,
                        size: 16), // Определение графического значка кнопки
                    color: Colors.white54, // Выполнение операции в строке
                    padding: const EdgeInsets.all(
                        4), // Определение константного значения
                    constraints: const BoxConstraints(
                      // Определение константного значения
                      minWidth: 24, // Выполнение операции в строке
                      minHeight: 24, // Выполнение операции в строке
                    ), // Выполнение операции в строке
                    onPressed: () {
                      // Обработчик нажатия на элемент
                      final textToCopy = message
                              .isUser // Определение неизменяемой переменной
                          ? message.cleanContent // Выполнение операции в строке
                          : '${messages[index - 1].cleanContent}\n\n${message.cleanContent}'; // Выполнение операции в строке
                      Clipboard.setData(ClipboardData(
                          text: textToCopy)); // Выполнение операции в строке
                      ScaffoldMessenger.of(context).showSnackBar(
                        // Отображение всплывающего уведомления об ошибке
                        const SnackBar(
                          // Определение константного значения
                          content: Text(
                              'Текст скопирован', // Выполнение операции в строке
                              style: TextStyle(
                                  fontSize:
                                      12)), // Выполнение операции в строке
                          backgroundColor:
                              Colors.green, // Выполнение операции в строке
                          duration: Duration(
                              seconds: 1), // Длительность выполнения анимации
                        ), // Выполнение операции в строке
                      ); // Выполнение операции в строке
                    }, // Выполнение операции в строке
                    tooltip: 'Копировать текст', // Выполнение операции в строке
                  ), // Выполнение операции в строке
                  const Spacer() // Определение константного значения
                ], // Выполнение операции в строке
              ), // Выполнение операции в строке
            ), // Выполнение операции в строке
        ], // Выполнение операции в строке
      ), // Выполнение операции в строке
    ); // Выполнение операции в строке
  }
}

// Виджет для ввода сообщений
class _MessageInput extends StatefulWidget {
  final void Function(String)
      onSubmitted; // Определение неизменяемой переменной

  const _MessageInput(
      {required this.onSubmitted}); // Определение константного значения

  @override // Выполнение операции в строке
  _MessageInputState createState() =>
      _MessageInputState(); // Выполнение операции в строке
}

// Состояние виджета ввода сообщений
class _MessageInputState extends State<_MessageInput> {
  // Контроллер для управления текстовым полем
  final _controller =
      TextEditingController(); // Определение неизменяемой переменной
  // Флаг, указывающий, вводится ли сейчас сообщение
  bool _isComposing = false; // Выполнение операции в строке

  @override // Выполнение операции в строке
  void dispose() {
    // Освобождение ресурсов при уничтожении виджета
    _controller.dispose(); // Выполнение операции в строке
    super.dispose(); // Вызов очистки ресурсов базового класса
  }

  void _handleSubmitted(String text) {
    _controller.clear(); // Выполнение операции в строке
    setState(() {
      _isComposing = false; // Выполнение операции в строке
    }); // Выполнение операции в строке
    widget.onSubmitted(text); // Выполнение операции в строке
  }

  @override // Выполнение операции в строке
  Widget build(BuildContext context) {
    // Построение структуры виджета (UI)
    return Container(
      // Возврат значения
      margin: const EdgeInsets.symmetric(
          horizontal: 6.0), // Определение константного значения
      decoration: BoxDecoration(
        // Стилизация и оформление элемента
        color: const Color(0xFF333333), // Определение константного значения
        borderRadius: BorderRadius.circular(16), // Выполнение операции в строке
      ), // Выполнение операции в строке
      child: Row(
        // Дочерний элемент контейнера/виджета
        children: [
          // Выполнение операции в строке
          Expanded(
            // Заполнение оставшегося свободного пространства
            child: TextField(
              // Дочерний элемент контейнера/виджета
              controller: _controller, // Связывание текстового контроллера
              onChanged: (String text) {
                setState(() {
                  _isComposing =
                      text.trim().isNotEmpty; // Выполнение операции в строке
                }); // Выполнение операции в строке
              }, // Выполнение операции в строке
              onSubmitted: _isComposing
                  ? _handleSubmitted
                  : null, // Выполнение операции в строке
              decoration: const InputDecoration(
                // Стилизация и оформление элемента
                hintText:
                    'Введите сообщение...', // Выполнение операции в строке
                hintStyle: TextStyle(
                    color: Colors.white54,
                    fontSize: 13), // Выполнение операции в строке
                border: InputBorder.none, // Выполнение операции в строке
                contentPadding: EdgeInsets.symmetric(
                  // Выполнение операции в строке
                  horizontal: 12.0, // Выполнение операции в строке
                  vertical: 8.0, // Выполнение операции в строке
                ), // Выполнение операции в строке
              ), // Выполнение операции в строке
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13), // Определение константного значения
            ), // Выполнение операции в строке
          ), // Выполнение операции в строке
          IconButton(
            // Интерактивная кнопка с иконкой
            icon: const Icon(Icons.send,
                size: 20), // Определение графического значка кнопки
            color: _isComposing
                ? Colors.blue
                : Colors.grey, // Выполнение операции в строке
            onPressed: // Обработчик нажатия на элемент
                _isComposing
                    ? () => _handleSubmitted(_controller.text)
                    : null, // Выполнение операции в строке
            padding:
                const EdgeInsets.all(8), // Определение константного значения
          ), // Выполнение операции в строке
        ], // Выполнение операции в строке
      ), // Выполнение операции в строке
    ); // Выполнение операции в строке
  }
}

// Основной экран чата
class ChatScreen extends StatelessWidget {
  // Главный экран чата (StatefulWidget)
  const ChatScreen({super.key}); // Определение константного значения

  @override // Выполнение операции в строке
  Widget build(BuildContext context) {
    // Построение структуры виджета (UI)
    return ErrorBoundary(
      // Возврат значения
      child: Scaffold(
        // Дочерний элемент контейнера/виджета
        backgroundColor:
            const Color(0xFF1E1E1E), // Определение константного значения
        appBar: _buildAppBar(context), // Выполнение операции в строке
        body: SafeArea(
          // Основное тело экрана
          child: Column(
            // Дочерний элемент контейнера/виджета
            children: [
              // Выполнение операции в строке
              Expanded(
                // Заполнение оставшегося свободного пространства
                child:
                    _buildMessagesList(), // Дочерний элемент контейнера/виджета
              ), // Выполнение операции в строке
              _buildInputArea(context), // Выполнение операции в строке
              _buildActionButtons(context), // Выполнение операции в строке
            ], // Выполнение операции в строке
          ), // Выполнение операции в строке
        ), // Выполнение операции в строке
      ), // Выполнение операции в строке
    ); // Выполнение операции в строке
  }

  // Построение верхней панели приложения
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      // Возврат значения
      backgroundColor:
          const Color(0xFF262626), // Определение константного значения
      toolbarHeight: 48, // Выполнение операции в строке
      title: Row(
        // Заголовок панели инструментов
        children: [
          // Выполнение операции в строке
          _buildModelSelector(context), // Выполнение операции в строке
          const Spacer(), // Определение константного значения
          _buildBalanceDisplay(context), // Выполнение операции в строке
          _buildMenuButton(context), // Выполнение операции в строке
        ], // Выполнение операции в строке
      ), // Выполнение операции в строке
    ); // Выполнение операции в строке
  }

  // Построение выпадающего списка для выбора модели
  Widget _buildModelSelector(BuildContext context) {
    return Consumer<ChatProvider>(
      // Возврат значения
      builder: (context, chatProvider, child) {
        return SizedBox(
          // Возврат значения
          width: MediaQuery.of(context).size.width *
              0.6, // Выполнение операции в строке
          child: DropdownButton<String>(
            // Дочерний элемент контейнера/виджета
            value: chatProvider.currentModel, // Выполнение операции в строке
            hint: const Text(
              // Определение константного значения
              'Выберите модель', // Выполнение операции в строке
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12), // Выполнение операции в строке
              overflow: TextOverflow.ellipsis, // Выполнение операции в строке
            ), // Выполнение операции в строке
            dropdownColor:
                const Color(0xFF333333), // Определение константного значения
            style: const TextStyle(
                color: Colors.white,
                fontSize: 12), // Определение константного значения
            isExpanded: true, // Выполнение операции в строке
            underline: Container(
              // Выполнение операции в строке
              height: 1, // Выполнение операции в строке
              color: Colors.blue, // Выполнение операции в строке
            ), // Выполнение операции в строке
            onChanged: (String? newValue) {
              if (newValue != null) {
                chatProvider
                    .setCurrentModel(newValue); // Выполнение операции в строке
              }
            }, // Выполнение операции в строке
            items: chatProvider.availableModels // Выполнение операции в строке
                .map<DropdownMenuItem<String>>((Map<String, dynamic> model) {
              return DropdownMenuItem<String>(
                // Возврат значения
                value: model['id'], // Выполнение операции в строке
                child: Column(
                  // Дочерний элемент контейнера/виджета
                  crossAxisAlignment:
                      CrossAxisAlignment.start, // Выполнение операции в строке
                  children: [
                    // Выполнение операции в строке
                    Text(
                      // Выполнение операции в строке
                      model['name'] ?? '', // Выполнение операции в строке
                      overflow:
                          TextOverflow.ellipsis, // Выполнение операции в строке
                      style: const TextStyle(
                          fontSize: 12), // Определение константного значения
                    ), // Выполнение операции в строке
                    const SizedBox(
                        height: 4), // Определение константного значения
                    Row(
                      // Выполнение операции в строке
                      children: [
                        // Выполнение операции в строке
                        Tooltip(
                          // Выполнение операции в строке
                          message:
                              'Входные токены', // Выполнение операции в строке
                          child: const Icon(Icons.arrow_upward,
                              size: 12), // Дочерний элемент контейнера/виджета
                        ), // Выполнение операции в строке
                        Text(
                          // Выполнение операции в строке
                          chatProvider.formatPricing(
                              // Выполнение операции в строке
                              double.tryParse(model['pricing']?[
                                      'prompt']) ?? // Выполнение операции в строке
                                  0.0), // Выполнение операции в строке
                          style: const TextStyle(
                              fontSize:
                                  10), // Определение константного значения
                        ), // Выполнение операции в строке
                        const SizedBox(
                            width: 8), // Определение константного значения
                        Tooltip(
                          // Выполнение операции в строке
                          message: 'Генерация', // Выполнение операции в строке
                          child: const Icon(Icons.arrow_downward,
                              size: 12), // Дочерний элемент контейнера/виджета
                        ), // Выполнение операции в строке
                        Text(
                          // Выполнение операции в строке
                          chatProvider.formatPricing(double.tryParse(
                                  // Выполнение операции в строке
                                  model['pricing']?[
                                      'completion']) ?? // Выполнение операции в строке
                              0.0), // Выполнение операции в строке
                          style: const TextStyle(
                              fontSize:
                                  10), // Определение константного значения
                        ), // Выполнение операции в строке
                        const SizedBox(
                            width: 8), // Определение константного значения
                        Tooltip(
                          // Выполнение операции в строке
                          message: 'Контекст', // Выполнение операции в строке
                          child: const Icon(Icons.memory,
                              size: 12), // Дочерний элемент контейнера/виджета
                        ), // Выполнение операции в строке
                        Text(
                          // Выполнение операции в строке
                          ' ${model['context_length'] ?? '0'}', // Выполнение операции в строке
                          style: const TextStyle(
                              fontSize:
                                  10), // Определение константного значения
                        ), // Выполнение операции в строке
                      ], // Выполнение операции в строке
                    ), // Выполнение операции в строке
                  ], // Выполнение операции в строке
                ), // Выполнение операции в строке
              ); // Выполнение операции в строке
            }).toList(), // Выполнение операции в строке
          ), // Выполнение операции в строке
        ); // Выполнение операции в строке
      }, // Выполнение операции в строке
    ); // Выполнение операции в строке
  }

  // Отображение текущего баланса пользователя
  Widget _buildBalanceDisplay(BuildContext context) {
    return Consumer<ChatProvider>(
      // Возврат значения
      builder: (context, chatProvider, child) {
        return Padding(
          // Возврат значения
          padding: const EdgeInsets.symmetric(
              horizontal: 3.0), // Определение константного значения
          child: Row(
            // Дочерний элемент контейнера/виджета
            children: [
              // Выполнение операции в строке
              Icon(Icons.credit_card,
                  size: 12,
                  color: Colors.white70), // Выполнение операции в строке
              const SizedBox(width: 4), // Определение константного значения
              Text(
                // Выполнение операции в строке
                chatProvider.balance, // Выполнение операции в строке
                style: const TextStyle(
                  // Определение константного значения
                  color: Color(0xFF33CC33), // Выполнение операции в строке
                  fontSize: 12, // Выполнение операции в строке
                ), // Выполнение операции в строке
              ), // Выполнение операции в строке
            ], // Выполнение операции в строке
          ), // Выполнение операции в строке
        ); // Выполнение операции в строке
      }, // Выполнение операции в строке
    ); // Выполнение операции в строке
  }

  // Построение кнопки меню с дополнительными опциями
  Widget _buildMenuButton(BuildContext context) {
    return PopupMenuButton<String>(
      // Возврат значения
      icon: const Icon(Icons.more_vert,
          color: Colors.white,
          size: 16), // Определение графического значка кнопки
      color: const Color(0xFF333333), // Определение константного значения
      onSelected: (String choice) async {
        final chatProvider = context.read<
            ChatProvider>(); // Получение провайдера чата без прослушивания изменений
        switch (choice) {
          case 'export': // Выполнение операции в строке
            final path = await chatProvider
                .exportMessagesAsJson(); // Определение неизменяемой переменной
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                // Отображение всплывающего уведомления об ошибке
                SnackBar(
                  // Выполнение операции в строке
                  content: Text(
                      'История сохранена в: $path', // Выполнение операции в строке
                      style: const TextStyle(
                          fontSize: 12)), // Определение константного значения
                  backgroundColor: Colors.green, // Выполнение операции в строке
                ), // Выполнение операции в строке
              ); // Выполнение операции в строке
            }
            break; // Выполнение операции в строке
          case 'logs': // Выполнение операции в строке
            final path = await chatProvider
                .exportLogs(); // Определение неизменяемой переменной
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                // Отображение всплывающего уведомления об ошибке
                SnackBar(
                  // Выполнение операции в строке
                  content: Text(
                      'Логи сохранены в: $path', // Выполнение операции в строке
                      style: const TextStyle(
                          fontSize: 12)), // Определение константного значения
                  backgroundColor: Colors.green, // Выполнение операции в строке
                ), // Выполнение операции в строке
              ); // Выполнение операции в строке
            }
            break; // Выполнение операции в строке
          case 'clear': // Выполнение операции в строке
            _showClearHistoryDialog(context); // Выполнение операции в строке
            break; // Выполнение операции в строке
          case 'logout': // Выполнение операции в строке
            final confirm = await showDialog<bool>(
              // Определение неизменяемой переменной
              context: context, // Выполнение операции в строке
              builder: (dContext) => AlertDialog(
                // Выполнение операции в строке
                backgroundColor: const Color(
                    0xFF262626), // Определение константного значения
                title: const Text(
                    'Сменить ключ', // Заголовок панели инструментов
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18)), // Выполнение операции в строке
                content: const Text(
                  // Определение константного значения
                  'Вы уверены, что хотите сбросить текущий API-ключ?', // Выполнение операции в строке
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14), // Выполнение операции в строке
                ), // Выполнение операции в строке
                actions: [
                  // Список дополнительных действий в AppBar
                  TextButton(
                    // Выполнение операции в строке
                    onPressed: () => Navigator.of(dContext)
                        .pop(false), // Обработчик нажатия на элемент
                    child: const Text(
                        'Отмена'), // Дочерний элемент контейнера/виджета
                  ), // Выполнение операции в строке
                  ElevatedButton(
                    // Выполнение операции в строке
                    style: ElevatedButton.styleFrom(
                      // Выполнение операции в строке
                      backgroundColor:
                          Colors.redAccent, // Выполнение операции в строке
                      foregroundColor:
                          Colors.white, // Выполнение операции в строке
                    ), // Выполнение операции в строке
                    onPressed: () => Navigator.of(dContext)
                        .pop(true), // Обработчик нажатия на элемент
                    child: const Text(
                        'Сбросить'), // Дочерний элемент контейнера/виджета
                  ), // Выполнение операции в строке
                ], // Выполнение операции в строке
              ), // Выполнение операции в строке
            ); // Выполнение операции в строке
            if (confirm == true) {
              await DatabaseService()
                  .clearAuthData(); // Выполнение операции в строке
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  // Выполнение операции в строке
                  MaterialPageRoute(
                      builder: (_) =>
                          const ApiKeyScreen()), // Определение константного значения
                  (route) => false, // Выполнение операции в строке
                ); // Выполнение операции в строке
              }
            }
            break; // Выполнение операции в строке
        }
      }, // Выполнение операции в строке
      itemBuilder: (BuildContext context) => [
        // Функция построения отдельного элемента списка
        const PopupMenuItem<String>(
          // Определение константного значения
          value: 'export', // Выполнение операции в строке
          height: 40, // Выполнение операции в строке
          child: Text('Экспорт истории', // Дочерний элемент контейнера/виджета
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 12)), // Выполнение операции в строке
        ), // Выполнение операции в строке
        const PopupMenuItem<String>(
          // Определение константного значения
          value: 'logs', // Выполнение операции в строке
          height: 40, // Выполнение операции в строке
          child: Text('Скачать логи', // Дочерний элемент контейнера/виджета
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 12)), // Выполнение операции в строке
        ), // Выполнение операции в строке
        const PopupMenuItem<String>(
          // Определение константного значения
          value: 'clear', // Выполнение операции в строке
          height: 40, // Выполнение операции в строке
          child: Text('Очистить историю', // Дочерний элемент контейнера/виджета
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 12)), // Выполнение операции в строке
        ), // Выполнение операции в строке
        const PopupMenuItem<String>(
          // Определение константного значения
          value: 'logout', // Выполнение операции в строке
          height: 40, // Выполнение операции в строке
          child: Text('Сменить API-ключ', // Дочерний элемент контейнера/виджета
              style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: 12)), // Выполнение операции в строке
        ), // Выполнение операции в строке
      ], // Выполнение операции в строке
    ); // Выполнение операции в строке
  }

  // Построение списка сообщений чата
  Widget _buildMessagesList() {
    return Consumer<ChatProvider>(
      // Возврат значения
      builder: (context, chatProvider, child) {
        return ListView.builder(
          // Динамический построитель прокручиваемого списка
          padding: const EdgeInsets.symmetric(
              horizontal: 8.0,
              vertical: 4.0), // Определение константного значения
          reverse: false, // Выполнение операции в строке
          itemCount: chatProvider
              .messages.length, // Общее количество элементов в списке
          itemBuilder: (context, index) {
            // Функция построения отдельного элемента списка
            final message = chatProvider
                .messages[index]; // Определение неизменяемой переменной
            return _MessageBubble(
              // Возврат значения
              message: message, // Выполнение операции в строке
              messages: chatProvider.messages, // Выполнение операции в строке
              index: index, // Выполнение операции в строке
            ); // Выполнение операции в строке
          }, // Выполнение операции в строке
        ); // Выполнение операции в строке
      }, // Выполнение операции в строке
    ); // Выполнение операции в строке
  }

  // Построение области ввода сообщений
  Widget _buildInputArea(BuildContext context) {
    return Container(
      // Возврат значения
      padding: const EdgeInsets.symmetric(
          horizontal: 4.0, vertical: 4.0), // Определение константного значения
      color: const Color(0xFF262626), // Определение константного значения
      child: Row(
        // Дочерний элемент контейнера/виджета
        children: [
          // Выполнение операции в строке
          Expanded(
            // Заполнение оставшегося свободного пространства
            child: _MessageInput(
              // Дочерний элемент контейнера/виджета
              onSubmitted: (String text) {
                if (text.trim().isNotEmpty) {
                  context
                      .read<ChatProvider>()
                      .sendMessage(text); // Выполнение операции в строке
                }
              }, // Выполнение операции в строке
            ), // Выполнение операции в строке
          ), // Выполнение операции в строке
        ], // Выполнение операции в строке
      ), // Выполнение операции в строке
    ); // Выполнение операции в строке
  }

  // Построение панели с кнопками действий
  Widget _buildActionButtons(BuildContext context) {
    return Container(
      // Возврат значения
      padding: const EdgeInsets.symmetric(
          horizontal: 4.0, vertical: 4.0), // Определение константного значения
      color: const Color(0xFF262626), // Определение константного значения
      child: Row(
        // Дочерний элемент контейнера/виджета
        mainAxisAlignment:
            MainAxisAlignment.spaceEvenly, // Выполнение операции в строке
        children: [
          // Выполнение операции в строке
          _buildActionButton(
            // Выполнение операции в строке
            context: context, // Выполнение операции в строке
            icon: Icons.save, // Выполнение операции в строке
            label: 'Сохранить', // Выполнение операции в строке
            color: const Color(0xFF1A73E8), // Определение константного значения
            onPressed: () async {
              // Обработчик нажатия на элемент
              final path = // Определение неизменяемой переменной
                  await context
                      .read<ChatProvider>()
                      .exportMessagesAsJson(); // Выполнение операции в строке
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  // Отображение всплывающего уведомления об ошибке
                  SnackBar(
                    // Выполнение операции в строке
                    content: Text(
                        'История сохранена в: $path', // Выполнение операции в строке
                        style: const TextStyle(
                            fontSize: 12)), // Определение константного значения
                    backgroundColor:
                        Colors.green, // Выполнение операции в строке
                  ), // Выполнение операции в строке
                ); // Выполнение операции в строке
              }
            }, // Выполнение операции в строке
          ), // Выполнение операции в строке
          _buildActionButton(
            // Выполнение операции в строке
            context: context, // Выполнение операции в строке
            icon: Icons.analytics, // Выполнение операции в строке
            label: 'Аналитика', // Выполнение операции в строке
            color: const Color(0xFF33CC33), // Определение константного значения
            onPressed: () =>
                _showAnalyticsDialog(context), // Обработчик нажатия на элемент
          ), // Выполнение операции в строке
          _buildActionButton(
            // Выполнение операции в строке
            context: context, // Выполнение операции в строке
            icon: Icons.delete, // Выполнение операции в строке
            label: 'Очистить', // Выполнение операции в строке
            color: const Color(0xFFCC3333), // Определение константного значения
            onPressed: () => _showClearHistoryDialog(
                context), // Обработчик нажатия на элемент
          ), // Выполнение операции в строке
        ], // Выполнение операции в строке
      ), // Выполнение операции в строке
    ); // Выполнение операции в строке
  }

  // Создание отдельной кнопки действия с заданными параметрами
  Widget _buildActionButton({
    required BuildContext context, // Выполнение операции в строке
    required IconData icon, // Выполнение операции в строке
    required String label, // Выполнение операции в строке
    required Color color, // Выполнение операции в строке
    required VoidCallback onPressed, // Выполнение операции в строке
  }) {
    return SizedBox(
      // Возврат значения
      height: 32, // Выполнение операции в строке
      child: ElevatedButton.icon(
        // Дочерний элемент контейнера/виджета
        icon: Icon(icon, size: 16), // Выполнение операции в строке
        label: Text(label,
            style: const TextStyle(
                fontSize: 12)), // Определение константного значения
        onPressed: onPressed, // Обработчик нажатия на элемент
        style: ElevatedButton.styleFrom(
          // Выполнение операции в строке
          backgroundColor: color, // Выполнение операции в строке
          foregroundColor: Colors.white, // Выполнение операции в строке
          padding: const EdgeInsets.symmetric(
              horizontal: 8.0), // Определение константного значения
        ), // Выполнение операции в строке
      ), // Выполнение операции в строке
    ); // Выполнение операции в строке
  }

  // Отображение диалога с аналитикой использования чата
  void _showAnalyticsDialog(BuildContext context) {
    final chatProvider = context.read<
        ChatProvider>(); // Получение провайдера чата без прослушивания изменений
    showDialog(
      // Выполнение операции в строке
      context: context, // Выполнение операции в строке
      builder: (BuildContext context) {
        return AlertDialog(
          // Возврат значения
          backgroundColor:
              const Color(0xFF333333), // Определение константного значения
          title: const Text(
            // Заголовок панели инструментов
            'Статистика', // Выполнение операции в строке
            style: TextStyle(
                color: Colors.white,
                fontSize: 14), // Выполнение операции в строке
          ), // Выполнение операции в строке
          content: SingleChildScrollView(
            // Выполнение операции в строке
            child: Column(
              // Дочерний элемент контейнера/виджета
              mainAxisSize: MainAxisSize.min, // Выполнение операции в строке
              crossAxisAlignment:
                  CrossAxisAlignment.start, // Выполнение операции в строке
              children: [
                // Выполнение операции в строке
                Text(
                  // Выполнение операции в строке
                  'Всего сообщений: ${chatProvider.messages.length}', // Выполнение операции в строке
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12), // Определение константного значения
                ), // Выполнение операции в строке
                const SizedBox(height: 8), // Определение константного значения
                Text(
                  // Выполнение операции в строке
                  'Баланс: ${chatProvider.balance}', // Выполнение операции в строке
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12), // Определение константного значения
                ), // Выполнение операции в строке
                const SizedBox(height: 16), // Определение константного значения
                const Text(
                  // Определение константного значения
                  'Использование по моделям:', // Выполнение операции в строке
                  style: TextStyle(
                      // Выполнение операции в строке
                      color: Colors.white, // Выполнение операции в строке
                      fontWeight:
                          FontWeight.bold, // Выполнение операции в строке
                      fontSize: 12), // Выполнение операции в строке
                ), // Выполнение операции в строке
                const SizedBox(height: 8), // Определение константного значения
                ...chatProvider.messages // Выполнение операции в строке
                    .fold<Map<String, Map<String, dynamic>>>(
                      // Выполнение операции в строке
                      {}, // Выполнение операции в строке
                      (map, msg) {
                        if (msg.modelId != null) {
                          if (!map.containsKey(msg.modelId)) {
                            map[msg.modelId!] = {
                              'count': 0, // Выполнение операции в строке
                              'tokens': 0, // Выполнение операции в строке
                              'cost': 0.0, // Выполнение операции в строке
                            }; // Выполнение операции в строке
                          }
                          map[msg.modelId]![
                                  'count'] = // Выполнение операции в строке
                              map[msg.modelId]!['count']! +
                                  1; // Выполнение операции в строке
                          if (msg.tokens != null) {
                            map[msg.modelId]![
                                    'tokens'] = // Выполнение операции в строке
                                map[msg.modelId]!['tokens']! +
                                    msg.tokens!; // Выполнение операции в строке
                          }
                          if (msg.cost != null) {
                            map[msg.modelId]![
                                    'cost'] = // Выполнение операции в строке
                                map[msg.modelId]!['cost']! +
                                    msg.cost!; // Выполнение операции в строке
                          }
                        }
                        return map; // Возврат значения
                      }, // Выполнение операции в строке
                    ) // Выполнение операции в строке
                    .entries // Выполнение операции в строке
                    .map((entry) => Padding(
                          // Выполнение операции в строке
                          padding: const EdgeInsets.only(
                              left: 12,
                              bottom: 6), // Определение константного значения
                          child: Column(
                            // Дочерний элемент контейнера/виджета
                            crossAxisAlignment: CrossAxisAlignment
                                .start, // Выполнение операции в строке
                            children: [
                              // Выполнение операции в строке
                              Text(
                                // Выполнение операции в строке
                                entry.key, // Выполнение операции в строке
                                style: const TextStyle(
                                  // Определение константного значения
                                  color: Colors
                                      .white70, // Выполнение операции в строке
                                  fontWeight: FontWeight
                                      .bold, // Выполнение операции в строке
                                ), // Выполнение операции в строке
                              ), // Выполнение операции в строке
                              Text(
                                // Выполнение операции в строке
                                'Сообщений: ${entry.value['count']}', // Выполнение операции в строке
                                style: const TextStyle(
                                    // Определение константного значения
                                    color: Colors.white70,
                                    fontSize:
                                        12), // Выполнение операции в строке
                              ), // Выполнение операции в строке
                              if (entry.value['tokens'] > 0) ...[
                                // Выполнение операции в строке
                                Text(
                                  // Выполнение операции в строке
                                  'Токенов: ${entry.value['tokens']}', // Выполнение операции в строке
                                  style: const TextStyle(
                                      // Определение константного значения
                                      color: Colors.white70,
                                      fontSize:
                                          12), // Выполнение операции в строке
                                ), // Выполнение операции в строке
                                Consumer<ChatProvider>(
                                  // Выполнение операции в строке
                                  builder: (context, chatProvider, child) {
                                    final isVsetgpt = chatProvider
                                            .baseUrl // Определение неизменяемой переменной
                                            ?.contains(
                                                'vsetgpt.ru') == // Выполнение операции в строке
                                        true; // Выполнение операции в строке
                                    return Text(
                                      // Возврат значения
                                      isVsetgpt // Выполнение операции в строке
                                          ? 'Стоимость: ${entry.value['cost'] < 1e-8 ? '0.0' : entry.value['cost'].toStringAsFixed(8)}₽' // Выполнение операции в строке
                                          : 'Стоимость: \$${entry.value['cost'] < 1e-8 ? '0.0' : entry.value['cost'].toStringAsFixed(8)}', // Выполнение операции в строке
                                      style: const TextStyle(
                                          // Определение константного значения
                                          color: Colors.white70,
                                          fontSize:
                                              12), // Выполнение операции в строке
                                    ); // Выполнение операции в строке
                                  }, // Выполнение операции в строке
                                ), // Выполнение операции в строке
                              ], // Выполнение операции в строке
                            ], // Выполнение операции в строке
                          ), // Выполнение операции в строке
                        )), // Выполнение операции в строке
              ], // Выполнение операции в строке
            ), // Выполнение операции в строке
          ), // Выполнение операции в строке
          actions: [
            // Список дополнительных действий в AppBar
            TextButton(
              // Выполнение операции в строке
              onPressed: () =>
                  Navigator.of(context).pop(), // Обработчик нажатия на элемент
              child: const Text('Закрыть',
                  style: TextStyle(
                      fontSize: 12)), // Дочерний элемент контейнера/виджета
            ), // Выполнение операции в строке
          ], // Выполнение операции в строке
        ); // Выполнение операции в строке
      }, // Выполнение операции в строке
    ); // Выполнение операции в строке
  }

  // Отображение диалога подтверждения очистки истории
  void _showClearHistoryDialog(BuildContext context) {
    showDialog(
      // Выполнение операции в строке
      context: context, // Выполнение операции в строке
      builder: (BuildContext context) {
        return AlertDialog(
          // Возврат значения
          backgroundColor:
              const Color(0xFF333333), // Определение константного значения
          title: const Text(
            // Заголовок панели инструментов
            'Очистить историю', // Выполнение операции в строке
            style: TextStyle(
                color: Colors.white,
                fontSize: 14), // Выполнение операции в строке
          ), // Выполнение операции в строке
          content: const Text(
            // Определение константного значения
            'Вы уверены? Это действие нельзя отменить.', // Выполнение операции в строке
            style: TextStyle(
                color: Colors.white70,
                fontSize: 12), // Выполнение операции в строке
          ), // Выполнение операции в строке
          actions: [
            // Список дополнительных действий в AppBar
            TextButton(
              // Выполнение операции в строке
              onPressed: () =>
                  Navigator.of(context).pop(), // Обработчик нажатия на элемент
              child: const Text('Отмена',
                  style: TextStyle(
                      fontSize: 12)), // Дочерний элемент контейнера/виджета
            ), // Выполнение операции в строке
            TextButton(
              // Выполнение операции в строке
              onPressed: () {
                // Обработчик нажатия на элемент
                context
                    .read<ChatProvider>()
                    .clearHistory(); // Выполнение операции в строке
                Navigator.of(context).pop(); // Выполнение операции в строке
              }, // Выполнение операции в строке
              child: const Text(
                // Дочерний элемент контейнера/виджета
                'Очистить', // Выполнение операции в строке
                style: TextStyle(
                    color: Colors.red,
                    fontSize: 12), // Выполнение операции в строке
              ), // Выполнение операции в строке
            ), // Выполнение операции в строке
          ], // Выполнение операции в строке
        ); // Выполнение операции в строке
      }, // Выполнение операции в строке
    ); // Выполнение операции в строке
  }
}
