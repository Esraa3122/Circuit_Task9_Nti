import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/feature/home/cubit/home_state.dart';
import 'package:e_commerce_elect/src/feature/home/data/data_home.dart';
import 'package:e_commerce_elect/src/feature/home/model/home_model.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this.repository) : super(HomeState(phase: CatalogPhase.loading));
  final DataHome repository;
  int _request = 0;

  Future<void> load() async {
    final request = ++_request;
    emit(HomeState(phase: CatalogPhase.loading));
    try {
      final data = await repository.load();
      if (isClosed || request != _request) return;
      emit(
        HomeState(
          phase: CatalogPhase.ready,
          products: List.unmodifiable(featuredOrder(data.products)),
          offline: data.offline,
        ),
      );
    } catch (_) {
      if (!isClosed && request == _request) {
        emit(HomeState(phase: CatalogPhase.failed));
      }
    }
  }

  void search(String value) => emit(state.refine(query: value));

  void category(String value) => emit(state.refine(category: value));

  void sort(CatalogSort value) => emit(state.refine(sort: value));
}
