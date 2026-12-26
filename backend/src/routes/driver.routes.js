const router = require("express").Router();
const { authenticate, authorize } = require("../middleware/auth.middleware");

router.get("/profile", authenticate, authorize("driver"), (req, res) => {
  res.json({ message: "Driver profile", account: req.user });
});

module.exports = router;