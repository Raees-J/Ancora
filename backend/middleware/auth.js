const jwt = require('jsonwebtoken');
const Employee = require('../models/Employee');

// Protect routes - verify JWT token
const protect = async (req, res, next) => {
  let token;

  if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
    try {
      // Get token from header
      token = req.headers.authorization.split(' ')[1];

      // Verify token
      const decoded = jwt.verify(token, process.env.JWT_SECRET);

      // Get employee from token
      req.employee = await Employee.findById(decoded.id).select('-pin');

      if (!req.employee) {
        return res.status(401).json({ message: 'Not authorized, employee not found' });
      }

      if (!req.employee.isActive) {
        return res.status(401).json({ message: 'Not authorized, employee is inactive' });
      }

      next();
    } catch (error) {
      console.error(error);
      return res.status(401).json({ message: 'Not authorized, token failed' });
    }
  }

  if (!token) {
    return res.status(401).json({ message: 'Not authorized, no token' });
  }
};

// Manager only access
const managerOnly = (req, res, next) => {
  if (req.employee && req.employee.isManager()) {
    next();
  } else {
    res.status(403).json({ message: 'Access denied. Manager role required.' });
  }
};

// Admin only access
const adminOnly = (req, res, next) => {
  if (req.employee && req.employee.isAdmin()) {
    next();
  } else {
    res.status(403).json({ message: 'Access denied. Admin role required.' });
  }
};

module.exports = { protect, managerOnly, adminOnly };
