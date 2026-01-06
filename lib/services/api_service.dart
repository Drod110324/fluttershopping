import 'package:dio/dio.dart';
import '../models/product.dart';

class ApiService {
  static final ApiService _singleton = ApiService._internal();
  factory ApiService() {
    return _singleton;
  }
  ApiService._internal();

  final Dio _dio = Dio();
  final String _baseUrl = 'https://dummyjson.com';
  final String _fakestoreUrl = 'https://fakestoreapi.com';
  final List<Map<String, dynamic>> _localUsers = [
    {
      'id': 9999,
      'username': 'viet',
      'email': 'viet@example.com',
      'password': '123',
      'firstName': 'Viet',
      'lastName': 'User',
      'token': 'local-token-viet',
    },
  ];

  // Lấy tất cả sản phẩm
  Future<List<Product>> getAllProducts() async {
    final url = '$_fakestoreUrl/products';

    try {
      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        List data = response.data as List;
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Yêu cầu sản phẩm không thành công. Mã: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('Lỗi gọi API Sản phẩm: $e');
      throw Exception('Không thể kết nối đến server sản phẩm: ${e.message}');
    }
  }

  // Đăng nhập
  Future<Map<String, dynamic>> login(String username, String password) async {
    final url = '$_baseUrl/auth/login';

    try {
      final localUser = _localUsers.firstWhere(
        (u) =>
            (u['username'] == username || u['email'] == username) &&
            u['password'] == password,
        orElse: () => {},
      );
      if (localUser.isNotEmpty) {
        final result = Map<String, dynamic>.from(localUser);
        result.remove('password');
        return result;
      }

      final response = await _dio.post(
        url,
        data: {
          'username': username,
          'password': password,
        },
        options: Options(
          contentType: Headers.jsonContentType,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Map<String, dynamic>.from(response.data as Map);
      } else {
        if (username.contains('@')) {
          try {
            final searchUrl = '$_baseUrl/users/search?q=$username';
            final searchResp = await _dio.get(searchUrl);
            final sdata = searchResp.data;
            if (sdata is Map && sdata['users'] is List && (sdata['users'] as List).isNotEmpty) {
              final found = (sdata['users'] as List).first;
              final resolvedUsername = found['username'] as String?;
              if (resolvedUsername != null && resolvedUsername.isNotEmpty) {
                final retryResp = await _dio.post(
                  url,
                  data: {
                    'username': resolvedUsername,
                    'password': password,
                  },
                  options: Options(contentType: Headers.jsonContentType),
                );

                if (retryResp.statusCode == 200 || retryResp.statusCode == 201) {
                  return Map<String, dynamic>.from(retryResp.data as Map);
                }
                final rdata = retryResp.data;
                if (rdata is Map && rdata.containsKey('message')) {
                  throw Exception('Đăng nhập thất bại: ${rdata['message']}');
                }
              }
            }
          } catch (_) {
            // ignore
          }
        }

        final data = response.data;
        if (data is Map && data.containsKey('message')) {
          throw Exception('Đăng nhập thất bại: ${data['message']}');
        }
        throw Exception('Đăng nhập thất bại. Mã: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final respData = e.response?.data;
        if (respData is Map && respData.containsKey('message')) {
          throw Exception('Đăng nhập thất bại: ${respData['message']}');
        }
        throw Exception('Đăng nhập thất bại. Mã: ${e.response?.statusCode}');
      }

      print('Lỗi đăng nhập: $e');
      throw Exception('Không thể kết nối đến server đăng nhập: ${e.message}');
    }
  }

  // Đăng ký
  Future<Map<String, dynamic>> signup({
    required String username,
    required String email,
    required String password,
    String? firstName,
    String? lastName,
  }) async {
    final url = '$_baseUrl/users/add';

    try {
      final response = await _dio.post(
        url,
        data: {
          'username': username,
          'email': email,
          'password': password,
          if (firstName != null) 'firstName': firstName,
          if (lastName != null) 'lastName': lastName,
        },
        options: Options(
          contentType: Headers.jsonContentType,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Map<String, dynamic>.from(response.data as Map);
      } else {
        final data = response.data;
        if (data is Map && data.containsKey('message')) {
          throw Exception('Đăng ký thất bại: ${data['message']}');
        }
        throw Exception('Đăng ký thất bại. Mã: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final respData = e.response?.data;
        if (respData is Map && respData.containsKey('message')) {
          throw Exception('Đăng ký thất bại: ${respData['message']}');
        }
        throw Exception('Đăng ký thất bại. Mã: ${e.response?.statusCode}');
      }

      print('Lỗi đăng ký: $e');
      throw Exception('Không thể kết nối đến server đăng ký: ${e.message}');
    }
  }
}

// Instance dùng chung
final apiService = ApiService();

