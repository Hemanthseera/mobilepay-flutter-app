// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../api_config.dart'; // make sure lib/api_config.dart exists: const String baseUrl = 'http://<host>:8000';

class ApiService {
  static String? _token;

  static void setToken(String token) => _token = token;

  static Map<String, String> _headers({bool auth = false}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth && _token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  // ---------------- AUTH ----------------
  static Future<Map<String, dynamic>> signup(Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/auth/signup');
    try {
      final res = await http.post(url, headers: _headers(), body: jsonEncode(data));
      return {'statusCode': res.statusCode, 'body': res.body};
    } catch (e) {
      return {'statusCode': 500, 'body': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> login(Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/auth/login');
    try {
      final res = await http.post(url, headers: _headers(), body: jsonEncode(data));
      return {'statusCode': res.statusCode, 'body': res.body};
    } catch (e) {
      return {'statusCode': 500, 'body': e.toString()};
    }
  }

  // ---------------- WALLET ----------------
  static Future<double?> getBalance() async {
    final url = Uri.parse('$baseUrl/wallet/balance');
    try {
      final res = await http.get(url, headers: _headers(auth: true));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final num bal = data['balance'] ?? 0;
        return bal.toDouble();
      }
    } catch (_) {}
    return null;
  }

  static Future<bool> addMoney(double amount) async {
    final url = Uri.parse('$baseUrl/wallet/add?amount=$amount');
    try {
      final res = await http.post(url, headers: _headers(auth: true));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> sendMoney(String phone, double amount) async {
    final url = Uri.parse('$baseUrl/wallet/send?phone=$phone&amount=$amount');
    try {
      final res = await http.post(url, headers: _headers(auth: true));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ---------------- TRANSACTIONS ----------------
  static Future<List<dynamic>> getTransactions() async {
    final url = Uri.parse('$baseUrl/transactions/my');
    try {
      final res = await http.get(url, headers: _headers(auth: true));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) return data;
      }
    } catch (_) {}
    return [];
  }

  // ---------------- TICKETS ----------------
  /// Accepts provider (string), details (can be String or Map), price
  static Future<bool> bookTicket({
    required String provider,
    required dynamic details,
    required double price,
  }) async {
    final url = Uri.parse('$baseUrl/tickets/book');

    // ensure details is serializable: if it's already a String, embed as { "text": "..."}
    final detailsPayload = (details is String) ? {'text': details} : details;

    final body = jsonEncode({'provider': provider, 'details': detailsPayload, 'price': price});
    try {
      final res = await http.post(url, headers: _headers(auth: true), body: body);
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  static Future<List<dynamic>> getTickets() async {
    final url = Uri.parse('$baseUrl/tickets/my');
    try {
      final res = await http.get(url, headers: _headers(auth: true));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) return data;
      }
    } catch (_) {}
    return [];
  }

  // ---------------- MOBILE RECHARGE ----------------
  static Future<bool> rechargeMobile({
    required String phone,
    required String operatorName,
    required String rechargeType,
    required double amount,
    required String paymentSource, // wallet / upi / bank
    int? bankAccountId,
    String? upiHandle,
  }) async {
    final url = Uri.parse('$baseUrl/recharge/mobile');
    final payload = {
      'phone': phone,
      'operator': operatorName,
      'recharge_type': rechargeType,
      'amount': amount,
      'payment_source': paymentSource,
      if (bankAccountId != null) 'bank_account_id': bankAccountId,
      if (upiHandle != null && upiHandle.isNotEmpty) 'upi_handle': upiHandle,
    };
    try {
      final res = await http.post(url, headers: _headers(auth: true), body: jsonEncode(payload));
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  // ---------------- BANK ----------------
  static Future<List<dynamic>> getBankAccounts() async {
    final url = Uri.parse('$baseUrl/bank/my');
    try {
      final res = await http.get(url, headers: _headers(auth: true));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) return data;
      }
    } catch (_) {}
    return [];
  }

  static Future<bool> addBankAccount({
    required String bankName,
    required String accountNumber,
    required String ifsc,
    String? upiId,
  }) async {
    final url = Uri.parse('$baseUrl/bank/add');
    final body = jsonEncode({
      'bank_name': bankName,
      'account_number': accountNumber,
      'ifsc': ifsc,
      if (upiId != null) 'upi_id': upiId,
    });
    try {
      final res = await http.post(url, headers: _headers(auth: true), body: body);
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> deleteBankAccount(int id) async {
    final url = Uri.parse('$baseUrl/bank/$id');
    try {
      final res = await http.delete(url, headers: _headers(auth: true));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ---------------- BILLS ----------------
  // Provide named parameter wrappers to match screen calls
  static Future<bool> payElectricityBill({
    required String consumerNumber,
    required String provider,
    required double amount,
    required String paymentSource,
    int? bankAccountId,
    String? upiHandle,
  }) async {
    final url = Uri.parse('$baseUrl/bills/electricity');
    final payload = {
      'consumer_number': consumerNumber,
      'provider': provider,
      'amount': amount,
      'payment_source': paymentSource,
      if (bankAccountId != null) 'bank_account_id': bankAccountId,
      if (upiHandle != null && upiHandle.isNotEmpty) 'upi_handle': upiHandle,
    };
    try {
      final res = await http.post(url, headers: _headers(auth: true), body: jsonEncode(payload));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> payCreditCardBill({
    required String cardNumber,
    required String bankName,
    required double amount,
    required String paymentSource,
    int? bankAccountId,
    String? upiHandle,
  }) async {
    final url = Uri.parse('$baseUrl/bills/credit-card');
    final payload = {
      'card_number': cardNumber,
      'bank_name': bankName,
      'amount': amount,
      'payment_source': paymentSource,
      if (bankAccountId != null) 'bank_account_id': bankAccountId,
      if (upiHandle != null && upiHandle.isNotEmpty) 'upi_handle': upiHandle,
    };
    try {
      final res = await http.post(url, headers: _headers(auth: true), body: jsonEncode(payload));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ---------------- LOANS ----------------
  static Future<bool> payLoanEmi({
    required String loanName,
    required double amount,
    required String paymentSource,
    int? bankAccountId,
    String? upiHandle,
  }) async {
    final url = Uri.parse('$baseUrl/loans/pay-emi');
    final payload = {
      'loan_name': loanName,
      'amount': amount,
      'payment_source': paymentSource,
      if (bankAccountId != null) 'bank_account_id': bankAccountId,
      if (upiHandle != null && upiHandle.isNotEmpty) 'upi_handle': upiHandle,
    };
    try {
      final res = await http.post(url, headers: _headers(auth: true), body: jsonEncode(payload));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ---------------- INSURANCE ----------------
  static Future<bool> payInsurancePremium({
    required String policyNumber,
    required String provider,
    required double amount,
    required String paymentSource,
    int? bankAccountId,
    String? upiHandle,
  }) async {
    final url = Uri.parse('$baseUrl/insurance/pay');
    final payload = {
      'policy_number': policyNumber,
      'provider': provider,
      'amount': amount,
      'payment_source': paymentSource,
      if (bankAccountId != null) 'bank_account_id': bankAccountId,
      if (upiHandle != null && upiHandle.isNotEmpty) 'upi_handle': upiHandle,
    };
    try {
      final res = await http.post(url, headers: _headers(auth: true), body: jsonEncode(payload));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
