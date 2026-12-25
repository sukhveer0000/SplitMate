import 'package:dio/dio.dart';
import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/core/network/api_endpoints.dart';
import 'package:frontend/core/network/api_exceptions.dart';

import 'package:frontend/features/groups/data/models/group_model.dart';
import 'package:frontend/features/groups/data/models/group_member_model.dart';

import 'package:frontend/features/groups/domain/entities/group_entity.dart';
import 'package:frontend/features/groups/domain/entities/group_member_entity.dart';

import 'package:frontend/features/groups/domain/repositories/group_repository.dart';

class ApiGroupRepository implements GroupRepository {
  final ApiClient apiClient;

  ApiGroupRepository(this.apiClient);

  // GET GROUPS
  @override
  Future<List<GroupEntity>> getGroups() async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.groups);

      final List<dynamic> data = response.data['data'] ?? [];

      return data.map((item) {
        return GroupModel.fromJson(Map<String, dynamic>.from(item));
      }).toList();
    } on DioException catch (error) {
      throw Exception(ApiExceptions.getMessage(error));
    }
  }

  // CREATE GROUP
  @override
  Future<GroupEntity> createGroup({
    required String name,
    required String description,
  }) async {
    try {
      final response = await apiClient.dio.post(
        ApiEndpoints.groups,
        data: {'name': name, 'description': description},
      );

      final data = Map<String, dynamic>.from(response.data['data']);

      return GroupModel.fromJson(data);
    } on DioException catch (error) {
      throw Exception(ApiExceptions.getMessage(error));
    }
  }

  // GET GROUP DETAILS
  @override
  Future<GroupEntity> getGroupDetails(String groupId) async {
    try {
      final response = await apiClient.dio.get(
        ApiEndpoints.groupDetails(groupId),
      );

      final data = Map<String, dynamic>.from(response.data['data']);

      return GroupModel.fromJson(data);
    } on DioException catch (error) {
      throw Exception(ApiExceptions.getMessage(error));
    }
  }

  // GET GROUP MEMBERS
  @override
  Future<List<GroupMemberEntity>> getGroupMembers(String groupId) async {
    try {
      final response = await apiClient.dio.get(
        ApiEndpoints.groupMembers(groupId),
      );

      final List<dynamic> data = response.data['data'] ?? [];

      return data.map((item) {
        return GroupMemberModel.fromJson(Map<String, dynamic>.from(item));
      }).toList();
    } on DioException catch (error) {
      throw Exception(ApiExceptions.getMessage(error));
    }
  }

  // ADD GROUP MEMBER
  @override
  Future<GroupMemberEntity> addGroupMember({
    required String groupId,
    required String email,
  }) async {
    try {
      final response = await apiClient.dio.post(
        ApiEndpoints.addGroupMember(groupId),
        data: {'email': email},
      );

      final data = Map<String, dynamic>.from(response.data['data']);

      return GroupMemberModel.fromJson(data);
    } on DioException catch (error) {
      throw Exception(ApiExceptions.getMessage(error));
    }
  }

  // REMOVE GROUP MEMBER
  @override
  Future<void> removeGroupMember({
    required String groupId,
    required String memberId,
  }) async {
    try {
      await apiClient.dio.delete(
        ApiEndpoints.removeGroupMember(groupId, memberId),
      );
    } on DioException catch (error) {
      throw Exception(ApiExceptions.getMessage(error));
    }
  }
}
