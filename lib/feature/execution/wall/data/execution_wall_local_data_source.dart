import '../../../../config/local_storage/app_local_prefs.dart';
import '../../../../core/error/exceptions.dart';

abstract class ExecutionWallLocalDataSource {
  Map<String, dynamic> getWallById(String id);
  Map<String, dynamic> getPanelById(String id);
  Future<void> updateWall({
    required String id,
    required Map<String, dynamic> wall,
  });
  Future<void> updatePanel({
    required String id,
    required Map<String, dynamic> panel,
  });
  List<Map<String, dynamic>> getPanelByPanelIds(List<String> ids);
}

class ExecutionWallLocalDataSourceImpl implements ExecutionWallLocalDataSource {
  final AppLocalPrefs wallDBPref, panelDBPref;
  ExecutionWallLocalDataSourceImpl({
    required this.wallDBPref,
    required this.panelDBPref,
  });
  @override
  Map<String, dynamic> getWallById(String id) {
    final Map<String, dynamic>? wall = wallDBPref.read(id);
    if (wall != null) {
      return wall;
    } else {
      throw LocalDBException('The wall with ID: $id could not be found.');
    }
  }

  @override
  Future<void> updateWall({
    required String id,
    required Map<String, dynamic> wall,
  }) async {
    Map<String, dynamic> data = wallDBPref.read(id) ?? {};
    data.addAll(wall);
    await wallDBPref.createOrUpdate(id, data);
  }

  @override
  Future<void> updatePanel({
    required String id,
    required Map<String, dynamic> panel,
  }) async {
    Map<String, dynamic> data = panelDBPref.read(id) ?? {};
    data.addAll(panel);
    await panelDBPref.createOrUpdate(id, data);
  }

  @override
  List<Map<String, dynamic>> getPanelByPanelIds(List<String> ids) {
    List<Map<String, dynamic>> allObjects = [];
    for (String id in ids) {
      final Map<String, dynamic> object = panelDBPref.read(id) ?? {};
      allObjects.add(object);
    }
    return allObjects;
  }

  @override
  Map<String, dynamic> getPanelById(String id) {
    final Map<String, dynamic>? panel = panelDBPref.read(id);
    if (panel != null) {
      return panel;
    } else {
      throw LocalDBException('The panel with ID: $id could not be found.');
    }
  }
}
