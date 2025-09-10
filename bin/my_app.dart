// import 'dart:convert';
// import 'package:http/http.dart' as http;

// final String url = 'https://jsonplaceholder.typicode.com/users';

// void main(List<String> arguments) async {
//   var responce = await http.get(Uri.parse(url));
// List ::::: 
//   if (responce.statusCode == 200) {
//     List<dynamic> data = jsonDecode(responce.body);
//     for (var user in data) {
//       print('name: ${user['name']}');

//       print('city: ${user['address']['city']}');
//       print('lat: ${user['address']['geo']['lat']}');

//     }
//   } else {
//     print('Request failed with status: ${responce.statusCode}');
//   }
// }

import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;

Stream<double> getExchangeRateStream() {
  return Stream.periodic(Duration(seconds: 3), (_) async {
    final url = Uri.parse('https://open.er-api.com/v6/latest/USD');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final dynamic data = jsonDecode(response.body);
        final rate = (data['rates']['PKR'] as num).toDouble();
        final value = data['rates']['USD'];

        return rate;
      } else {
        throw Exception('Failed: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
      return -1.0;
    }
  }).asyncMap((i) => i);
}

void main() {
  print('🔁 Starting USD to PKR live stream...\n');

  getExchangeRateStream().listen(
    (rate) {
      if (rate != -1.0) {
        print('💰 USD to PKR: $rate  at ${DateTime.now()}');
      } else {
        print('⚠️ Error retrieving exchange rate.');
      }
    },
    onError: (error) => print('Stream Error: $error'),
    onDone: () => print('Stream closed.'),
  );
}
