import 'dart:convert';

import 'package:http/http.dart' as http;

import '../contract/services.dart';
import '../models/doctor.dart';

class HttpDoctorApi implements DoctorApi {
  HttpDoctorApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static final Uri _url =
      Uri.parse('https://jsonplaceholder.typicode.com/users');

  @override
  Future<List<Doctor>> fetchDoctors() async {
    final response = await _client.get(_url);
    if (response.statusCode != 200) {
      throw Exception('Failed to load doctors (HTTP ${response.statusCode})');
    }
    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((e) => Doctor.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
