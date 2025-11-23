import 'dart:convert';
import 'package:http/http.dart' as http;

class Appointment {
  final String id;
  final String summary;
  final String date;
  final String startTime;
  final String endTime;
  final String customerName;
  final String customerPhone;
  final String status;

  Appointment({
    required this.id,
    required this.summary,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.customerName,
    required this.customerPhone,
    required this.status,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      customerName: json['customer_name']?.toString() ?? '',
      customerPhone: json['customer_phone']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'summary': summary,
      'date': date,
      'start_time': startTime,
      'end_time': endTime,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'status': status,
    };
  }
}

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8001';
  static const Duration timeout = Duration(seconds: 10);

  // Get all appointments
  static Future<List<Appointment>> getAppointments() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/api/appointments'))
          .timeout(timeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((json) => Appointment.fromJson(json)).toList();
      } else {
        throw Exception(
            'فشل تحميل المواعيد: ${response.statusCode} - ${response.body}');
      }
    } on http.ClientException catch (e) {
      throw Exception('خطأ في الاتصال بالخادم: $e');
    } on FormatException catch (e) {
      throw Exception('خطأ في تنسيق البيانات: $e');
    } catch (e) {
      throw Exception('خطأ غير متوقع: $e');
    }
  }

  // Create new appointment
  static Future<Appointment> createAppointment({
    required String summary,
    required String date,
    required String startTime,
    required String endTime,
    required String customerName,
    required String customerPhone,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/appointments'),
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: json.encode({
              'summary': summary,
              'date': date,
              'start_time': startTime,
              'end_time': endTime,
              'customer_name': customerName,
              'customer_phone': customerPhone,
            }),
          )
          .timeout(timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData =
            json.decode(utf8.decode(response.bodyBytes));
        return Appointment.fromJson(responseData);
      } else {
        throw Exception(
            'فشل إنشاء الموعد: ${response.statusCode} - ${response.body}');
      }
    } on http.ClientException catch (e) {
      throw Exception('خطأ في الاتصال بالخادم: $e');
    } on FormatException catch (e) {
      throw Exception('خطأ في تنسيق البيانات: $e');
    } catch (e) {
      throw Exception('خطأ في إنشاء الموعد: $e');
    }
  }

  // Delete appointment
  static Future<void> deleteAppointment(String appointmentId) async {
    try {
      final response = await http
          .delete(Uri.parse('$baseUrl/api/appointments/$appointmentId'))
          .timeout(timeout);

      if (response.statusCode == 200 || response.statusCode == 204) {
        return;
      } else {
        throw Exception(
            'فشل حذف الموعد: ${response.statusCode} - ${response.body}');
      }
    } on http.ClientException catch (e) {
      throw Exception('خطأ في الاتصال بالخادم: $e');
    } catch (e) {
      throw Exception('خطأ في حذف الموعد: $e');
    }
  }

  // Health check with better error handling
  static Future<Map<String, dynamic>> healthCheck() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/api/health'))
          .timeout(const Duration(seconds: 5));

      return {
        'connected': response.statusCode == 200,
        'statusCode': response.statusCode,
        'message': response.statusCode == 200 ? 'متصل' : 'الخادم غير متاح',
      };
    } on http.ClientException catch (e) {
      return {
        'connected': false,
        'statusCode': 0,
        'message': 'خطأ في الاتصال: $e',
      };
    } on FormatException catch (e) {
      return {
        'connected': false,
        'statusCode': 0,
        'message': 'خطأ في تنسيق الاستجابة: $e',
      };
    } catch (e) {
      return {
        'connected': false,
        'statusCode': 0,
        'message': 'فشل الاتصال بالخادم: $e',
      };
    }
  }

  // Test connection with retry mechanism
  static Future<bool> testConnection({int retries = 3}) async {
    for (int i = 0; i < retries; i++) {
      try {
        final health = await healthCheck();
        if (health['connected'] == true) {
          return true;
        }

        if (i < retries - 1) {
          await Future.delayed(const Duration(seconds: 2));
        }
      } catch (e) {
        if (i == retries - 1) {
          return false;
        }
        await Future.delayed(const Duration(seconds: 2));
      }
    }
    return false;
  }
}
