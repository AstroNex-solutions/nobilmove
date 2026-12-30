import 'dart:convert';
import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:nobilmove_customer/core/services/local_storage.dart';
import 'status_request.dart';

class Crud {
  Future<Either<StatusRequest, Map>> postData(String linkurl, Map data) async {
    try {
      var response = await http.post(
        Uri.parse(linkurl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        Map responsebody = jsonDecode(response.body);
        return Right(responsebody);
      } else {
        return const Left(StatusRequest.serverfailure);
      }
    } catch (e) {
      return const Left(StatusRequest.offlinefailure);
    }
  }

Future<Either<StatusRequest, Map>> getData(String linkurl) async {
  try {
    // 1. إعداد الـ headers الأساسية
    Map<String, String> headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };

    String? token = LocalStorage.getToken(); 

    // 3. إذا كان التوكن موجوداً، قم بإضافته إلى الـ headers
    if (token != null && token.isNotEmpty) {
      headers["Authorization"] = "Bearer $token";
    }

    // 4. إرسال الطلب مع الـ headers المحدثة
    var response = await http.get(
      Uri.parse(linkurl),
      headers: headers,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      Map responsebody = jsonDecode(response.body);
      return Right(responsebody);
    } else {
      return const Left(StatusRequest.serverfailure);
    }
  } catch (_) {
    return const Left(StatusRequest.offlinefailure);
  }
}

  Future<Either<StatusRequest, Map>> deleteData(String linkurl) async {
    try {
      var response = await http.delete(
        Uri.parse(linkurl),
        headers: {"Content-Type": "application/json"},
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        Map responsebody = jsonDecode(response.body);
        return Right(responsebody);
      } else {
        return const Left(StatusRequest.serverfailure);
      }
    } catch (_) {
      return const Left(StatusRequest.offlinefailure);
    }
  }

  /// يستخدم لأي endpoint بيستقبل multipart/form-data (زي رفع صورة/صور مع بيانات نصية).
  /// بيرجّع Left(String) برسالة الخطأ (من الـ backend لو موجودة، أو رسالة عامة)
  /// عشان تقدر تعرضها للمستخدم زي "رقم الجوال مسجل بالفعل".
  /// [token] اختياري: لو الإندبوينت محمي بـ auth middleware (زي إنشاء الطلبات).
  Future<Either<String, Map>> postMultipartData({
    required String linkurl,
    required Map<String, String> fields,
    List<File>? files,
    String fileFieldName = "imageProfile",
    String? token,
  }) async {
    try {
      var request = http.MultipartRequest("POST", Uri.parse(linkurl));
      request.fields.addAll(fields);

      if (token != null) {
        request.headers["Authorization"] = "Bearer $token";
      }

      if (files != null) {
        for (final file in files) {
          request.files.add(await http.MultipartFile.fromPath(fileFieldName, file.path));
        }
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      Map responseBody = {};
      try {
        responseBody = jsonDecode(response.body);
      } catch (_) {
        // ignore, will fall back to a generic message below
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Right(responseBody);
      } else {
        final message = responseBody['message']?.toString() ?? "حدث خطأ أثناء تنفيذ الطلب، حاول مرة أخرى";
        return Left(message);
      }
    } catch (_) {
      return const Left("تعذر الاتصال بالسيرفر، تأكد من اتصالك بالإنترنت وحاول مرة أخرى");
    }
  }

  /// نفس postData بس بترفق Authorization header، مستخدمة للإندبوينتس المحمية
  /// اللي بتقرا req.user من الـ auth middleware (زي إنشاء طلب أثاث أو سحب سيارات).
  Future<Either<String, Map>> postDataWithAuth({
    required String linkurl,
    required Map data,
    required String token,
  }) async {
    try {
      var response = await http.post(
        Uri.parse(linkurl),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(data),
      );

      Map responseBody = {};
      try {
        responseBody = jsonDecode(response.body);
      } catch (_) {
        // ignore, will fall back to a generic message below
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Right(responseBody);
      } else {
        final message = responseBody['message']?.toString() ?? "تعذر إنشاء الطلب، حاول مرة أخرى";
        return Left(message);
      }
    } catch (_) {
      return const Left("تعذر الاتصال بالسيرفر، تأكد من اتصالك بالإنترنت وحاول مرة أخرى");
    }
  }
}