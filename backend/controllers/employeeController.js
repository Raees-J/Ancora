const Employee = require('../models/Employee');

// @desc    Get all employees
// @route   GET /api/employees
// @access  Private (Manager+)
const getEmployees = async (req, res) => {
  try {
    const { locationId, isActive } = req.query;
    
    const filter = {};
    if (locationId) filter.locationId = locationId;
    if (isActive !== undefined) filter.isActive = isActive === 'true';

    const employees = await Employee.find(filter).select('-pin').sort({ name: 1 });
    
    res.json(employees);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Get single employee
// @route   GET /api/employees/:id
// @access  Private (Manager+)
const getEmployee = async (req, res) => {
  try {
    const employee = await Employee.findById(req.params.id).select('-pin');
    
    if (!employee) {
      return res.status(404).json({ message: 'Employee not found' });
    }
    
    res.json(employee);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Create employee
// @route   POST /api/employees
// @access  Private (Admin only)
const createEmployee = async (req, res) => {
  try {
    const { name, pin, role, locationId } = req.body;

    // Validation
    if (!name || !pin) {
      return res.status(400).json({ message: 'Name and PIN are required' });
    }

    if (pin.length !== 4 || !/^\d+$/.test(pin)) {
      return res.status(400).json({ message: 'PIN must be 4 digits' });
    }

    // Check if employee exists
    const existingEmployee = await Employee.findOne({ name, pin });
    if (existingEmployee) {
      return res.status(400).json({ message: 'Employee with this name and PIN already exists' });
    }

    const employee = await Employee.create({
      name,
      pin,
      role: role || 'staff',
      locationId: locationId || 'main'
    });

    res.status(201).json({
      id: employee._id,
      name: employee.name,
      role: employee.role,
      locationId: employee.locationId,
      isActive: employee.isActive
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Update employee
// @route   PUT /api/employees/:id
// @access  Private (Admin only)
const updateEmployee = async (req, res) => {
  try {
    const employee = await Employee.findById(req.params.id);
    
    if (!employee) {
      return res.status(404).json({ message: 'Employee not found' });
    }

    const { name, pin, role, isActive, locationId } = req.body;

    if (name) employee.name = name;
    if (pin) {
      if (pin.length !== 4 || !/^\d+$/.test(pin)) {
        return res.status(400).json({ message: 'PIN must be 4 digits' });
      }
      employee.pin = pin;
    }
    if (role) employee.role = role;
    if (isActive !== undefined) employee.isActive = isActive;
    if (locationId) employee.locationId = locationId;

    await employee.save();

    res.json({
      id: employee._id,
      name: employee.name,
      role: employee.role,
      locationId: employee.locationId,
      isActive: employee.isActive
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Delete employee
// @route   DELETE /api/employees/:id
// @access  Private (Admin only)
const deleteEmployee = async (req, res) => {
  try {
    const employee = await Employee.findById(req.params.id);
    
    if (!employee) {
      return res.status(404).json({ message: 'Employee not found' });
    }

    // Soft delete - just deactivate
    employee.isActive = false;
    await employee.save();

    res.json({ message: 'Employee deactivated' });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

module.exports = {
  getEmployees,
  getEmployee,
  createEmployee,
  updateEmployee,
  deleteEmployee
};
