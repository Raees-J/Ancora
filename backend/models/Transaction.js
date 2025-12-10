const mongoose = require('mongoose');

const transactionSchema = new mongoose.Schema({
  externalId: {
    type: String,
    required: true,
    unique: true,
    index: true
  },
  timestamp: {
    type: Date,
    required: true,
    index: true
  },
  totalAmount: {
    type: Number,
    required: true
  },
  lineItems: [{
    productName: String,
    priceAtSale: Number,
    quantity: Number
  }],
  paymentMethod: {
    type: String,
    required: true,
    enum: ['Cash', 'Card'],
    index: true
  },
  employeeId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Employee',
    index: true
  },
  employeeName: {
    type: String
  },
  locationId: {
    type: String,
    default: 'main',
    index: true
  },
  orderType: {
    type: String,
    enum: ['Dine In', 'Take Out', 'Delivery'],
    default: 'Dine In'
  },
  tableNumber: {
    type: Number
  },
  status: {
    type: String,
    enum: ['completed', 'voided', 'refunded'],
    default: 'completed',
    index: true
  },
  voidedBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Employee'
  },
  voidReason: String,
  refundedBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Employee'
  },
  refundReason: String,
  createdAt: {
    type: Date,
    default: Date.now
  }
}, {
  timestamps: true
});

// Indexes for analytics
transactionSchema.index({ timestamp: -1, locationId: 1 });
transactionSchema.index({ employeeId: 1, timestamp: -1 });

module.exports = mongoose.model('Transaction', transactionSchema);
