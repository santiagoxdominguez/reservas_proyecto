import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/consultor_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/consultor_repository.dart';
import '../../routes/app_routes.dart';

class DashboardController extends GetxController {
  final ConsultorRepository _consultorRepository;
  DashboardController(this._consultorRepository);

  final searchController = TextEditingController();
  final scrollController = ScrollController();

  final consultants = <ConsultorModel>[].obs;
  final isLoading = true.obs;
  final isLoadingMore = false.obs;
  final searchQuery = ''.obs;

  int _currentPage = 1;
  bool _hasMorePages = false;

  @override
  void onInit() {
    super.onInit();

    debounce<String>(
      searchQuery,
      (_) => fetchConsultants(refresh: true),
      time: const Duration(milliseconds: 450),
    );

    scrollController.addListener(_onScroll);
    fetchConsultants(refresh: true);
  }

  void _onScroll() {
    if (scrollController.position.pixels >=
            scrollController.position.maxScrollExtent - 200 &&
        !isLoadingMore.value &&
        _hasMorePages) {
      loadMore();
    }
  }

  void onSearchChanged(String value) {
    searchQuery.value = value.trim();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  Future<void> fetchConsultants({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      isLoading.value = true;
    }

    final response = await _consultorRepository.getConsultants(
      page: _currentPage,
      search: searchQuery.value.isEmpty ? null : searchQuery.value,
    );

    if (response != null) {
      if (refresh) {
        consultants.assignAll(response.data);
      } else {
        consultants.addAll(response.data);
      }
      _hasMorePages = response.hasMorePages;
    } else if (refresh) {
      consultants.clear();
      _hasMorePages = false;
    }

    isLoading.value = false;
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !_hasMorePages) return;

    isLoadingMore.value = true;
    _currentPage++;
    await fetchConsultants(refresh: false);
    isLoadingMore.value = false;
  }

  Future<void> logout() async {
    await Get.find<AuthRepository>().logout();
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    searchController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}