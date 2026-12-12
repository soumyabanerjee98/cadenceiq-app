import 'package:cadenceiq/core/constants/api_url.dart';
import 'package:cadenceiq/core/network/dio.dart';
import 'package:dio/dio.dart';

class CreditsRepository {
  final DioClient dio = DioClient();

  Future<ApiResponse> listPacks() async {
    try {
      final res = await dio.get(ApiUrl.creditsPacks);
      return ApiResponse(statusCode: res.statusCode, response: res.data);
    } on DioException catch (dioErr) {
      return dio.toApiResponse(dioErr);
    }
  }

  Future<ApiResponse> getBalance() async {
    try {
      final res = await dio.get(ApiUrl.creditsBalance);
      return ApiResponse(statusCode: res.statusCode, response: res.data);
    } on DioException catch (dioErr) {
      return dio.toApiResponse(dioErr);
    }
  }

  Future<ApiResponse> listPurchases({
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final res = await dio.get(
        ApiUrl.creditsPurchases,
        query: {'page': page.toString(), 'perPage': perPage.toString()},
      );
      return ApiResponse(statusCode: res.statusCode, response: res.data);
    } on DioException catch (dioErr) {
      return dio.toApiResponse(dioErr);
    }
  }

  Future<ApiResponse> startCheckout({required String packId}) async {
    try {
      final res = await dio.post(
        ApiUrl.creditsCheckout,
        data: {'packId': packId},
      );
      return ApiResponse(statusCode: res.statusCode, response: res.data);
    } on DioException catch (dioErr) {
      return dio.toApiResponse(dioErr);
    }
  }

  Future<ApiResponse> verifyPayment({
    required String purchaseId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      final res = await dio.post(
        ApiUrl.creditsVerify,
        data: {
          'purchaseId': purchaseId,
          'razorpayOrderId': razorpayOrderId,
          'razorpayPaymentId': razorpayPaymentId,
          'razorpaySignature': razorpaySignature,
        },
      );
      return ApiResponse(statusCode: res.statusCode, response: res.data);
    } on DioException catch (dioErr) {
      return dio.toApiResponse(dioErr);
    }
  }
}