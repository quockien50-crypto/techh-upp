const router = require("express").Router();
const { incidents, SAMPLE_IMAGE_URL } = require("../data/fleetData");
const { parseMultipart } = require("../middleware/upload.middleware");

// Lấy danh sách báo cáo sự cố
router.get("/", (_req, res) => {
  res.json({ status: "success", data: incidents });
});

// Gửi báo cáo sự cố mới (hỗ trợ multipart/form-data có ảnh và JSON)
router.post("/", parseMultipart, (req, res) => {
  const body = req.body || {};
  const tripId = String(body.tripId || "").trim();
  const incidentType = String(body.incidentType || "").trim();
  const description = String(body.description || "").trim();

  if (!tripId || !incidentType || !description) {
    return res.status(400).json({ message: "Vui lòng nhập đầy đủ thông tin sự cố" });
  }

  let imageUrl = body.imageUrl || null;
  if (req.file) {
    imageUrl = `${req.protocol}://${req.get("host")}/uploads/${req.file.filename}`;
  } else if (body.hasImage === "true") {
    imageUrl = SAMPLE_IMAGE_URL;
  }

  const incident = {
    id: `incident-${Date.now()}`,
    tripId,
    incidentType,
    description,
    latitude: body.latitude != null && body.latitude !== "" ? Number(body.latitude) : null,
    longitude: body.longitude != null && body.longitude !== "" ? Number(body.longitude) : null,
    imageUrl,
    status: "Đã tiếp nhận",
    message: "Sự cố đã được gửi đến điều phối viên",
    submittedAt: new Date().toISOString()
  };

  incidents.unshift(incident);
  res.status(201).json({ status: "success", data: incident });
});

module.exports = router;
