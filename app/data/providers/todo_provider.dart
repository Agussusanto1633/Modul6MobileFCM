import 'package:get/get.dart';
import 'package:hive/hive.dart';

import '../models/todo_model.dart';
import '../services/local_storage_service.dart';
import '../services/supabase_service.dart';

class TodoProvider extends GetxService {
  final LocalStorageService _localStorage = Get.find();
  final SupabaseService _supabase = Get.find();

  Box<TodoModel> get _box => _localStorage.todoBox;

  List<TodoModel> getTodos() {
    return _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> addTodo(TodoModel todo) async {
    await _box.put(todo.id, todo);
    // Sync dengan Supabase
    await _syncTodoWithSupabase(todo, 'create');
  }

  Future<void> updateTodo(TodoModel todo) async {
    await _box.put(todo.id, todo);
    // Sync dengan Supabase
    await _syncTodoWithSupabase(todo, 'update');
  }

  Future<void> deleteTodo(int id) async {
    final todo = _box.get(id);
    await _box.delete(id);
    // Sync dengan Supabase
    if (todo != null) {
      await _syncTodoWithSupabase(todo, 'delete');
    }
  }

  int generateId() {
    final keys = _box.keys.whereType<int>();
    if (keys.isEmpty) {
      return 1;
    }

    final maxKey = keys.reduce(
      (value, element) => value > element ? value : element,
    );
    if (maxKey >= 0xFFFFFFFF) {
      throw HiveError('Maximum number of todos reached');
    }

    return maxKey + 1;
  }

  Future<void> clear() async {
    await _box.clear();
  }

  // Sync todo dengan Supabase
  Future<void> _syncTodoWithSupabase(TodoModel todo, String action) async {
    try {
      final userId = _supabase.client.auth.currentUser?.id;
      if (userId == null) {
        print('User not logged in, skipping Supabase sync');
        return;
      }

      final todoData = {
        'id': todo.id,
        'title': todo.title,
        'description': todo.description,
        'is_completed': todo.isCompleted,
        'created_at': todo.createdAt.toIso8601String(),
        'due_date': todo.dueDate?.toIso8601String(),
        'user_id': userId,
        'has_reminder': todo.hasReminder,
      };

      switch (action) {
        case 'create':
          await _supabase.client.from('todos').insert(todoData);
          print('Todo synced to Supabase (create)');
          break;
        case 'update':
          await _supabase.client
              .from('todos')
              .update(todoData)
              .eq('id', todo.id)
              .eq('user_id', userId);
          print('Todo synced to Supabase (update)');
          break;
        case 'delete':
          await _supabase.client
              .from('todos')
              .delete()
              .eq('id', todo.id)
              .eq('user_id', userId);
          print('Todo synced to Supabase (delete)');
          break;
      }
    } catch (e) {
      print('Error syncing todo with Supabase: $e');
      // Jangan throw error agar local storage tetap berfungsi
    }
  }

  // Load todos dari Supabase untuk initial sync
  Future<void> syncFromSupabase() async {
    try {
      final userId = _supabase.client.auth.currentUser?.id;
      if (userId == null) return;

      final response = await _supabase.client
          .from('todos')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      if (response != null) {
        for (final item in response) {
          final todo = TodoModel(
            id: item['id'],
            title: item['title'] ?? '',
            description: item['description'] ?? '',
            isCompleted: item['is_completed'] ?? false,
            createdAt: DateTime.parse(item['created_at']),
            dueDate: item['due_date'] != null
                ? DateTime.parse(item['due_date'])
                : null,
            hasReminder: item['has_reminder'] ?? false,
          );

          // Cek apakah sudah ada di local storage
          if (!_box.containsKey(todo.id)) {
            await _box.put(todo.id, todo);
          }
        }
        print('Synced ${response.length} todos from Supabase');
      }
    } catch (e) {
      print('Error syncing from Supabase: $e');
    }
  }
}
