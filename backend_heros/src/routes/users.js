const router = require('express').Router();
const ctrl = require('../controllers/users');
const auth = require('../middlewares/auth');

router.use(auth);

router.post('/', ctrl.createUser);
router.get('/', ctrl.getUsers);
router.get('/:id', ctrl.getUserById);
router.get('/trainer/:trainer_id/subscribers', ctrl.getSubscribers);
router.put('/:id', ctrl.updateUser);
router.delete('/:id', ctrl.deleteUser);

module.exports = router;