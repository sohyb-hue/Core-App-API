import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import 'student_model.dart';

class StudentRepository {
  final DioClient _client;
  StudentRepository(this._client);

  Future<List<StudentModel>> getAll({
    String? search,
    String? department,
    int page = 1,
    int pageSize = 20,
  }) async {
    final res = await _client.dio.get(
      ApiConstants.students,
      queryParameters: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (department != null && department.trim().isNotEmpty)
          'department': department.trim(),
        'page': page,
        'pageSize': pageSize,
      },
    );
    final map = res.data as Map<String, dynamic>;
    final rawList = (map['data'] as List<dynamic>?) ?? [];
    return rawList
        .map((e) => StudentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<StudentModel> create(StudentModel student) async {
    final res = await _client.dio.post(
      ApiConstants.students,
      data: student.toCreateJson(),
    );
    return StudentModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<StudentModel> update(StudentModel student) async {
    final res = await _client.dio.put(
      '${ApiConstants.students}/${student.id}',
      data: student.toUpdateJson(),
    );
    return StudentModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> delete(int id) async {
    await _client.dio.delete('${ApiConstants.students}/$id');
  }
}
