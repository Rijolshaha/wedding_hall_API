import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/api_exception.dart';
import '../../../../data/models/wedding_hall.dart';
import '../../../../data/remote/services/halls_service.dart';
import 'admin_halls_state.dart';

class AdminHallsCubit extends Cubit<AdminHallsState> {
  AdminHallsCubit() : super(AdminHallsInitial());

  final HallsService _hallsService = HallsService();
  List<WeddingHall> _allHalls = [];
  String _searchQuery = '';

  Future<void> loadAllHalls() async {
    emit(AdminHallsLoading());
    try {
      debugPrint('🌐 Loading all halls (admin)...');

      // Get all halls from API (admin sees everything)
      final allHalls = await _hallsService.getAllHalls();
      debugPrint('📦 Received ${allHalls.length} halls from API');

      _allHalls = allHalls;
      debugPrint('✅ Loaded ${allHalls.length} halls');
      emit(AdminHallsLoaded(_filterHalls()));
    } on ApiException catch (e) {
      debugPrint('❌ API Exception: ${e.message}');
      emit(AdminHallsError(e.message));
    } catch (e) {
      debugPrint('❌ Exception: $e');
      emit(AdminHallsError('Xatolik: $e'));
    }
  }

  void search(String query) {
    _searchQuery = query.toLowerCase();
    emit(AdminHallsLoaded(_filterHalls()));
  }

  List<WeddingHall> _filterHalls() {
    if (_searchQuery.isEmpty) return _allHalls;
    return _allHalls.where((hall) {
      return hall.name.toLowerCase().contains(_searchQuery) ||
          hall.address.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  Future<void> createHall({
    required String name,
    required String description,
    required int capacity,
    required double pricePerSeat,
    required String address,
    String? phone,
    int? categoryId,
  }) async {
    emit(AdminHallOperationLoading());
    try {
      debugPrint('📤 Creating hall: $name');
      await _hallsService.createHall(
        name: name,
        description: description,
        capacity: capacity,
        pricePerSeat: pricePerSeat,
        address: address,
        phone: phone,
        categoryId: categoryId,
      );

      debugPrint('✅ Hall created successfully');
      emit(const AdminHallOperationSuccess(
          'To\'yxona muvaffaqiyatli qo\'shildi'));
      await loadAllHalls();
    } on ApiException catch (e) {
      debugPrint('❌ API Exception: ${e.message}');
      emit(AdminHallOperationError(e.message));
    } catch (e) {
      debugPrint('❌ Exception: $e');
      emit(AdminHallOperationError('Xatolik: $e'));
    }
  }

  Future<void> updateHall({
    required int hallId,
    required String name,
    required String description,
    required int capacity,
    required double pricePerSeat,
    required String address,
    String? phone,
    int? categoryId,
  }) async {
    emit(AdminHallOperationLoading());
    try {
      debugPrint('📤 Updating hall ID: $hallId');
      await _hallsService.updateHall(
        hallId: hallId,
        name: name,
        description: description,
        capacity: capacity,
        pricePerSeat: pricePerSeat,
        address: address,
        phone: phone,
        categoryId: categoryId,
      );

      debugPrint('✅ Hall updated successfully');
      emit(const AdminHallOperationSuccess(
          'To\'yxona muvaffaqiyatli yangilandi'));
      await loadAllHalls();
    } on ApiException catch (e) {
      debugPrint('❌ API Exception: ${e.message}');
      emit(AdminHallOperationError(e.message));
    } catch (e) {
      debugPrint('❌ Exception: $e');
      emit(AdminHallOperationError('Xatolik: $e'));
    }
  }

  Future<void> deleteHall(int hallId) async {
    emit(AdminHallOperationLoading());
    try {
      debugPrint('📤 Deleting hall ID: $hallId');
      await _hallsService.deleteHall(hallId);

      debugPrint('✅ Hall deleted successfully');
      emit(const AdminHallOperationSuccess(
          'To\'yxona muvaffaqiyatli o\'chirildi'));
      await loadAllHalls();
    } on ApiException catch (e) {
      debugPrint('❌ API Exception: ${e.message}');
      emit(AdminHallOperationError(e.message));
    } catch (e) {
      debugPrint('❌ Exception: $e');
      emit(AdminHallOperationError('Xatolik: $e'));
    }
  }
}
