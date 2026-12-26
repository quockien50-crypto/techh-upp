const router = require("express").Router();
const { maintenanceSchedule } = require("../data/fleetData");

// Lấy lịch bảo dưỡng xe
router.get("/schedule", (_req, res) => {
  res.json({ status: "success", data: maintenanceSchedule });
});

module.exports = router;
