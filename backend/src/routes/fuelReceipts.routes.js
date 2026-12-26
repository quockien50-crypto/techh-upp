const router = require("express").Router();
const { fuelReceipts, SAMPLE_IMAGE_URL } = require("../data/fleetData");
const { parseMultipart } = require("../middleware/upload.middleware");

// Lấy danh sách phiếu nhiên liệu
router.get("/", (_req, res) => {
  res.json({ status: "success", data: fuelReceipts });
});

// Tạo hoặc khôi phục phiếu nhiên liệu (hỗ trợ cả multipart/form-data và JSON)
router.post("/", parseMultipart, (req, res) => {
  const body = req.body || {};
  const tripId = String(body.tripId || "").trim();
  const liters = Number(body.liters);
  const amount = Number(body.amount);

  if (!tripId || Number.isNaN(liters) || liters <= 0 || Number.isNaN(amount) || amount <= 0) {
    return res.status(400).json({ message: "Dữ liệu phiếu nhiên liệu không hợp lệ" });
  }

  let imageUrl = body.imageUrl || SAMPLE_IMAGE_URL;
  if (req.file) {
    imageUrl = `${req.protocol}://${req.get("host")}/uploads/${req.file.filename}`;
  }

  const receipt = {
    id: body.id || `fuel-${Date.now()}`,
    tripId,
    liters,
    amount,
    imageUrl,
    submittedAt: body.submittedAt || new Date().toISOString()
  };

  // Tránh trùng ID khi khôi phục
  const existingIndex = fuelReceipts.findIndex(item => item.id === receipt.id);
  if (existingIndex !== -1) {
    fuelReceipts[existingIndex] = receipt;
  } else {
    fuelReceipts.unshift(receipt);
  }

  res.status(201).json({ status: "success", data: receipt });
});

// Xóa phiếu nhiên liệu
router.delete("/:id", (req, res) => {
  const index = fuelReceipts.findIndex(item => item.id === req.params.id);
  if (index === -1) {
    return res.status(404).json({ message: "Không tìm thấy phiếu nhiên liệu" });
  }
  fuelReceipts.splice(index, 1);
  res.json({ status: "success", deleted: true });
});

module.exports = router;
