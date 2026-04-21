import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/stripe_config.dart';

class StripeServices {
  static const Map<String, String> _testTokens = {
    '1122334455667788': 'tok_visa',
    '0099887766554433': 'tok_visa',
    '0001112223334445': 'tok_mastercard',
    '0789654123125478': 'tok_mastercard',
    '7584961235794125': 'tok_chargedDecline',
    '0011223365478945': 'tok_chargeDeclineInsufficientFunds',
  };

  static Future<Map<String, dynamic>> processPayment({

    required double amount,
    required String cardNumber,
    required String expMonth,
    required String expYear,
}) async {

    final amountInCentavos = (amount * 100).round().toString();
    final cleanCard = cardNumber.replaceAll('', '');
    final token = _testTokens[cleanCard];

    if (token == null) {
      return <String, dynamic>{'success': false, 'error' : 'unknown test card'};
    }

    try {

      final response = await http.post (
        Uri.parse('${StripeConfig.apiUrl}/payment_intents'),
        headers: <String, String>{
          'Authorization' : 'Bearer ${StripeConfig.secretKey}',
          'Content-Type' : 'application/x-www-form-urlencoded',
        },
        body: <String, String>{
          'amount': amountInCentavos,
          'currency' : 'php',
          'payment_method_types[]' : 'card',
          'payment_method_data[type]' : 'card',
          'payment_method_data[card][token]' : token,
          'confirm' : 'true',
        },
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && data ['status'] == 'succeeded') {
        return <String, dynamic> {
          'success' : true,
          'id' : data ['id'].toString(),
          'amount' : (data['amount'] as num) / 100,
          'status' : data['status'].toString(),
        };
      }else {
        final errorMsg = data['error'] is Map
            ? (data['error'] as Map) ['message']?. toString() ?? 'Payment Failed'
            : 'Payment Failed';
        return <String, dynamic>{'success' : false, 'error' : errorMsg};
      }
    } catch (e) {
      return <String, dynamic>{'success' : false, 'error' : e.toString()};
    }
  }
}
