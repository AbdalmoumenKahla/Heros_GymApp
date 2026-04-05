const router = require('express').Router();
const ctrl = require('../controllers/programs');
const auth = require('../middlewares/auth');

router.use(auth);

router.post('/', ctrl.createProgram);
router.get('/', ctrl.getPrograms);
router.delete('/:id', ctrl.deleteProgram);

module.exports = router;