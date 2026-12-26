const router = require("express").Router();
const { trips } = require("../data/fleetData");

// Lấy danh sách chuyến đi được phân công
router.get("/assigned", (_req, res) => {
  res.json({ status: "success", data: trips });
});

router.get("/", (_req, res) => {
  res.json({ status: "success", data: trips });
});

// Tạo chuyến đi mới
router.post("/", (req, res) => {
  const body = req.body || {};
  const newTrip = {
    id: body.id || `trip-${Date.now()}`,
    driverName: body.driverName || "Nguyễn Văn Minh",
    vehiclePlate: body.vehiclePlate || "51D-123.45",
    route: body.route || "Chưa rõ tuyến",
    status: body.status || "Chờ khởi hành",
    scheduledAt: body.scheduledAt || new Date().toISOString(),
    currentKm: Number(body.currentKm ?? 0),
    startKm: body.startKm != null ? Number(body.startKm) : null,
    endKm: body.endKm != null ? Number(body.endKm) : null,
    originAddress: body.originAddress ?? null,
    destinationAddress: body.destinationAddress ?? null,
    goodsType: body.goodsType ?? null,
    goodsCode: body.goodsCode ?? null,
    weight: body.weight != null ? Number(body.weight) : null
  };

  trips.unshift(newTrip);
  res.status(201).json({ status: "success", data: newTrip });
});

// Cập nhật số km và trạng thái chuyến đi
router.patch("/:id/km", (req, res) => {
  const index = trips.findIndex(t => t.id === req.params.id);
  if (index === -1) {
    return res.status(404).json({ message: `Không tìm thấy chuyến đi ${req.params.id}` });
  }

  const current = trips[index];
  const { currentKm, startKm, endKm, status } = req.body || {};

  const updated = {
    ...current,
    currentKm: currentKm != null ? Number(currentKm) : current.currentKm,
    startKm: startKm != null ? Number(startKm) : current.startKm,
    endKm: endKm != null ? Number(endKm) : current.endKm,
    status: status != null ? String(status) : current.status
  };

  trips[index] = updated;
  res.json({ status: "success", data: updated });
});

module.exports = router;
