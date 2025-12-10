const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const Employee = require('../models/Employee');

// @desc    Login employee
// @route   POST /api/auth/login
// @access  Public
const login = async (req, res) => {
  try {
    const { name, pin } = req.body;

    // Validation
    if (!name || !pin) {
      return res.status(400).json({ message: 'Please provide name and PIN' });
    }

    // Find employee
    const employee = await Employee.findOne({ name, pin, isActive: true });

    if (!employee) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }

    // Generate token
    const token = jwt.sign(
      { id: employee._id },
      process.env.JWT_SECRET,
      { expiresIn: '8h' }
    );

    res.json({
      token,
      employee: {
        id: employee._id,
        name: employee.name,
        role: employee.role,
        isClockedIn: employee.isClockedIn,
        locationId: employee.locationId
      }
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Clock in
// @route   POST /api/auth/clock-in
// @access  Private
const clockIn = async (req, res) => {
  try {
    const employee = await Employee.findById(req.employee._id);

    if (employee.isClockedIn) {
      return res.status(400).json({ message: 'Already clocked in' });
    }

    employee.isClockedIn = true;
    employee.lastClockIn = new Date();
    await employee.save();

    res.json({ message: 'Clocked in successfully', employee });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Clock out
// @route   POST /api/auth/clock-out
// @access  Private
const clockOut = async (req, res) => {
  try {
    const employee = await Employee.findById(req.employee._id);

    if (!employee.isClockedIn) {
      return res.status(400).json({ message: 'Not clocked in' });
    }

    employee.isClockedIn = false;
    employee.lastClockOut = new Date();

    // Calculate hours worked
    if (employee.lastClockIn) {
      const hoursWorked = (employee.lastClockOut - employee.lastClockIn) / (1000 * 60 * 60);
      employee.totalHours += hoursWorked;
    }

    await employee.save();

    res.json({ message: 'Clocked out successfully', employee });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Verify token
// @route   GET /api/auth/verify
// @access  Private
const verify = async (req, res) => {
  res.json({
    employee: {
      id: req.employee._id,
      name: req.employee.name,
      role: req.employee.role,
      isClockedIn: req.employee.isClockedIn,
      locationId: req.employee.locationId
    }
  });
};

module.exports = { login, clockIn, clockOut, verify };
