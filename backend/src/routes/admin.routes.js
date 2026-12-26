const router = require("express").Router();
const { authenticate, authorize } = require("../middleware/auth.middleware");

router.get("/dashboard", authenticate, authorize("admin"), (req, res) => {
  res.json({ message: "Welcome to the administrator dashboard", account: req.user });
});

module.exports = router;