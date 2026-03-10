import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../widgets/task_tile.dart';
import '../models/task.dart';
import 'add_edit_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final authProvider = context.read<AuthProvider>();
      if (authProvider.isLoggedIn) {
        authProvider.getIdToken().then((token) {
          if (token != null) {
            context.read<TaskProvider>().initialize(
              authProvider.user!.uid,
              token,
            );
          }
        });
      }
    }
  }

  Future<void> _refreshTasks() async {
    final authProvider = context.read<AuthProvider>();
    final token = await authProvider.getIdToken();
    if (token != null) {
      await context.read<TaskProvider>().fetchTasks();
    }
  }

  Future<void> _signOut() async {
    context.read<TaskProvider>().clearTasks();
    await context.read<AuthProvider>().signOut();
  }

  void _navigateToAddEdit(BuildContext context, {Task? task}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditTaskScreen(task: task)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final size = MediaQuery.of(context).size;
    final email = authProvider.user?.email ?? '';
    final firstName = email.split('@')[0];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: size.width > 600 ? size.width * 0.1 : 20,
                vertical: 20,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF6C63FF),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, $firstName 👋',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${taskProvider.pendingTasks.length} tasks remaining',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 14),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: _signOut,
                        icon: const Icon(Icons.logout, color: Colors.white),
                        tooltip: 'Sign Out',
                      ),
                    ],
                  ),
                  if (taskProvider.tasks.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${taskProvider.completedTasks.length}/${taskProvider.tasks.length} completed',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12),
                        ),
                        Text(
                          '${((taskProvider.completedTasks.length / taskProvider.tasks.length) * 100).toInt()}%',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: taskProvider.completedTasks.length /
                            taskProvider.tasks.length,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Task List
            Expanded(
              child: taskProvider.isLoading
                  ? const Center(
                  child: CircularProgressIndicator(
                      color: Color(0xFF6C63FF)))
                  : taskProvider.tasks.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                onRefresh: _refreshTasks,
                color: const Color(0xFF6C63FF),
                child: ListView(
                  padding: EdgeInsets.symmetric(
                    horizontal:
                    size.width > 600 ? size.width * 0.1 : 16,
                    vertical: 16,
                  ),
                  children: [
                    if (taskProvider.pendingTasks.isNotEmpty) ...[
                      _sectionHeader('Pending',
                          taskProvider.pendingTasks.length),
                      ...taskProvider.pendingTasks.map((task) =>
                          TaskTile(
                            task: task,
                            onToggle: () async {
                              final token =
                              await authProvider.getIdToken();
                              if (token != null) {
                                context
                                    .read<TaskProvider>()
                                    .toggleTaskCompletion(
                                    authProvider.user!.uid,
                                    token,
                                    task.id);
                              }
                            },
                            onEdit: () => _navigateToAddEdit(context,
                                task: task),
                            onDelete: () async {
                              final token =
                              await authProvider.getIdToken();
                              if (token != null) {
                                context.read<TaskProvider>().deleteTask(
                                    authProvider.user!.uid,
                                    token,
                                    task.id);
                              }
                            },
                          )),
                    ],
                    if (taskProvider.completedTasks.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _sectionHeader('Completed',
                          taskProvider.completedTasks.length),
                      ...taskProvider.completedTasks.map((task) =>
                          TaskTile(
                            task: task,
                            onToggle: () async {
                              final token =
                              await authProvider.getIdToken();
                              if (token != null) {
                                context
                                    .read<TaskProvider>()
                                    .toggleTaskCompletion(
                                    authProvider.user!.uid,
                                    token,
                                    task.id);
                              }
                            },
                            onEdit: () => _navigateToAddEdit(context,
                                task: task),
                            onDelete: () async {
                              final token =
                              await authProvider.getIdToken();
                              if (token != null) {
                                context.read<TaskProvider>().deleteTask(
                                    authProvider.user!.uid,
                                    token,
                                    task.id);
                              }
                            },
                          )),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddEdit(context),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }

  Widget _sectionHeader(String title, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Row(
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E))),
          const SizedBox(width: 8),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('$count',
                style: const TextStyle(
                    color: Color(0xFF6C63FF),
                    fontSize: 12,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.task_alt, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('No tasks yet!',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade500)),
          const SizedBox(height: 8),
          Text('Tap the button below to add your first task',
              style: TextStyle(color: Colors.grey.shade400)),
        ],
      ),
    );
  }
}