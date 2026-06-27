import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.19.4.109/f_net_api';

  static Map<String, dynamic> errorResponse(String message) {
    return {
      'success': false,
      'message': message,
    };
  }

  static Future<Map<String, dynamic>?> loginUser({
    required String username,
    required String password,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/login.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return Map<String, dynamic>.from(data['user']);
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<String> registerUser({
    required String name,
    required String username,
    required String password,
    required String phone,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/register.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              'username': username,
              'password': password,
              'phone': phone,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return data['message']?.toString() ?? 'Terjadi kesalahan.';
    } catch (e) {
      return 'Gagal konek ke server.';
    }
  }

  static Future<List<Map<String, dynamic>>> getMembers() async {
    try {
      final url = Uri.parse('$baseUrl/get_members.php');

      final response = await http.get(url).timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final members = data['members'] as List;
        return members.map((item) {
          return Map<String, dynamic>.from(item);
        }).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

      static Future<String> addMember({
    required String name,
    required String username,
    required String password,
    required String phone,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/add_member.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              'username': username,
              'password': password,
              'phone': phone,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return data['message']?.toString() ?? 'Terjadi kesalahan.';
    } catch (e) {
      return 'Gagal konek ke server.';
    }
  }

  static Future<String> updateMember({
    required int id,
    required String name,
    required String username,
    required String password,
    required String phone,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/update_member.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': id,
              'name': name,
              'username': username,
              'password': password,
              'phone': phone,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return data['message']?.toString() ?? 'Terjadi kesalahan.';
    } catch (e) {
      return 'Gagal konek ke server.';
    }
  }

  static Future<String> deleteMember({
    required int id,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/delete_member.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': id,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return data['message']?.toString() ?? 'Terjadi kesalahan.';
    } catch (e) {
      return 'Gagal konek ke server.';
    }
  }

  static Future<List<Map<String, dynamic>>> getComputers() async {
    try {
      final url = Uri.parse('$baseUrl/get_computers.php');

      final response = await http.get(url).timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final computers = data['computers'] as List;
        return computers.map((item) {
          return Map<String, dynamic>.from(item);
        }).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<String> addComputer({
    required String nomor,
    required String kategori,
    required String spesifikasi,
    required double hargaPerJam,
    required String status,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/add_computer.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'nomor': nomor,
              'kategori': kategori,
              'spesifikasi': spesifikasi,
              'hargaPerJam': hargaPerJam,
              'status': status,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return data['message']?.toString() ?? 'Terjadi kesalahan.';
    } catch (e) {
      return 'Gagal konek ke server.';
    }
  }

  static Future<String> updateComputer({
    required int id,
    required String nomor,
    required String kategori,
    required String spesifikasi,
    required double hargaPerJam,
    required String status,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/update_computer.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': id,
              'nomor': nomor,
              'kategori': kategori,
              'spesifikasi': spesifikasi,
              'hargaPerJam': hargaPerJam,
              'status': status,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return data['message']?.toString() ?? 'Terjadi kesalahan.';
    } catch (e) {
      return 'Gagal konek ke server.';
    }
  }

  static Future<String> deleteComputer({
    required int id,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/delete_computer.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': id,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return data['message']?.toString() ?? 'Terjadi kesalahan.';
    } catch (e) {
      return 'Gagal konek ke server.';
    }
  }

  static Future<String> updateComputerStatus({
    required int id,
    required String status,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/update_computer_status.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': id,
              'status': status,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return data['message']?.toString() ?? 'Terjadi kesalahan.';
    } catch (e) {
      return 'Gagal konek ke server.';
    }
  }

  static Future<String> createBooking({
    required int userId,
    required String namaMember,
    required int computerId,
    required String nomorKomputer,
    required String kategori,
    required int durasiJam,
    required double hargaPerJam,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/create_booking.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'namaMember': namaMember,
              'computerId': computerId,
              'nomorKomputer': nomorKomputer,
              'kategori': kategori,
              'durasiJam': durasiJam,
              'hargaPerJam': hargaPerJam,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return data['message']?.toString() ?? 'Terjadi kesalahan.';
    } catch (e) {
      return 'Gagal konek ke server.';
    }
  }

  static Future<List<Map<String, dynamic>>> getAllBookings() async {
    try {
      final url = Uri.parse('$baseUrl/get_bookings.php');

      final response = await http.get(url).timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final bookings = data['bookings'] as List;
        return bookings.map((item) {
          return Map<String, dynamic>.from(item);
        }).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getMemberBookings({
    required int userId,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/get_member_bookings.php?userId=$userId');

      final response = await http.get(url).timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final bookings = data['bookings'] as List;
        return bookings.map((item) {
          return Map<String, dynamic>.from(item);
        }).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<String> updateBookingStatus({
    required int id,
    required String status,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/update_booking_status.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': id,
              'status': status,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return data['message']?.toString() ?? 'Terjadi kesalahan.';
    } catch (e) {
      return 'Gagal konek ke server.';
    }
  }

  static Future<String> deleteBooking({
    required int id,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/delete_booking.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': id,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return data['message']?.toString() ?? 'Terjadi kesalahan.';
    } catch (e) {
      return 'Gagal konek ke server.';
    }
  }

  static Future<String> clearBookings() async {
    try {
      final url = Uri.parse('$baseUrl/clear_bookings.php');

      final response = await http.get(url).timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);

      return data['message']?.toString() ?? 'Terjadi kesalahan.';
    } catch (e) {
      return 'Gagal konek ke server.';
    }
  }

  static Future<List<Map<String, dynamic>>> getActiveSessions() async {
    try {
      final url = Uri.parse('$baseUrl/get_active_sessions.php');

      final response = await http.get(url).timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final sessions = data['sessions'] as List;
        return sessions.map((item) {
          return Map<String, dynamic>.from(item);
        }).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> startBilling({
    int? bookingId,
    required int userId,
    required int computerId,
    required String nomorKomputer,
    required String kategori,
    required String namaMember,
    required int durasiJam,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/start_billing.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'bookingId': bookingId,
              'userId': userId,
              'computerId': computerId,
              'nomorKomputer': nomorKomputer,
              'kategori': kategori,
              'namaMember': namaMember,
              'durasiJam': durasiJam,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        return errorResponse('Server error ${response.statusCode}.');
      }

      final data = jsonDecode(response.body);

      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }

      return errorResponse('Response server tidak valid.');
    } catch (e) {
      return errorResponse('Gagal konek ke server. Cek XAMPP/API.');
    }
  }

  static Future<Map<String, dynamic>> stopBilling({
    required int sessionId,
    required int computerId,
    required double hargaPerJam,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/stop_billing.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'sessionId': sessionId,
              'computerId': computerId,
              'hargaPerJam': hargaPerJam,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        return errorResponse('Server error ${response.statusCode}.');
      }

      final data = jsonDecode(response.body);

      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }

      return errorResponse('Response server tidak valid.');
    } catch (e) {
      return errorResponse('Gagal konek ke server. Cek XAMPP/API.');
    }
  }

  static Future<List<Map<String, dynamic>>> getBillingHistory() async {
    try {
      final url = Uri.parse('$baseUrl/get_billing_history.php');

      final response = await http.get(url).timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final history = data['history'] as List;
        return history.map((item) {
          return Map<String, dynamic>.from(item);
        }).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<String> deleteBillingHistory({
    required int id,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/delete_billing_history.php');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': id,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return data['message']?.toString() ?? 'Terjadi kesalahan.';
    } catch (e) {
      return 'Gagal konek ke server.';
    }
  }

  static Future<String> clearBillingHistory() async {
    try {
      final url = Uri.parse('$baseUrl/clear_billing_history.php');

      final response = await http.get(url).timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);

      return data['message']?.toString() ?? 'Terjadi kesalahan.';
    } catch (e) {
      return 'Gagal konek ke server.';
    }
  }
}