import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'dart:convert';

// Notification Service
class NotificationService {
  static final NotificationService _notificationService =
      NotificationService._internal();
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  factory NotificationService() {
    return _notificationService;
  }

  NotificationService._internal();

  Future<void> initNotifications() async {
    const AndroidInitializationSettings androidInitSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iOSInitSettings =
        DarwinInitializationSettings();
    const InitializationSettings initSettings = InitializationSettings(
      android: androidInitSettings,
      iOS: iOSInitSettings,
    );

    await _notificationsPlugin.initialize(settings: initSettings);
  }

  Future<void> scheduleNotification(
      int id, String title, String body, DateTime? dueDate) async {
    if (dueDate == null) return;

    const androidDetails = AndroidNotificationDetails(
      'todo_channel',
      'Todo Notifications',
      channelDescription: 'Todo task reminders',
      importance: Importance.max,
      priority: Priority.high,
    );

    const iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

    final tzDateTime = tz.TZDateTime.from(dueDate, tz.local);
    await _notificationsPlugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tzDateTime,
      notificationDetails: notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id: id);
  }

  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().initNotifications();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const TodoApp());
}

class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  bool _isDarkMode = false;
  static _TodoAppState? _instance;

  @override
  void initState() {
    super.initState();
    _instance = this;
    _loadTheme();
  }

  @override
  void dispose() {
    _instance = null;
    super.dispose();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('darkMode') ?? false;
    });
  }

  static void toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    _instance?.setState(() {
      _instance!._isDarkMode = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.purple,
          brightness: Brightness.light,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.purple,
          brightness: Brightness.dark,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}

// Expose theme toggle function
void toggleAppTheme(bool value) {
  _TodoAppState.toggleTheme(value);
}

// Splash Screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const HomeScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [Colors.purple.shade900, Colors.purple.shade700]
                : [Colors.purple.shade400, Colors.purple.shade700],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle_outline,
                          size: 80,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 30),
                      const Text(
                        'Todo App',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Stay Organized',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ],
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

// Enhanced Todo Model
enum TodoPriority { none, low, medium, high }

class Todo {
  final int id;
  final String text;
  final bool completed;
  final DateTime createdAt;
  final DateTime? dueDate;
  final TodoPriority priority;
  final String? category;
  final String? notes;

  Todo({
    required this.id,
    required this.text,
    this.completed = false,
    required this.createdAt,
    this.dueDate,
    this.priority = TodoPriority.none,
    this.category,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'completed': completed,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'priority': priority.index,
      'category': category,
      'notes': notes,
    };
  }

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'],
      text: json['text'],
      completed: json['completed'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      priority: TodoPriority.values[json['priority'] ?? 0],
      category: json['category'],
      notes: json['notes'],
    );
  }

  Todo copyWith({
    String? text,
    bool? completed,
    DateTime? dueDate,
    TodoPriority? priority,
    String? category,
    String? notes,
  }) {
    return Todo(
      id: id,
      text: text ?? this.text,
      completed: completed ?? this.completed,
      createdAt: createdAt,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      notes: notes ?? this.notes,
    );
  }

  bool get isOverdue {
    if (dueDate == null || completed) return false;
    return dueDate!.isBefore(DateTime.now());
  }
}

