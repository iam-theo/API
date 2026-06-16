const router = require('express').Router();
const passport = require('passport');
const authCtrl = require('../controllers/auth.controller');

router.post('/register', authCtrl.register);
router.post('/refresh', authCtrl.refreshToken);
router.post('/logout', authCtrl.logout);

// Google
router.get('/google', passport.authenticate('google', { scope: ['profile', 'email'] }));
router.get('/google/callback', passport.authenticate('google', { session: false }), authCtrl.loginSuccess);

// GitHub
router.get('/github', passport.authenticate('github', { scope: ['user:email'] }));
router.get('/github/callback', passport.authenticate('github', { session: false }), authCtrl.loginSuccess);

module.exports = router;
