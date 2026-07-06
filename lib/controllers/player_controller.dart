import 'dart:convert';

import 'package:nipaplay/services/player_remote_control_bridge.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

class PlayerController {
  final _router = Router();

  PlayerController() {
    _router.get('/status', _getStatus);
  }

  Future<Response> _getStatus(Request request) async {
    final payload = await PlayerRemoteControlBridge.instance.buildPayload();
    final snapshot = payload['snapshot'];
    return Response.ok(
      jsonEncode(snapshot is Map ? snapshot : <String, dynamic>{}),
      headers: const {'content-type': 'application/json; charset=utf-8'},
    );
  }

  Router get router => _router;
}