enum FilterType { all, active, completed, overdue }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _inputController = TextEditingController();
  List<Todo> _todos = [];
  FilterType _currentFilter = FilterType.all;
  String _searchQuery = '';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadTodos();
    _scheduleAllNotifications();
  }

  Future<void> _scheduleAllNotifications() async {
    // Clear all existing notifications
    await NotificationService().cancelAllNotifications();

    // Reschedule notifications for all todos with due dates
    for (var todo in _todos) {
      if (todo.dueDate != null && !todo.completed) {
        await NotificationService().scheduleNotification(
          todo.id,
          'Task Due!',
          todo.text,
          todo.dueDate!,
        );
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final todosJson = prefs.getString('todos');
    if (todosJson != null) {
      final List<dynamic> todosList = json.decode(todosJson);
      setState(() {
        _todos = todosList.map((todo) => Todo.fromJson(todo)).toList();
      });
    }
  }

  Future<void> _saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final todosJson = json.encode(_todos.map((todo) => todo.toJson()).toList());
    await prefs.setString('todos', todosJson);
  }

  void _addTodo() {
    final text = _inputController.text.trim();
    _showTodoDialog(initialText: text);
    _inputController.clear();
  }

  void _editTodo(Todo todo) {
    _showTodoDialog(todo: todo);
  }

  void _showTodoDialog({Todo? todo, String initialText = ''}) {
    final textController =
        TextEditingController(text: todo?.text ?? initialText);
    final notesController = TextEditingController(text: todo?.notes ?? '');
    final categoryController =
        TextEditingController(text: todo?.category ?? '');
    DateTime? selectedDate = todo?.dueDate;
    TodoPriority selectedPriority = todo?.priority ?? TodoPriority.none;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(todo == null ? 'Add Todo' : 'Edit Todo'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: textController,
                  decoration: const InputDecoration(
                    labelText: 'Todo Text',
                    border: OutlineInputBorder(),
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Category (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: selectedDate ?? DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate:
                                DateTime.now().add(const Duration(days: 365)),
                          );
                          if (date != null) {
                            if (!context.mounted) return;
                            final time = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.fromDateTime(
                                selectedDate ?? DateTime.now(),
                              ),
                            );
                            if (time != null) {
                              setDialogState(() {
                                selectedDate = DateTime(
                                  date.year,
                                  date.month,
                                  date.day,
                                  time.hour,
                                  time.minute,
                                );
                              });
                            }
                          }
                        },
                        icon: const Icon(Icons.calendar_today),
                        label: Text(
                          selectedDate == null
                              ? 'Set Due Date'
                              : DateFormat('MMM dd, yyyy HH:mm')
                                  .format(selectedDate!),
                        ),
                      ),
                    ),
                    if (selectedDate != null)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setDialogState(() {
                            selectedDate = null;
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<TodoPriority>(
                  initialValue: selectedPriority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                  ),
                  items: TodoPriority.values.map((priority) {
                    return DropdownMenuItem(
                      value: priority,
                      child: Text(_getPriorityText(priority)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() {
                        selectedPriority = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final text = textController.text.trim();
                if (text.isEmpty) return;

                if (todo == null) {
                  setState(() {
                    _todos.add(Todo(
                      id: DateTime.now().millisecondsSinceEpoch,
                      text: text,
                      completed: false,
                      createdAt: DateTime.now(),
                      dueDate: selectedDate,
                      priority: selectedPriority,
                      category: categoryController.text.trim().isEmpty
                          ? null
                          : categoryController.text.trim(),
                      notes: notesController.text.trim().isEmpty
                          ? null
                          : notesController.text.trim(),
                    ));
                  });

                  // Schedule notification if due date is set
                  if (selectedDate != null) {
                    final newTodoId = _todos.last.id;
                    await NotificationService().scheduleNotification(
                      newTodoId,
                      'Task Due!',
                      text,
                      selectedDate,
                    );
                  }
                } else {
                  // Cancel old notification
                  await NotificationService().cancelNotification(todo.id);

                  setState(() {
                    _todos = _todos.map((t) {
                      if (t.id == todo.id) {
                        return t.copyWith(
                          text: text,
                          dueDate: selectedDate,
                          priority: selectedPriority,
                          category: categoryController.text.trim().isEmpty
                              ? null
                              : categoryController.text.trim(),
                          notes: notesController.text.trim().isEmpty
                              ? null
                              : notesController.text.trim(),
                        );
                      }
                      return t;
                    }).toList();
                  });

                  // Schedule new notification if due date is set
                  if (selectedDate != null) {
                    await NotificationService().scheduleNotification(
                      todo.id,
                      'Task Due!',
                      text,
                      selectedDate,
                    );
                  }
                }
                _saveTodos();
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              child: Text(todo == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  String _getPriorityText(TodoPriority priority) {
    switch (priority) {
      case TodoPriority.none:
        return 'None';
      case TodoPriority.low:
        return 'Low';
      case TodoPriority.medium:
        return 'Medium';
      case TodoPriority.high:
        return 'High';
    }
  }

  Color _getPriorityColor(TodoPriority priority) {
    switch (priority) {
      case TodoPriority.none:
        return Colors.grey;
      case TodoPriority.low:
        return Colors.green;
      case TodoPriority.medium:
        return Colors.orange;
      case TodoPriority.high:
        return Colors.red;
    }
  }

  void _toggleTodo(int id) {
    setState(() {
      _todos = _todos.map((todo) {
        if (todo.id == id) {
          // Cancel notification when marking as completed
          if (todo.dueDate != null && !todo.completed) {
            NotificationService().cancelNotification(id);
          }
          return todo.copyWith(completed: !todo.completed);
        }
        return todo;
      }).toList();
    });
    _saveTodos();
  }

  void _deleteTodo(int id) {
    // Cancel notification before deleting
    NotificationService().cancelNotification(id);

    setState(() {
      _todos.removeWhere((todo) => todo.id == id);
    });
    _saveTodos();
  }

  void _clearCompleted() {
    // Cancel notifications for all completed todos
    for (var todo in _todos.where((t) => t.completed)) {
      NotificationService().cancelNotification(todo.id);
    }

    setState(() {
      _todos.removeWhere((todo) => todo.completed);
    });
    _saveTodos();
  }

  List<Todo> _getFilteredTodos() {
    List<Todo> filtered = _todos;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((todo) {
        return todo.text.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (todo.category
                    ?.toLowerCase()
                    .contains(_searchQuery.toLowerCase()) ??
                false) ||
            (todo.notes?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
                false);
      }).toList();
    }

    // Apply status filter
    switch (_currentFilter) {
      case FilterType.active:
        return filtered.where((todo) => !todo.completed).toList();
      case FilterType.completed:
        return filtered.where((todo) => todo.completed).toList();
      case FilterType.overdue:
        return filtered.where((todo) => todo.isOverdue).toList();
      case FilterType.all:
        return filtered;
    }
  }

  int _getActiveCount() {
    return _todos.where((todo) => !todo.completed).length;
  }

  @override
  Widget build(BuildContext context) {
    final filteredTodos = _getFilteredTodos();
    final activeCount = _getActiveCount();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [Colors.purple.shade900, Colors.purple.shade800]
                : [Colors.purple.shade400, Colors.purple.shade700],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'My Todos',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black26,
                            offset: Offset(2, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings, color: Colors.white),
                      onPressed: () => _showSettings(),
                    ),
                  ],
                ),
              ),
              // Search Bar
              if (_isSearching)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search todos...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                  _searchQuery = '';
                                  _isSearching = false;
                                });
                              },
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              // Main Content
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade900 : Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 20,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Input Section
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _inputController,
                                decoration: InputDecoration(
                                  hintText: 'What needs to be done?',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.purple.shade400,
                                      width: 2,
                                    ),
                                  ),
                                  filled: true,
                                  fillColor: isDark
                                      ? Colors.grey.shade800
                                      : Colors.grey.shade50,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                                onSubmitted: (_) => _addTodo(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            FloatingActionButton(
                              onPressed: _addTodo,
                              backgroundColor: Colors.purple.shade400,
                              child: const Icon(Icons.add, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      // Filter Section
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildFilterChip('All', FilterType.all),
                            _buildFilterChip('Active', FilterType.active),
                            _buildFilterChip('Completed', FilterType.completed),
                            _buildFilterChip('Overdue', FilterType.overdue),
                          ],
                        ),
                      ),
                      // Action Buttons
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                _isSearching ? Icons.search_off : Icons.search,
                                color: Colors.purple.shade400,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isSearching = !_isSearching;
                                  if (!_isSearching) {
                                    _searchController.clear();
                                    _searchQuery = '';
                                  }
                                });
                              },
                            ),
                            const Spacer(),
                            Text(
                              '$activeCount ${activeCount == 1 ? 'item' : 'items'} left',
                              style: TextStyle(
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 10),
                            if (_todos.any((t) => t.completed))
                              TextButton(
                                onPressed: _clearCompleted,
                                child: const Text(
                                  'Clear Completed',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const Divider(),
                      // Todo List
                      Expanded(
                        child: filteredTodos.isEmpty
                            ? _buildEmptyState()
                            : ListView.builder(
                                itemCount: filteredTodos.length,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                itemBuilder: (context, index) {
                                  final todo = filteredTodos[index];
                                  return _TodoItem(
                                    key: ValueKey(todo.id),
                                    todo: todo,
                                    onToggle: () => _toggleTodo(todo.id),
                                    onDelete: () => _deleteTodo(todo.id),
                                    onEdit: () => _editTodo(todo),
                                    getPriorityColor: _getPriorityColor,
                                    getPriorityText: _getPriorityText,
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, FilterType filter) {
    final isActive = _currentFilter == filter;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return FilterChip(
      label: Text(label),
      selected: isActive,
      onSelected: (selected) {
        setState(() {
          _currentFilter = filter;
        });
      },
      selectedColor: Colors.purple.shade400,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: isActive
            ? Colors.white
            : (isDark ? Colors.white70 : Colors.black87),
        fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildEmptyState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String message;
    switch (_currentFilter) {
      case FilterType.active:
        message = 'No active todos!';
        break;
      case FilterType.completed:
        message = 'No completed todos!';
        break;
      case FilterType.overdue:
        message = 'No overdue todos!';
        break;
      case FilterType.all:
        message = _searchQuery.isNotEmpty
            ? 'No todos found'
            : 'No todos yet. Add one above!';
        break;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 80,
            color: Colors.grey.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 20),
          Text(
            message,
            style: TextStyle(
              fontSize: 18,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  void _showSettings() {
    showDialog(
      context: context,
      builder: (context) => SettingsDialog(
        onThemeChanged: (value) {
          toggleAppTheme(value);
        },
      ),
    );
  }
}

class _TodoItem extends StatelessWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final Color Function(TodoPriority) getPriorityColor;
  final String Function(TodoPriority) getPriorityText;

  const _TodoItem({
    required Key key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
    required this.getPriorityColor,
    required this.getPriorityText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isOverdue = todo.isOverdue;

    return Slidable(
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onEdit(),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'Edit',
          ),
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: isOverdue && !todo.completed
              ? Colors.red.shade50
              : isDark
                  ? Colors.grey.shade800
                  : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: isOverdue && !todo.completed
              ? Border.all(color: Colors.red.shade300, width: 1)
              : null,
        ),
        child: ListTile(
          leading: Checkbox(
            value: todo.completed,
            onChanged: (_) => onToggle(),
            activeColor: Colors.purple.shade400,
          ),
          title: Text(
            todo.text,
            style: TextStyle(
              decoration: todo.completed ? TextDecoration.lineThrough : null,
              color: todo.completed
                  ? Colors.grey.shade600
                  : isDark
                      ? Colors.white
                      : Colors.black87,
              fontWeight: todo.completed ? FontWeight.normal : FontWeight.w500,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (todo.category != null) ...[
                const SizedBox(height: 4),
                Chip(
                  label: Text(todo.category!),
                  backgroundColor:
                      isDark ? Colors.purple.shade900 : Colors.purple.shade100,
                  labelStyle: TextStyle(
                    color: isDark
                        ? Colors.purple.shade200
                        : Colors.purple.shade700,
                    fontSize: 12,
                  ),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
              if (todo.dueDate != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 14,
                      color: isOverdue && !todo.completed
                          ? Colors.red
                          : isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('MMM dd, yyyy • HH:mm').format(todo.dueDate!),
                      style: TextStyle(
                        fontSize: 12,
                        color: isOverdue && !todo.completed
                            ? Colors.red
                            : isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                        fontWeight: isOverdue && !todo.completed
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    if (isOverdue && !todo.completed) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'OVERDUE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              if (todo.priority != TodoPriority.none) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: getPriorityColor(todo.priority),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      getPriorityText(todo.priority),
                      style: TextStyle(
                        fontSize: 12,
                        color: getPriorityColor(todo.priority),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          trailing: todo.priority == TodoPriority.high && !todo.completed
              ? const Icon(
                  Icons.priority_high,
                  color: Colors.red,
                  size: 20,
                )
              : null,
        ),
      ),
    );
  }
}

class SettingsDialog extends StatefulWidget {
  final Function(bool) onThemeChanged;

  const SettingsDialog({super.key, required this.onThemeChanged});

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  bool _darkMode = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkMode = prefs.getBool('darkMode') ?? false;
    });
  }

  Future<void> _toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    setState(() {
      _darkMode = value;
    });
    widget.onThemeChanged(value);
    // Restart app to apply theme
    if (!mounted) return;
    Navigator.pop(context);
    // Note: In a real app, you'd use a state management solution
    // to update the theme without restarting
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Settings'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: _darkMode,
            onChanged: _toggleDarkMode,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
