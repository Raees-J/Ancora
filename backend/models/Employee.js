const mongoose = require('mongoose');

const employeeSchema = new mongoose.Schema({
  name: {
    type: String,
    required: true,
    trim: true,
    index: true
  },
  pin: {
    type: String,
    required: true,
    length: 4
  },
  role: {
    type: String,
    required: true,
    enum: ['staff', 'manager', 'admin'],
    default: 'staff'
  },
  isActive: {
    type: Boolean,
    default: true,
    index: true
  },
  isClockedIn: {
    type: Boolean,
    default: false
  },
  lastClockIn: {
    type: Date,
    default: null
  },
  lastClockOut: {
    type: Date,
    default: null
  },
  totalHours: {
    type: Number,
    default: 0
  },
  locationId: {
    type: String,
    default: 'main',
    index: true
  },
  createdAt: {
    type: Date,
    default: Date.now
  },
  updatedAt: {
    type: Date,
    default: Date.now
  }
}, {
  timestamps: true
});

// Compound index for name + PIN authentication
employeeSchema.index({ name: 1, pin: 1 });

// Method to check if employee is manager or admin
employeeSchema.methods.isManager = function() {
  return this.role === 'manager' || this.role === 'admin';
};

employeeSchema.methods.isAdmin = function() {
  return this.role === 'admin';
};

module.exports = mongoose.model('Employee', employeeSchema);
