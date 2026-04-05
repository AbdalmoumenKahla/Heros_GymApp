const router = require('express').Router();
const ctrl = require('../controllers/subscriptions');
const auth = require('../middlewares/auth');

router.use(auth);

router.post('/', ctrl.subscribe);
router.get('/', ctrl.getSubscriptions);
router.delete('/:id', ctrl.deleteSubscription);

module.exports = router;