import 'dart:convert';

import 'package:nipaplay/constants/settings_keys.dart';
import 'package:nipaplay/utils/settings_storage.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

class SettingsController {
  final _router = Router();

  SettingsController() {
    _router.get('/', _getSettings);
  }

  Future<Response> _getSettings(Request request) async {
    final themeMode =
        await SettingsStorage.loadString('themeMode', defaultValue: 'system');
    final labsNextPlusPlus = await SettingsStorage.loadBool(
      SettingsKeys.labsEnableNextPlusPlusEngine,
      defaultValue: true,
    );
    return Response.ok(
      jsonEncode({
        'themeMode': themeMode,
        'labsEnableNextPlusPlusEngine': labsNextPlusPlus,
      }),
      headers: const {'content-type': 'application/json; charset=utf-8'},
    );
  }

  Router get router => _router;
}
