const express = require('express');
const syncController = require('../controllers/sync.controller');
const { authenticate } = require('../middleware/auth.middleware');

const router = express.Router();

router.post('/backup', authenticate, syncController.backup);
router.get('/restore', authenticate, syncController.restore);

module.exports = router;
