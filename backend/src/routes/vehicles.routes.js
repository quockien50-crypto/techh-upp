
const router = require("express").Router();
const vehicles = require("../data/vehicles");

// Lấy danh sách toàn bộ xe
router.get("/", (req, res) => {
  res.json({
    total: vehicles.length,
    vehicles: vehicles
  });
});

// Tìm xe theo ID
router.get("/:id", (req, res) => {
  const vehicle = vehicles.find(
    item => item.id === Number(req.params.id)
  );

  if (!vehicle) {
    return res.status(404).json({
      message: "Không tìm thấy phương tiện"
    });
  }

  res.json(vehicle);
});

module.exports = router;
