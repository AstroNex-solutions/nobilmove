import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:nobilmove_customer/data/datasource/remote/linkapi.dart';
import 'package:nobilmove_customer/data/model/transaction_model.dart';

class EarningsApiService {
  static Future<Map<String, dynamic>> fetchWalletData(var token) async {
    final response = await http.get(
      Uri.parse('${AppLink.transaction}/wallet'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      List<TransactionModel> transactions = (data['transactions'] as List)
          .map((item) => TransactionModel.fromJson(item))
          .toList();

      return {
        'balance': (data['available_balance'] as num).toDouble(),
        'transactions': transactions,
      };
    } else {
      throw Exception('Failed to retrieve data from the server'.tr);
    }
  }

  // 2. إرسال طلب سحب الأرباح
  static Future<bool> requestWithdrawal({
    required var token,
    required double amount,
    required String iban,
  }) async {
    final response = await http.post(
      Uri.parse('${AppLink.transaction}/withdraw'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'amount': amount,
        'iban': iban,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Withdrawal request failed'.tr);
    }
  }
}