import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/video_project.dart';
import 'package:intl/intl.dart';
import 'auth_provider.dart';

class VideoProvider with ChangeNotifier {
  final Box _projectBox = Hive.box('projects');
  AuthProvider? _authProvider;
  
  List<VideoProject> _projects = [];
  List<VideoProject> get projects => _projects;

  void updateAuth(AuthProvider auth) {
    _authProvider = auth;
    _loadProjects();
  }

  void _loadProjects() {
    if (_authProvider?.currentUser == null) {
      _projects = [];
      notifyListeners();
      return;
    }

    final String currentUsername = _authProvider!.currentUser!.username;
    final String role = _authProvider!.currentUser!.role;
    final allData = _projectBox.values.toList();
    
    _projects = allData
        .map((e) => VideoProject.fromMap(e))
        .where((p) => role == 'admin' || p.ownerId == currentUsername)
        .toList();

    // If no projects for this user, we could add mock data for the first time
    // but usually, we start empty. I'll start empty for real persistence.
    
    notifyListeners();
  }

  void addProject(VideoProject project) {
    _projects.add(project);
    _projectBox.put(project.id, project.toMap());
    notifyListeners();
  }

  void updateProject(String id, VideoProject newProject) {
    final index = _projects.indexWhere((p) => p.id == id);
    if (index != -1) {
      _projects[index] = newProject;
      _projectBox.put(id, newProject.toMap());
      notifyListeners();
    }
  }

  void deleteProject(String id) {
    _projects.removeWhere((p) => p.id == id);
    _projectBox.delete(id);
    notifyListeners();
  }

  Future<void> migrateOwnerId(String oldId, String newId) async {
    final allKeys = _projectBox.keys.toList();
    for (var key in allKeys) {
      final data = _projectBox.get(key);
      if (data != null && data['ownerId'] == oldId) {
        data['ownerId'] = newId;
        await _projectBox.put(key, data);
      }
    }
    _loadProjects();
  }

  int get totalAmount {
    return _projects.fold(0, (sum, item) => sum + item.totalPrice);
  }

  String get formattedTotalAmount {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(totalAmount);
  }
}
