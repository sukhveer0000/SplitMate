import {
  createSettlementService,
  getGroupSettlementsService,
  getSettlementDetailsService,
  deleteSettlementService,
} from '../services/settlement.service.js';


// CREATE
export const createSettlement = async (req, res) => {
  try {
    const {
      fromMemberId,
      toMemberId,
      amountInPaise,
    } = req.body;

    if (
      !fromMemberId ||
      !toMemberId ||
      amountInPaise === undefined ||
      amountInPaise === null
    ) {
      return res.status(400).json({
        success: false,
        message: 'fromMemberId, toMemberId and amountInPaise are required',
      });
    }

    const amount = String(amountInPaise);

    if (!/^[1-9]\d*$/.test(amount)) {
      return res.status(400).json({
        success: false,
        message: 'amountInPaise must be a positive integer',
      });
    }

    const result = await createSettlementService({
      groupId: req.params.groupId,
      userId: req.user.id,
      fromMemberId,
      toMemberId,
      amountInPaise: amount,
    });

    return res.status(201).json({
      success: true,
      message: 'Settlement recorded successfully',
      data: result,
    });
  } catch (error) {
    return res.status(error.statusCode || 500).json({
      success: false,
      message: error.message,
    });
  }
};


// GET ALL
export const getGroupSettlements = async (req, res) => {
  try {
    const result = await getGroupSettlementsService({
      groupId: req.params.groupId,
      userId: req.user.id,
    });

    return res.status(200).json({
      success: true,
      message: 'Settlements fetched successfully',
      data: result,
    });
  } catch (error) {
    return res.status(error.statusCode || 500).json({
      success: false,
      message: error.message,
    });
  }
};


// GET DETAILS
export const getSettlementDetails = async (req, res) => {
  try {
    const result = await getSettlementDetailsService({
      groupId: req.params.groupId,
      settlementId: req.params.settlementId,
      userId: req.user.id,
    });

    return res.status(200).json({
      success: true,
      message: 'Settlement details fetched successfully',
      data: result,
    });
  } catch (error) {
    return res.status(error.statusCode || 500).json({
      success: false,
      message: error.message,
    });
  }
};


// DELETE
export const deleteSettlement = async (req, res) => {
  try {
    const result = await deleteSettlementService({
      groupId: req.params.groupId,
      settlementId: req.params.settlementId,
      userId: req.user.id,
    });

    return res.status(200).json({
      success: true,
      message: 'Settlement deleted successfully',
      data: result,
    });
  } catch (error) {
    return res.status(error.statusCode || 500).json({
      success: false,
      message: error.message,
    });
  }
};