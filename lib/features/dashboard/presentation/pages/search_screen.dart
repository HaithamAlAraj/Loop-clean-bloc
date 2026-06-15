import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';
import '../../../../core/common/cubit/stores_cubit.dart';
import '../../../../core/common/data/models/store_model.dart';
import '../../../../core/themes/color_palette.dart';
import '../../../../core/common/data/models/category_model.dart';
import '../state_management/dashboard_bloc.dart';
import '../widgets/search_widgets/category_chip.dart';
import '../widgets/search_widgets/store_search_field.dart';
import '../widgets/search_widgets/store_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged);
  }

  void _onScroll() {
    final state = context.read<DashboardBloc>().state;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!state.isLoadingMore && state.hasMore) {
        context.read<DashboardBloc>().add(LoadMoreShops());
      }
    }
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      final state = context.read<DashboardBloc>().state;
      final catId = state.selectedCategories.isNotEmpty
          ? state.selectedCategories.first.id
          : null;
      context.read<DashboardBloc>().add(
        FetchShops(
          categoryId: catId,
          searchTerm: _searchController.text.trim(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final blocState = context.watch<DashboardBloc>().state;
    final storesState = context.watch<StoresCubit>().state;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorPalette.primary,
        toolbarHeight: 1.h,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: EdgeInsets.all(3.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StoreSearchField(
              controller: _searchController,
              onClear: () {
                _searchController.clear();
              },
            ),
            SizedBox(height: 2.h),
            Builder(
              builder: (context) {
                final categories = blocState.categories;
                final orderedCategories = [
                  ...blocState.selectedCategories,
                  ...categories.where(
                    (c) => !blocState.selectedCategories.contains(c),
                  ),
                ];
                return SizedBox(
                  height: 7.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: orderedCategories.length,
                    separatorBuilder: (_, _) => SizedBox(width: 2.w),
                    itemBuilder: (context, index) {
                      final CategoryModel category = orderedCategories[index];
                      final bool isSelected = blocState.selectedCategories
                          .contains(category);
                      return CategoryChip(
                        isSelected: isSelected,
                        category: category,
                        onSelected: (_) => context.read<DashboardBloc>().add(
                          ToggleCategory(category),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            SizedBox(height: 2.h),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: _searchController,
                builder: (_, _, _) {
                  final filteredStores = (storesState is StoresLoaded
                      ? context.read<StoresCubit>().getFilteredStores(
                          _searchController.text.trim(),
                          selectedCategories: blocState.selectedCategories,
                        )
                      : <StoreModel>[]);

                  if (filteredStores.isEmpty && !blocState.isLoadingMore) {
                    return Center(
                      child: Text(
                        'No stores found',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    controller: _scrollController,
                    itemCount:
                        filteredStores.length + (blocState.hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      if (index == filteredStores.length) {
                        return Padding(
                          padding: EdgeInsets.all(2.h),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      return StoreTile(store: filteredStores[index]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
