import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/road_project.dart';

class ProjectStore {
  static const _key = 'topopav_projects_v1';

  Future<List<RoadProject>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.trim().isEmpty) return [];
    final data = jsonDecode(raw) as List<dynamic>;
    return data.map((e) => RoadProject.fromMap(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> saveAll(List<RoadProject> projects) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(projects.map((e) => e.toMap()).toList()));
  }

  Future<void> upsert(RoadProject project) async {
    final list = await load();
    final idx = list.indexWhere((e) => e.id == project.id);
    if (idx >= 0) {
      list[idx] = project;
    } else {
      list.add(project);
    }
    await saveAll(list);
  }

  Future<void> delete(String id) async {
    final list = await load();
    list.removeWhere((e) => e.id == id);
    await saveAll(list);
  }
}
