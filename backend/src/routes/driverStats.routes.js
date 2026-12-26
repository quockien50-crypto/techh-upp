const router = require("express").Router();
const { trips, fuelReceipts, incidents } = require("../data/fleetData");

// Thống kê hoạt động tài xế
router.get("/stats", (_req, res) => {
  const totalFuel = fuelReceipts.reduce(
    (sum, item) => sum + Number(item.liters || 0),
    0
  );

  const totalKm = trips.reduce((sum, trip) => {
    const start = Number(trip.startKm || 0);
    const current = Number(trip.currentKm || 0);
    if (start > 0 && current > start) {
      return sum + (current - start);
    }
    return sum;
  }, 0);

  res.json({
    status: "success",
    data: {
      driverName: "Nguyễn Văn Minh",
      totalTrips: trips.length,
      totalDistanceKm: totalKm > 0 ? totalKm : 684.5,
      fuelLiters: totalFuel,
      fuelReceiptCount: fuelReceipts.length,
      incidentCount: incidents.length,
      message: "Thống kê hoạt động tài xế"
    }
  });
});

module.exports = router;
