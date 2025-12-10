const mongoose = require('mongoose');

const locationSchema = new mongoose.Schema({
  locationId: {
    type: String,
    required: true,
    unique: true,
    index: true
  },
  name: {
    type: String,
    required: true
  },
  address: {
    street: String,
    city: String,
    state: String,
    zipCode: String,
    country: {
      type: String,
      default: 'US'
    }
  },
  phone: String,
  email: String,
  isActive: {
    type: Boolean,
    default: true,
    index: true
  },
  timezone: {
    type: String,
    default: 'America/New_York'
  },
  settings: {
    taxRate: {
      type: Number,
      default: 0
    },
    currency: {
      type: String,
      default: 'USD'
    }
  }
}, {
  timestamps: true
});

module.exports = mongoose.model('Location', locationSchema);
