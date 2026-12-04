import 'package:flutter/foundation.dart';

import '../../../domain/models/dashboard_state.dart';
import '../../../domain/services/kassewa_service.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({required KasSewaService service}) : _service = service;

  final KasSewaService _service;

  DashboardState? _state;
  DashboardState? get state => _state;

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  Future<void> muat() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _state = await _service.lihatDashboard();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
