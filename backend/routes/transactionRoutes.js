const express = require('express');
const {
  getTransactions,
  getTransaction,
  createTransaction,
  voidTransaction,
  refundTransaction,
  syncTransactions
} = require('../controllers/transactionController');
const { protect, managerOnly } = require('../middleware/auth');

const router = express.Router();

router.get('/', protect, managerOnly, getTransactions);
router.get('/:id', protect, getTransaction);
router.post('/', protect, createTransaction);
router.put('/:id/void', protect, managerOnly, voidTransaction);
router.put('/:id/refund', protect, managerOnly, refundTransaction);
router.post('/sync', protect, syncTransactions);

module.exports = router;
