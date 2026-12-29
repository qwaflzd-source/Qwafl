import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razin_commerce_seller_flutter/features/product/models/product.dart';
import 'package:razin_commerce_seller_flutter/features/product/models/product_details.dart';
import 'package:razin_commerce_seller_flutter/features/product/models/product_metadata.dart';
import 'package:razin_commerce_seller_flutter/features/product/providers/product_repo_providers.dart';

class ProductMetaDataNotifier
    extends StateNotifier<AsyncValue<ProductMetadata>> {
  final Ref ref;
  ProductMetaDataNotifier(this.ref) : super(const AsyncValue.loading()) {
    getProductsMetaData();
  }

  Future<void> getProductsMetaData() async {
    try {
      state = const AsyncValue.loading();
      final response = await ref
          .read(productMetaDataRepoProvider)
          .getProductsMetaData();
      state = AsyncValue.data(response);
    } catch (error, stackTrace) {
      debugPrint('Metadata silent fallback: $error\n$stackTrace');
      // Never propagate DioException to UI; fall back safely to empty metadata
      state = AsyncValue.data(ProductMetadata.empty());
    }
  }
}

class SubCategoriesNotifier
    extends StateNotifier<AsyncValue<List<SubCategory>>> {
  final Ref ref;
  SubCategoriesNotifier(this.ref) : super(const AsyncValue.data([]));

  Future<void> getSubCategories({required int categoryId}) async {
    try {
      state = const AsyncValue.loading();
      final response = await ref
          .read(productMetaDataRepoProvider)
          .getSubCategories(categoryId: categoryId);
      state = AsyncValue.data(response);
    } catch (error) {
      state = const AsyncValue.data([]);
    }
  }
}

class AddProductNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref ref;
  AddProductNotifier(this.ref) : super(const AsyncValue.data(null));

  Future<List<dynamic>> addProduct({required Map<String, dynamic> data}) async {
    try {
      state = const AsyncValue.loading();
      final response = await ref
          .read(productMetaDataRepoProvider)
          .addProduct(data: data);
      state = const AsyncValue.data(null);
      final success =
          response.statusCode == 200 || response.statusCode == 201;
      final message = (response.data?['message'] ?? '').toString();
      Product? createdProduct;
      final rawProduct = response.data?['data']?['product'];
      if (success && rawProduct is Map) {
        createdProduct = Product.fromMap(
          Map<String, dynamic>.from(rawProduct),
        );
      }
      return [success, message, createdProduct];
    } catch (error) {
      state = const AsyncValue.data(null);
      return [false, error.toString(), null];
    }
  }
}

class ProductsNotifier extends StateNotifier<AsyncValue<List<Product>>> {
  final Ref ref;
  bool _hasMore = true;
  bool _isFetchingMore = false;

  ProductsNotifier(this.ref) : super(const AsyncValue.loading());

  bool get hasMore => _hasMore;
  bool get isFetchingMore => _isFetchingMore;

  void prependOrUpdateProduct(Product product) {
    final current = state.valueOrNull ?? <Product>[];
    final existingIdx = current.indexWhere((p) => p.id == product.id);
    if (existingIdx >= 0) {
      final updated = List<Product>.from(current);
      updated[existingIdx] = product;
      state = AsyncValue.data(updated);
    } else {
      state = AsyncValue.data([product, ...current]);
    }
  }

  Future<List<Product>> getProducts({
    required int? page,
    required int? limit,
    bool showLoadingOnRefresh = false,
  }) async {
    final effectivePage = page ?? 1;
    final effectiveLimit = limit ?? 20;
    if (effectivePage > 1) {
      if (_isFetchingMore || !_hasMore) {
        return state.valueOrNull ?? const <Product>[];
      }
      _isFetchingMore = true;
    } else if (showLoadingOnRefresh && state.valueOrNull == null) {
      state = const AsyncValue.loading();
    }

    try {
      final response = await ref
          .read(productMetaDataRepoProvider)
          .getProducts(page: effectivePage, limit: effectiveLimit);
      _hasMore = response.length >= effectiveLimit;
      if (effectivePage > 1 && state.valueOrNull != null) {
        final existingIds = state.valueOrNull!.map((p) => p.id).toSet();
        final merged = [
          ...state.valueOrNull!,
          ...response.where((p) => !existingIds.contains(p.id)),
        ];
        state = AsyncValue.data(merged);
        return merged;
      } else {
        state = AsyncValue.data(response);
        return response;
      }
    } catch (error) {
      if (effectivePage == 1 && state.valueOrNull == null) {
        state = AsyncError(error, StackTrace.current);
      }
      return state.valueOrNull ?? const <Product>[];
    } finally {
      _isFetchingMore = false;
    }
  }
}

class ProductDetailsNotifier extends StateNotifier<AsyncValue<ProductDetails>> {
  final Ref ref;

  ProductDetailsNotifier(this.ref) : super(const AsyncValue.loading());

  Future<bool> getProductDetails({required int productId}) async {
    try {
      state = const AsyncValue.loading();
      if (!mounted) return false;
      final response = await ref
          .read(productMetaDataRepoProvider)
          .getProductDetails(productId: productId);
      state = AsyncValue.data(response);
      return true;
    } catch (error, stackTrace) {
      debugPrint(stackTrace.toString());
      state = AsyncError(error, StackTrace.current);
      return false;
    }
  }
}

class UpdateProductNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  UpdateProductNotifier(this.ref) : super(const AsyncValue.data(null));

  Future<List<dynamic>> updateProduct({
    required int productId,
    required Map<String, dynamic> data,
  }) async {
    try {
      state = const AsyncValue.loading();
      final response = await ref
          .read(productMetaDataRepoProvider)
          .updateProduct(productId: productId, data: data);
      state = const AsyncValue.data(null);
      final success =
          response.statusCode == 200 || response.statusCode == 201;
      final message = (response.data?['message'] ?? '').toString();
      Product? updatedProduct;
      final rawProduct = response.data?['data']?['product'];
      if (success && rawProduct is Map) {
        updatedProduct = Product.fromMap(
          Map<String, dynamic>.from(rawProduct),
        );
      }
      return [success, message, updatedProduct];
    } catch (error) {
      state = const AsyncValue.data(null);
      return [false, error.toString(), null];
    }
  }
}

class ToggleProductStatusNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  ToggleProductStatusNotifier(this.ref) : super(const AsyncValue.data(null));

  Future<List<dynamic>> toggleProductStatus({required int productId}) async {
    try {
      state = const AsyncValue.loading();
      final response = await ref
          .read(productMetaDataRepoProvider)
          .toggleActiveStatus(productId: productId);
      state = const AsyncValue.data(null);

      final success =
          response.statusCode == 200 || response.statusCode == 201;
      final message = (response.data?['message'] ?? '').toString();
      Product? updatedProduct;
      final rawProduct = response.data?['data']?['product'];
      if (success && rawProduct is Map) {
        updatedProduct = Product.fromMap(
          Map<String, dynamic>.from(rawProduct),
        );
      }
      return [success, message, updatedProduct];
    } catch (error) {
      state = const AsyncValue.data(null);
      return [false, error.toString(), null];
    }
  }
}
