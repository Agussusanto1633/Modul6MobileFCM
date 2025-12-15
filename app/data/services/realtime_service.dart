import 'package:flutter/foundation.dart';
import 'package:flutter_supabase/app/modules/todo/controllers/todo_controller.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/todo_model.dart';
import '../providers/todo_provider.dart';
import '../services/local_storage_service.dart';
import 'notification_handler.dart';

class RealtimeService extends GetxService {
  late final SupabaseClient _client;
  final NotificationHandler _notificationHandler = Get.find();
  final TodoProvider _todoProvider = Get.find();

  RealtimeChannel? _todoChannel;

  @override
  void onInit() {
    super.onInit();
    _client = Supabase.instance.client;
  }

  void startRealtimeSubscription() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      if (kDebugMode)
        print('User not authenticated, skipping realtime subscription');
      return;
    }

    // Cancel existing subscription if any
    _todoChannel?.unsubscribe();

    // Create new realtime subscription
    _todoChannel = _client.channel('todos_changes_$userId');

    _todoChannel!
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'todos',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) async {
            await _handleRealtimeEvent(payload);
          },
        )
        .subscribe();

    if (kDebugMode) print('Realtime subscription started for user: $userId');
  }

  void stopRealtimeSubscription() {
    _todoChannel?.unsubscribe();
    _todoChannel = null;
    if (kDebugMode) print('Realtime subscription stopped');
  }

  Future<void> _handleRealtimeEvent(PostgresChangePayload payload) async {
    try {
      final eventType = payload.eventType;
      final newRecord = payload.newRecord;
      final oldRecord = payload.oldRecord;

      String title = '';
      String body = '';

      // Get todo data based on event type
      final todoTitle = newRecord?['title'] ?? oldRecord?['title'] ?? 'Todo';

      switch (eventType) {
        case PostgresChangeEvent.insert:
          title = 'Todo Baru Ditambahkan';
          body = '"$todoTitle" telah dibuat';

          // Sync new todo to local storage
          if (newRecord != null) {
            await _syncTodoToLocalStorage(newRecord);
          }
          break;

        case PostgresChangeEvent.update:
          title = 'Todo Diupdate';
          body = '"$todoTitle" telah diupdate';

          // Sync updated todo to local storage
          if (newRecord != null) {
            await _syncTodoToLocalStorage(newRecord);
          }
          break;

        case PostgresChangeEvent.delete:
          title = 'Todo Dihapus';
          body = '"$todoTitle" telah dihapus';

          // Remove from local storage
          if (oldRecord != null && oldRecord['id'] != null) {
            final localBox = Get.find<LocalStorageService>().todoBox;
            await localBox.delete(oldRecord['id']);

            // Refresh todo list if needed
            try {
              final todoController = Get.find<TodoController>();
              await todoController.loadTodos();
            } catch (_) {}
          }
          break;

        default:
          // Handle PostgresChangeEvent.all or any other events
          if (kDebugMode) print('Unhandled event type: $eventType');
          return;
      }

      // Show notification
      await _notificationHandler.showNotification(title: title, body: body);

      if (kDebugMode) print('Realtime notification: $title - $body');
    } catch (e) {
      if (kDebugMode) print('Error handling realtime event: $e');
    }
  }

  Future<void> _syncTodoToLocalStorage(Map<String, dynamic> todoData) async {
    try {
      final localBox = Get.find<LocalStorageService>().todoBox;

      final todo = TodoModel(
        id: todoData['id'],
        title: todoData['title'] ?? '',
        description: todoData['description'] ?? '',
        isCompleted: todoData['is_completed'] ?? false,
        createdAt: DateTime.parse(todoData['created_at']),
        dueDate: todoData['due_date'] != null
            ? DateTime.parse(todoData['due_date'])
            : null,
        hasReminder: todoData['has_reminder'] ?? false,
      );

      await localBox.put(todo.id, todo);

      // Refresh todo list if needed
      try {
        final todoController = Get.find<TodoController>();
        await todoController.loadTodos();
      } catch (_) {}
    } catch (e) {
      if (kDebugMode) print('Error syncing todo to local storage: $e');
    }
  }
}
