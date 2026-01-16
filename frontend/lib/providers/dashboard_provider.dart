import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/dashboard_data.dart';
import '../services/api_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final dashboardDataProvider = FutureProvider<DashboardData>((ref) async {
  final apiService = ref.read(apiServiceProvider);
  return apiService.getDashboardData();
});

final dashboardStreamProvider = StreamProvider<DashboardData>((ref) async* {
  final apiService = ref.read(apiServiceProvider);
  
  while (true) {
    try {
      final data = await apiService.getDashboardData();
      yield data;
      await Future.delayed(const Duration(seconds: 2)); // Update every 2 seconds
    } catch (e) {
      // Handle error - could emit error state or retry
      await Future.delayed(const Duration(seconds: 5));
    }
  }
});
