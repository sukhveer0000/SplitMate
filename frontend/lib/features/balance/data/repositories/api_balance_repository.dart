import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/core/network/api_endpoints.dart';
import 'package:frontend/features/balance/data/model/group_balance_model.dart';
import 'package:frontend/features/balance/domain/entities/group_balance_entity.dart';
import 'package:frontend/features/balance/domain/repositories/balance_repositories.dart';

class ApiBalanceRepository implements BalanceRepository {
  final ApiClient apiClient;

  ApiBalanceRepository(this.apiClient);

  @override
  Future<GroupBalanceEntity> getGroupBalances({required String groupId}) async {
    final response = await apiClient.dio.get(
      ApiEndpoints.groupBalances(groupId),
    );

    final responseData = response.data;

    if (responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Failed to fetch group balances',
      );
    }

    return GroupBalanceModel.fromJson(
      Map<String, dynamic>.from(responseData['data']),
    );
  }
}
