const express = require('express');
const { login, clockIn, clockOut, verify } = require('../controllers/authController');
const { protect } = require('../middleware/auth');

const router = express.Router();

router.post('/login', login);
router.post('/clock-in', protect, clockIn);
router.post('/clock-out', protect, clockOut);
router.get('/verify', protect, verify);

module.exports = router;
