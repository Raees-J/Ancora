const Transaction = require('../models/Transaction');
const Employee = require('../models/Employee');

// @desc    Get all transactions
// @route   GET /api/transactions
// @access  Private (Manager+)
const getTransactions = async (req, res) => {
  try {
    const { 
      locationId, 
      startDate, 
      endDate, 
      employeeId, 
      status,
      limit = 100,
      skip = 0
    } = req.query;

    const filter = {};
    
    if (locationId) filter.locationId = locationId;
    if (status) filter.status = status;
    if (employeeId) filter.employeeId = employeeId;
    
    if (startDate || endDate) {
      filter.timestamp = {};
      if (startDate) filter.timestamp.$gte = new Date(startDate);
      if (endDate) filter.timestamp.$lte = new Date(endDate);
    }

    const transactions = await Transaction.find(filter)
      .sort({ timestamp: -1 })
      .limit(parseInt(limit))
      .skip(parseInt(skip))
      .populate('employeeId', 'name role');

    const total = await Transaction.countDocuments(filter);

    res.json({
      transactions,
      total,
      hasMore: total > parseInt(skip) + parseInt(limit)
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Get single transaction
// @route   GET /api/transactions/:id
// @access  Private
const getTransaction = async (req, res) => {
  try {
    const transaction = await Transaction.findById(req.params.id)
      .populate('employeeId', 'name role')
      .populate('voidedBy', 'name role')
      .populate('refundedBy', 'name role');

    if (!transaction) {
      return res.status(404).json({ message: 'Transaction not found' });
    }

    res.json(transaction);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Create transaction (sync from POS)
// @route   POST /api/transactions
// @access  Private
const createTransaction = async (req, res) => {
  try {
    const {
      externalId,
      timestamp,
      totalAmount,
      lineItems,
      paymentMethod,
      employeeId,
      employeeName,
      locationId,
      orderType,
      tableNumber
    } = req.body;

    // Check if transaction already exists
    const existingTransaction = await Transaction.findOne({ externalId });
    if (existingTransaction) {
      return res.status(200).json(existingTransaction); // Already synced
    }

    const transaction = await Transaction.create({
      externalId,
      timestamp,
      totalAmount,
      lineItems,
      paymentMethod,
      employeeId,
      employeeName,
      locationId: locationId || 'main',
      orderType,
      tableNumber
    });

    res.status(201).json(transaction);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Void transaction
// @route   PUT /api/transactions/:id/void
// @access  Private (Manager+)
const voidTransaction = async (req, res) => {
  try {
    const { reason } = req.body;
    
    if (!reason) {
      return res.status(400).json({ message: 'Void reason is required' });
    }

    const transaction = await Transaction.findById(req.params.id);
    
    if (!transaction) {
      return res.status(404).json({ message: 'Transaction not found' });
    }

    if (transaction.status !== 'completed') {
      return res.status(400).json({ message: 'Transaction is already voided or refunded' });
    }

    transaction.status = 'voided';
    transaction.voidedBy = req.employee._id;
    transaction.voidReason = reason;
    
    await transaction.save();

    res.json(transaction);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Refund transaction
// @route   PUT /api/transactions/:id/refund
// @access  Private (Manager+)
const refundTransaction = async (req, res) => {
  try {
    const { reason } = req.body;
    
    if (!reason) {
      return res.status(400).json({ message: 'Refund reason is required' });
    }

    const transaction = await Transaction.findById(req.params.id);
    
    if (!transaction) {
      return res.status(404).json({ message: 'Transaction not found' });
    }

    if (transaction.status !== 'completed') {
      return res.status(400).json({ message: 'Transaction is already voided or refunded' });
    }

    transaction.status = 'refunded';
    transaction.refundedBy = req.employee._id;
    transaction.refundReason = reason;
    
    await transaction.save();

    res.json(transaction);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Batch sync transactions
// @route   POST /api/transactions/sync
// @access  Private
const syncTransactions = async (req, res) => {
  try {
    const { transactions } = req.body;

    if (!Array.isArray(transactions)) {
      return res.status(400).json({ message: 'Transactions must be an array' });
    }

    const results = {
      synced: 0,
      failed: 0,
      skipped: 0,
      errors: []
    };

    for (const txn of transactions) {
      try {
        const existing = await Transaction.findOne({ externalId: txn.externalId });
        
        if (existing) {
          results.skipped++;
          continue;
        }

        await Transaction.create({
          ...txn,
          locationId: txn.locationId || 'main'
        });
        
        results.synced++;
      } catch (error) {
        results.failed++;
        results.errors.push({
          externalId: txn.externalId,
          error: error.message
        });
      }
    }

    res.json(results);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

module.exports = {
  getTransactions,
  getTransaction,
  createTransaction,
  voidTransaction,
  refundTransaction,
  syncTransactions
};
