import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/core/network/api_endpoints.dart';
import 'package:frontend/features/settlements/data/model/settlement_model.dart';
import 'package:frontend/features/settlements/data/model/settlement_suggestion_model.dart';
import 'package:frontend/features/settlements/domain/entities/sattlement_entity.dart';
import 'package:frontend/features/settlements/domain/entities/settlement_suggestion_entity.dart';
import 'package:frontend/features/settlements/domain/repositories/settlement_repository.dart';

class ApiSettlementRepository implements SettlementRepository {
  final ApiClient apiClient;

  ApiSettlementRepository(this.apiClient);

  @override
  Future<List<SettlementSuggestionEntity>> getSuggestions({
    required String groupId,
  }) async {
    final response = await apiClient.dio.get(ApiEndpoints.groupDebts(groupId));

    final responseData = response.data;

    if (responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Failed to fetch debt suggestions',
      );
    }

    final List<dynamic> debts = responseData['data']['debts'] ?? [];

    return debts
        .map(
          (json) => SettlementSuggestionModel.fromJson(
            Map<String, dynamic>.from(json),
          ),
        )
        .toList();
  }

  @override
  Future<List<SettlementEntity>> getSettlementHistory({
    required String groupId,
  }) async {
    final response = await apiClient.dio.get(
      ApiEndpoints.groupSettlements(groupId),
    );

    final responseData = response.data;

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Failed to fetch settlements');
    }

    final List<dynamic> settlements = responseData['data'] ?? [];

    return settlements
        .map(
          (json) => SettlementModel.fromJson(Map<String, dynamic>.from(json)),
        )
        .toList();
  }

  @override
  Future<SettlementEntity> createSettlement({
    required String groupId,
    required String fromMemberId,
    required String toMemberId,
    required int amountInPaise,
  }) async {
    final response = await apiClient.dio.post(
      ApiEndpoints.groupSettlements(groupId),
      data: {
        'fromMemberId': fromMemberId,
        'toMemberId': toMemberId,
        'amountInPaise': amountInPaise,
      },
    );

    final responseData = response.data;

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Failed to create settlement');
    }

    return SettlementModel.fromJson(
      Map<String, dynamic>.from(responseData['data']),
    );
  }

  @override
  Future<void> deleteSettlement({
    required String groupId,
    required String settlementId,
  }) async {
    final response = await apiClient.dio.delete(
      ApiEndpoints.deleteSettlement(groupId, settlementId),
    );

    if (response.data['success'] != true) {
      throw Exception(
        response.data['message'] ?? 'Failed to delete settlement',
      );
    }
  }
}
