import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:razin_commerce_seller_flutter/config/app_constants.dart';
import 'package:razin_commerce_seller_flutter/utils/api_client.dart';
import 'package:razin_commerce_seller_flutter/utils/global_function.dart';

abstract class ProductServiceBase {
  Future<Response> getProductsMetaData();
  Future<Response> getSubCategories({required int categoryId});
  Future<Response> addProduct({required Map<String, dynamic> data});
  Future<Response> getProducts({required int? page, required int? limit});
  Future<Response> getProductDetails({required int productId});
  Future<Response> updateProduct({
    required int productId,
    required Map<String, dynamic> data,
  });
  Future<Response> toggleActiveStatus({required int productId});
  Future<int?> fetchFirstAvailableCategoryId();
}

class ProductService implements ProductServiceBase {
  ProductService({required this.ref});
  final Ref ref;

  @override
  Future<Response> getProductsMetaData() async {
    return await ref.read(apiClientProvider).get(AppConstants.productMetaData);
  }

  @override
  Future<Response> getSubCategories({required int categoryId}) async {
    return ref
        .read(apiClientProvider)
        .get(AppConstants.subCategories, query: {'category_id': categoryId});
  }

  int? _extractFirstCategoryIdFromList(dynamic rawList) {
    if (rawList is! List) return null;
    for (final item in rawList) {
      if (item is Map) {
        final rawId = item['id'];
        final parsed =
            rawId is int
                ? rawId
                : (rawId is num
                    ? rawId.toInt()
                    : int.tryParse('${rawId ?? ''}'));
        if (parsed != null && parsed > 0) {
          return parsed;
        }
      }
    }
    return null;
  }

  @override
  Future<int?> fetchFirstAvailableCategoryId() async {
    // 1. Try seller product create-data endpoint
    try {
      final res = await ref
          .read(apiClientProvider)
          .get(AppConstants.productMetaData);
      final data = res.data?['data'];
      if (data is Map) {
        final id = _extractFirstCategoryIdFromList(
          data['categories'] ?? data['category'],
        );
        if (id != null) return id;
      }
    } catch (e) {
      debugPrint('Seller create-data category lookup skipped: $e');
    }

    // 2. Fallback to public /categories endpoint
    try {
      final res = await ref
          .read(apiClientProvider)
          .get(AppConstants.publicCategories);
      final data = res.data?['data'];
      if (data is Map) {
        final id = _extractFirstCategoryIdFromList(data['categories']);
        if (id != null) return id;
      } else if (data is List) {
        final id = _extractFirstCategoryIdFromList(data);
        if (id != null) return id;
      }
    } catch (e) {
      debugPrint('Public categories lookup skipped: $e');
    }

    return null;
  }

  Future<String?> _tryUploadViaFileManager(File file) async {
    try {
      final compressed = await GlobalFunction.compressedImage(file) ?? file;
      final uploadForm = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          compressed.path,
          filename: 'thumbnail.jpg',
        ),
      });
      final res = await ref
          .read(apiClientProvider)
          .post(AppConstants.fileManagerUpload, data: uploadForm);
      if (res.statusCode == 200) {
        final path = res.data?['data']?['path']?.toString().trim();
        if (path != null && path.isNotEmpty) {
          return path;
        }
      }
    } catch (e) {
      debugPrint('FileManager upload fallback to direct multipart: $e');
    }
    return null;
  }

  Future<FormData> _buildProductFormData({
    required Map<String, dynamic> data,
  }) async {
    final payload = Map<String, dynamic>.from(data);
    final XFile? pickedImage = payload.remove('thumbnail_image') as XFile?;
    final String? existingThumbnailUrl =
        payload.remove('existing_thumbnail_url')?.toString();
    payload.remove('thumbnails_images');

    final dynamic rawCategories = payload.remove('categories');

    dynamic thumbnailField;
    if (pickedImage != null) {
      final file = File(pickedImage.path);
      final uploadedPath = await _tryUploadViaFileManager(file);
      if (uploadedPath != null) {
        thumbnailField = uploadedPath;
      } else {
        final compressed = await GlobalFunction.compressedImage(file) ?? file;
        thumbnailField = await MultipartFile.fromFile(
          compressed.path,
          filename: 'thumbnail.jpg',
        );
      }
    } else if (existingThumbnailUrl != null &&
        existingThumbnailUrl.trim().isNotEmpty) {
      final cleanedPath = _extractRelativeStoragePath(existingThumbnailUrl);
      if (cleanedPath != null && cleanedPath.length <= 255) {
        thumbnailField = cleanedPath;
      }
    }

    final formMap = <String, dynamic>{
      if (thumbnailField != null) 'thumbnail': thumbnailField,
      ...payload,
    };

    final formData = FormData.fromMap(formMap);

    // Ensure categories[] array is populated as required by ProductRequest
    if (rawCategories is List && rawCategories.isNotEmpty) {
      for (int i = 0; i < rawCategories.length; i++) {
        formData.fields.add(
          MapEntry('categories[$i]', rawCategories[i].toString()),
        );
      }
    } else if (payload['category'] != null) {
      formData.fields.add(
        MapEntry('categories[0]', payload['category'].toString()),
      );
    }

    return formData;
  }

  String? _extractRelativeStoragePath(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty || trimmed.contains('/default/default.jpg')) {
      return null;
    }
    final idx = trimmed.indexOf('/storage/');
    if (idx >= 0) {
      return trimmed.substring(idx + '/storage/'.length);
    }
    if (!trimmed.startsWith('http')) {
      return trimmed;
    }
    return null;
  }

  @override
  Future<Response> addProduct({required Map<String, dynamic> data}) async {
    final formData = await _buildProductFormData(data: data);
    return ref
        .read(apiClientProvider)
        .post(AppConstants.addProduct, data: formData);
  }

  @override
  Future<Response> getProducts({
    required int? page,
    required int? limit,
  }) async {
    return await ref.read(apiClientProvider).get(
      AppConstants.getProducts,
      query: {'page': page, 'per_page': limit},
    );
  }

  @override
  Future<Response> getProductDetails({required int productId}) async {
    return await ref
        .read(apiClientProvider)
        .get('${AppConstants.getProductDetails}/$productId/show');
  }

  @override
  Future<Response> updateProduct({
    required int productId,
    required Map<String, dynamic> data,
  }) async {
    final formData = await _buildProductFormData(data: data);
    return await ref
        .read(apiClientProvider)
        .post('${AppConstants.updateProduct}/$productId/update', data: formData);
  }

  @override
  Future<Response> toggleActiveStatus({required int productId}) async {
    return await ref
        .read(apiClientProvider)
        .post('${AppConstants.toggleActiveStatus}/$productId');
  }

  Future<Response> exportProducts() async {
    return await ref.read(apiClientProvider).get(
      AppConstants.exportProducts,
      options: Options(
        responseType: ResponseType.bytes,
        headers: {'Accept': '*/*'},
      ),
    );
  }

  Future<Response> downloadTemplate() async {
    return await ref.read(apiClientProvider).get(
      AppConstants.productTemplate,
      options: Options(
        responseType: ResponseType.bytes,
        headers: {'Accept': '*/*'},
      ),
    );
  }

  Future<Response> importProducts({required String filePath}) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        filePath,
        filename: filePath.split('/').last,
      ),
    });
    return await ref
        .read(apiClientProvider)
        .post(AppConstants.importProducts, data: formData);
  }
}
