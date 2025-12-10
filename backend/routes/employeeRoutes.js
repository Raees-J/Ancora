const express = require('express');
const {
  getEmployees,
  getEmployee,
  createEmployee,
  updateEmployee,
  deleteEmployee
} = require('../controllers/employeeController');
const { protect, managerOnly, adminOnly } = require('../middleware/auth');

const router = express.Router();

router.get('/', protect, managerOnly, getEmployees);
router.get('/:id', protect, managerOnly, getEmployee);
router.post('/', protect, adminOnly, createEmployee);
router.put('/:id', protect, adminOnly, updateEmployee);
router.delete('/:id', protect, adminOnly, deleteEmployee);

module.exports = router;
