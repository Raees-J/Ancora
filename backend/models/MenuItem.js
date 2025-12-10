const mongoose = require('mongoose');

const menuItemSchema = new mongoose.Schema({
  name: {
    type: String,
    required: true,
    trim: true,
    index: true
  },
  category: {
    type: String,
    required: true,
    index: true
  },
  price: {
    type: Number,
    required: true
  },
  description: {
    type: String,
    default: ''
  },
  imageUrl: {
    type: String,
    default: ''
  },
  isAvailable: {
    type: Boolean,
    default: true,
    index: true
  },
  locationId: {
    type: String,
    default: 'main',
    index: true
  },
  sortOrder: {
    type: Number,
    default: 0
  },
  lastModified: {
    type: Date,
    default: Date.now
  }
}, {
  timestamps: true
});

// Compound index for filtering
menuItemSchema.index({ category: 1, isAvailable: 1 });
menuItemSchema.index({ locationId: 1, category: 1 });

module.exports = mongoose.model('MenuItem', menuItemSchema);
