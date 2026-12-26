// In-memory demo data for Trips, Fuel Receipts, Incidents, and Maintenance Schedule
const SAMPLE_IMAGE_URL =
  "https://placehold.co/600x800/png?text=Hoa+don+nhien+lieu";

const trips = [
  {
    id: "trip-001",
    driverName: "Nguyễn Văn Minh",
    vehiclePlate: "51D-123.45",
    route: "TP.HCM - Bình Dương",
    status: "Đang thực hiện",
    scheduledAt: "2026-11-30T08:00:00.000Z",
    currentKm: 125430,
    startKm: 125430,
    endKm: null,
    originAddress: "Kho Thủ Đức, TP.HCM",
    destinationAddress: "KCN VSIP 1, Bình Dương",
    goodsType: "Hàng tiêu dùng",
    goodsCode: "HH-2026-001",
    weight: 4.5
  },
  {
    id: "trip-002",
    driverName: "Nguyễn Văn Minh",
    vehiclePlate: "51D-123.45",
    route: "TP.HCM - Đồng Nai",
    status: "Chờ khởi hành",
    scheduledAt: "2026-12-01T07:30:00.000Z",
    currentKm: 125430,
    startKm: null,
    endKm: null,
    originAddress: "Cảng Cát Lái, TP.HCM",
    destinationAddress: "KCN Amata, Biên Hòa, Đồng Nai",
    goodsType: "Vật tư công nghiệp",
    goodsCode: "HH-2026-002",
    weight: 6.0
  }
];

const fuelReceipts = [
  {
    id: "fuel-001",
    tripId: "trip-001",
    liters: 42,
    amount: 1050000,
    imageUrl: SAMPLE_IMAGE_URL,
    submittedAt: "2026-11-29T09:00:00.000Z"
  }
];

const incidents = [];

const maintenanceSchedule = [
  {
    id: "maintenance-001",
    vehiclePlate: "51D-123.45",
    title: "Thay nhớt động cơ",
    dueDate: "2026-12-05T00:00:00.000Z",
    dueKm: 126000,
    status: "Sắp đến hạn"
  },
  {
    id: "maintenance-002",
    vehiclePlate: "51D-123.45",
    title: "Kiểm tra phanh",
    dueDate: "2027-01-10T00:00:00.000Z",
    dueKm: 128000,
    status: "Đã lên lịch"
  }
];

module.exports = {
  SAMPLE_IMAGE_URL,
  trips,
  fuelReceipts,
  incidents,
  maintenanceSchedule
};
