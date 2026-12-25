import {
  getGroupBalancesService,
  getMemberBalanceService,
  getGroupDebtsService,
} from '../services/balance.service.js';

export const getGroupBalances = async (req, res) => {
  try {
    const result = await getGroupBalancesService(
      req.params.groupId,
      req.user.id
    );

    return res.status(200).json({
      success: true,
      message: 'Group balances fetched successfully',
      data: result,
    });
  } catch (error) {
    return res.status(error.statusCode || 500).json({
      success: false,
      message: error.message,
    });
  }
};


export const getMemberBalance = async (req, res) => {
  try {
    const result = await getMemberBalanceService({
      groupId: req.params.groupId,
      memberId: req.params.memberId,
      userId: req.user.id,
    });

    return res.status(200).json({
      success: true,
      message: 'Member balance fetched successfully',
      data: result,
    });
  } catch (error) {
    return res.status(error.statusCode || 500).json({
      success: false,
      message: error.message,
    });
  }
};


export const getGroupDebts = async (req, res) => {
  try {
    const result = await getGroupDebtsService(
      req.params.groupId,
      req.user.id
    );

    return res.status(200).json({
      success: true,
      message: 'Group debts fetched successfully',
      data: result,
    });
  } catch (error) {
    return res.status(error.statusCode || 500).json({
      success: false,
      message: error.message,
    });
  }
};