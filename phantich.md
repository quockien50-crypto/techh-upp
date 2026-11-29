# PHÂN TÍCH HỆ THỐNG - MỐC TUẦN 9

**Môn học:** INT4211 - Lập trình trên các thiết bị di động  
**Đề tài:** Đề 10 - Hệ thống quản lý đội xe và bảo dưỡng cho doanh nghiệp vận tải  
**Nhóm:** tech up  
**GitHub:** `https://github.com/quockien50-crypto/techh-upp.git`

---

## 1. Thành viên nhóm và phân công công việc

| STT | Họ và tên | MSSV | Công việc phụ trách |
| :---: | :--- | :---: | :--- |
| 1 | Bành Kiến Quốc | 241A010260 | **App Admin (Android - Java + XML):**<br>- Làm các màn hình quản lý xe, giấy tờ xe, tài xế và xếp chuyến.<br>- Làm phần lịch bảo dưỡng, theo dõi nhiên liệu và màn hình cảnh báo (giấy tờ còn dưới 30 ngày, xe ăn dầu quá 20%).<br>- Vẽ biểu đồ chi phí bằng MPAndroidChart.<br>- Gọi API bằng Retrofit 2 + Gson, xử lý đủ 3 trạng thái loading / thành công / mất mạng. |
| 2 | Nguyễn Duy | 241A010473 | **App Client cho tài xế (Flutter - Dart):**<br>- Làm màn hình đăng nhập (lưu JWT bằng `shared_preferences`), khung điều hướng chính (`NavigationBar` + `Navigator`).<br>- Làm màn hình xem xe được giao, nhận chuyến và nhập số km đầu/cuối chuyến.<br>- Làm form nhập phiếu đổ dầu (chụp ảnh hóa đơn) và form báo sự cố (lấy tọa độ GPS + chụp ảnh), có chặn nhập thiếu bằng `Form` + `validator`.<br>- Làm màn hình xem lịch bảo dưỡng, thống kê tháng cá nhân và gọi API bằng `dio`. |
| 3 | Nguyễn Ngọc Sang | 241A010888 | **Backend (Node.js + Express) & Deploy:**<br>- Viết toàn bộ REST API theo đúng phương thức HTTP và mã lỗi.<br>- Làm đăng nhập JWT, mã hóa mật khẩu bằng `bcrypt` và chặn phân quyền (`QUAN_LY` / `TAI_XE`) ngay ở server.<br>- Cấu hình upload ảnh hóa đơn, giấy tờ, sự cố lên Supabase Storage.<br>- Deploy backend lên Render chạy được trước tuần 11 và viết file tài liệu `api.md` (hoặc Postman). |
| 4 | Hà Quang Minh | 241A010018 | **Database (PostgreSQL - Supabase) & Nghiệp vụ chính:**<br>- Thiết kế 9 bảng trên Supabase, viết sẵn `schema.sql` và `seed.sql` (đủ dữ liệu mẫu theo đề).<br>- Viết câu SQL dùng hàm `LAG` tính mức tiêu hao lít/100 km giữa 2 lần đổ dầu liên tiếp và lọc xe vượt ngưỡng 20%.<br>- Viết logic tính mốc bảo dưỡng tiếp theo (so sánh cả số km lẫn thời gian, cái nào tới trước thì báo trước).<br>- Tổng hợp báo cáo PDF cuối kỳ cho nhóm. |

---

## 2. Sơ đồ Use Case tổng thể

Hệ thống có 2 nhóm người dùng chính, cả hai app đều đọc/ghi chung một cơ sở dữ liệu PostgreSQL trên Supabase thông qua API:

- **Tài xế (`TAI_XE` - dùng app Flutter):** đăng nhập xem hôm nay chạy xe nào, nhận chuyến và ghi số km đầu/cuối, nhập phiếu đổ dầu, báo sự cố dọc đường, xem lịch bảo dưỡng xe mình chạy và xem tổng chuyến/km trong tháng.
- **Quản lý đội xe (`QUAN_LY` - dùng app Android):** quản lý danh sách xe, giấy tờ, tài xế, phân công chuyến, ghi nhận bảo dưỡng, theo dõi tiêu hao dầu, xử lý sự cố tài xế gửi lên và xem biểu đồ chi phí.

```mermaid
flowchart LR
    subgraph Actors["Tác nhân"]
        TX["Tài xế\n(TAI_XE)"]
        QL["Quản lý đội xe\n(QUAN_LY)"]
    end

    subgraph System["Quản lý đội xe & bảo dưỡng"]
        UC01["UC01: Đăng nhập"]
        UC02["UC02: Xem xe được giao & nhận chuyến"]
        UC03["UC03: Ghi km đầu / cuối chuyến"]
        UC04["UC04: Nhập phiếu đổ dầu"]
        UC05["UC05: Báo sự cố (GPS + ảnh)"]
        UC06["UC06: Xem lịch bảo dưỡng & thống kê tháng"]
        UC07["UC07: Quản lý xe, giấy tờ và tài xế"]
        UC08["UC08: Phân công chuyến & xử lý sự cố"]
        UC09["UC09: Lập kế hoạch & ghi nhận bảo dưỡng"]
        UC10["UC10: Xem cảnh báo & biểu đồ chi phí"]
    end

    TX --> UC01
    TX --> UC02
    TX --> UC03
    TX --> UC04
    TX --> UC05
    TX --> UC06

    QL --> UC01
    QL --> UC07
    QL --> UC08
    QL --> UC09
    QL --> UC10
```

---

## 3. Phân tích ứng dụng Tài xế (Flutter Client)

Phần này nằm trong nhánh/thư mục `client-flutter/`. Hiện tại nhóm đang dựng giao diện và chạy thử bằng dữ liệu giả (mock data) trên máy ảo Android trước, khi Backend deploy xong lên Render thì chỉ cần đổi công tắc gọi API thật qua `dio`.

```mermaid
flowchart LR
    TX["Tài xế"]

    subgraph FlutterApp["App Tài xế (Flutter)"]
        F01["F01: Đăng nhập"]
        F02["F02: Xem xe & danh sách chuyến"]
        F03["F03: Cập nhật km đầu / cuối"]
        F04["F04: Nhập phiếu nhiên liệu"]
        F05["F05: Gửi báo cáo sự cố"]
        F06["F06: Xem lịch bảo dưỡng xe"]
        F07["F07: Xem thống kê cá nhân"]
    end

    TX --> F01
    TX --> F02
    TX --> F03
    TX --> F04
    TX --> F05
    TX --> F06
    TX --> F07
```

### Danh sách API dự kiến gọi từ Flutter

Các request sau khi đăng nhập đều gửi kèm header `Authorization: Bearer <token>` thông qua Interceptor của `dio`.

| Chức năng | Endpoint | Dữ liệu & xử lý | Trạng thái tuần 9 |
| :--- | :--- | :--- | :--- |
| **F01 - Đăng nhập** | `POST /auth/dang-nhap` | Gửi `email`, `matKhau`. Trả về `token` và thông tin tài khoản. Chỉ cho vào app nếu `vaiTro = TAI_XE`. | Đang làm UI & `ApiService` |
| **F02 - Danh sách chuyến** | `GET /tai-xe/toi/chuyen` | Lấy thông tin xe phân công hôm nay và các chuyến (`CHO_NHAN`, `DANG_CHAY`, `HOAN_THANH`) đổ vào `ListView.builder`. | Đang dựng giao diện (mock) |
| **F03 - Nhật ký chuyến** | `PATCH /chuyen-xe/:id` | Gửi `km_dau` lúc bắt đầu và `km_cuoi` lúc xong chuyến. Server kiểm tra `km_cuoi > km_dau` rồi cộng vào `xe.so_km_hien_tai`. | Đang dựng giao diện (mock) |
| **F04 - Phiếu đổ dầu** | `POST /phieu-nhien-lieu` | Gửi form-data gồm `xe_id`, `so_lit`, `so_tien`, `so_km` và file ảnh hóa đơn. Server đẩy ảnh lên Supabase Storage rồi tính lít/100 km. | Đang dựng form + camera |
| **F05 - Báo sự cố** | `POST /su-co` | Gửi `chuyen_xe_id`, `loai`, `mo_ta`, `vi_do`, `kinh_do` (lấy bằng `geolocator`) kèm ảnh chụp hiện trường. | Đang dựng form + GPS |
| **F06 - Lịch bảo dưỡng** | `GET /xe/:id/lich-bao-duong` | Lấy các hạng mục bảo dưỡng sắp tới của xe tài xế đang chạy (tính theo km hoặc ngày). | Chờ API từ backend |
| **F07 - Thống kê tháng** | `GET /tai-xe/toi/thong-ke?thang=YYYY-MM` | Trả về số chuyến đã chạy, tổng km trong tháng và danh sách phiếu dầu đã nộp. | Chờ API từ backend |

### Mô tả chi tiết các luồng chính bên Flutter

- **F01 - Đăng nhập:** Tài xế nhập email và mật khẩu. App kiểm tra không cho bỏ trống rồi gọi API. Nếu đúng tài khoản `TAI_XE` thì lưu token vào `shared_preferences` và chuyển vào màn hình chính. Nhập sai hoặc dùng tài khoản quản lý để vào thì hiện `SnackBar` báo lỗi.
- **F02 - Xem xe và chuyến được giao:** Mở trang chủ sẽ thấy thẻ thông tin xe mình chạy hôm nay và danh sách các chuyến bên dưới. Lúc đang tải có vòng xoay `CircularProgressIndicator`; rớt mạng thì hiện chữ báo lỗi kèm nút "Thử lại" chứ không để trắng màn hình.
- **F03 - Ghi km đầu/cuối chuyến:** Bấm vào 1 chuyến để mở trang chi tiết. Trước khi đi nhập `km_dau` bấm bắt đầu; tới nơi nhập `km_cuoi` bấm kết thúc. App chặn luôn nếu nhập chữ hoặc `km_cuoi` nhỏ hơn hoặc bằng `km_dau`. Cập nhật xong sẽ trả `true` về màn hình trước qua `Navigator.pop` để tự load lại danh sách.
- **F04 - Nhập phiếu đổ nhiên liệu:** Tài xế điền số lít, số tiền, số km trên đồng hồ và bấm nút mở camera (`image_picker`) chụp hóa đơn. Có ảnh xem trước ngay trên màn hình, thiếu thông tin hoặc chưa chụp ảnh thì không cho bấm gửi.
- **F05 - Báo cáo sự cố:** Chọn loại sự cố (hỏng hóc, tai nạn, kẹt đường), gõ mô tả, bấm lấy tọa độ GPS hiện tại (`geolocator`) và chụp ảnh hiện trường. Gửi xong sự cố nằm ở trạng thái `MOI` để bên App Admin thấy ngay.
- **F06 - Xem lịch bảo dưỡng:** Tài xế xem được xe mình đang chạy còn bao nhiêu km hoặc bao nhiêu ngày nữa tới đợt thay nhớt, kiểm tra phanh... Hạng mục nào quá hạn thì tô màu đỏ cho dễ thấy.
- **F07 - Thống kê cá nhân:** Xem nhanh tháng này chạy được bao nhiêu chuyến, tổng bao nhiêu km. Bên dưới có lịch sử phiếu dầu đã gửi (load ảnh qua `Image.network` có `loadingBuilder` và `errorBuilder`), cho phép xóa phiếu bị nhập nhầm kèm hộp thoại xác nhận và `SnackBar` có nút Hoàn tác.

**Lưu ý kỹ thuật bên Flutter:**
- Luôn kiểm tra `if (!mounted) return;` sau `await` trước khi gọi `setState` hoặc dùng `context`.
- Đặt timeout cho `dio` là 90 giây vì Render bản free hay bị ngủ sau 15 phút không gọi.
- Khi server trả `401` (hết hạn token) thì tự xóa token và đá về trang đăng nhập.

---

## 4. Phân tích ứng dụng Quản trị (Admin Android)

Phần này viết bằng Java + XML trên Android Studio (`admin-android/`), dùng cho quản lý đội xe và điều phối viên. Hiện tại nhóm đang khởi tạo project và cấu hình Retrofit 2.

```mermaid
flowchart LR
    QL["Quản lý đội xe"]

    subgraph AndroidApp["App Quản trị (Android Java)"]
        A01["A01: Đăng nhập & phân quyền"]
        A02["A02: Quản lý đội xe"]
        A03["A03: Giấy tờ xe & cảnh báo 30 ngày"]
        A04["A04: Quản lý tài xế & xếp chuyến"]
        A05["A05: Kế hoạch & ghi nhận bảo dưỡng"]
        A06["A06: Theo dõi nhiên liệu & cảnh báo >20%"]
        A07["A07: Xem & xử lý sự cố"]
        A08["A08: Báo cáo chi phí (biểu đồ)"]
    end

    QL --> A01
    QL --> A02
    QL --> A03
    QL --> A04
    QL --> A05
    QL --> A06
    QL --> A07
    QL --> A08
```

### Danh sách API dự kiến gọi từ Android

| Chức năng | Endpoint | Dữ liệu & xử lý | Trạng thái tuần 9 |
| :--- | :--- | :--- | :--- |
| **A01 - Đăng nhập** | `POST /auth/dang-nhap` | Lưu JWT vào `SharedPreferences`. Chặn không cho tài khoản `TAI_XE` đăng nhập vào app này. | Đang dựng khung Retrofit |
| **A02 - Quản lý xe** | `GET/POST /xe`, `PATCH/DELETE /xe/:id` | Hiện danh sách bằng `RecyclerView`, thêm/sửa thông tin xe, xóa phải có `AlertDialog` hỏi lại. | Chưa nối API |
| **A03 - Giấy tờ xe** | `GET /canh-bao/giay-to?truoc=30`, `POST /giay-to-xe` | Lọc danh sách đăng kiểm, bảo hiểm, phù hiệu sắp hết hạn trong 30 ngày để gia hạn. | Chưa nối API |
| **A04 - Tài xế & chuyến** | `GET/POST /tai-xe`, `POST /chuyen-xe` | Quản lý bằng lái, hạn GPLX; chọn xe rảnh và tài xế để tạo chuyến mới. | Chưa nối API |
| **A05 - Bảo dưỡng** | `GET /canh-bao/bao-duong`, `POST /lan-bao-duong` | Xem xe nào sắp tới hạn bảo dưỡng và nhập phiếu ghi nhận (chi phí, gara, số km) sau khi làm xong. | Chưa nối API |
| **A06 - Nhiên liệu** | `GET /bao-cao/tieu-hao`, `POST /phieu-nhien-lieu` | Xem mức tiêu hao lít/100 km từng xe và danh sách xe bị gắn cờ ăn dầu quá 20%. | Chưa nối API |
| **A07 - Xử lý sự cố** | `GET /su-co`, `PATCH /su-co/:id` | Đọc báo cáo sự cố (mô tả, GPS, ảnh) do tài xế gửi và chuyển trạng thái `DANG_XU_LY` / `DA_XU_LY`. | Chưa nối API |
| **A08 - Báo cáo biểu đồ** | `GET /bao-cao/chi-phi`, `GET /bao-cao/su-co` | Vẽ biểu đồ cột/đường bằng `MPAndroidChart` thống kê tiền dầu, tiền sửa xe, ngày nằm bãi. | Chưa nối API |

### Mô tả chi tiết các luồng chính bên Android Admin

- **A01 - Đăng nhập và phân quyền:** Quản lý hoặc điều phối viên đăng nhập bằng email/mật khẩu. App lưu token, hiển thị menu theo đúng vai trò. Nếu token hết hạn (`401`) thì tự đăng xuất.
- **A02 - Quản lý đội xe:** Hiển thị toàn bộ đầu xe kèm trạng thái (`SAN_SANG`, `DANG_CHAY`, `BAO_DUONG`) bằng `RecyclerView`. Form thêm/sửa có kiểm tra biển số không trùng, tải trọng dương và không bị mất chữ đang gõ khi xoay ngang màn hình. Xóa xe bắt buộc hiện hộp thoại xác nhận; nếu xe đang chạy chuyến thì server trả lỗi không cho xóa.
- **A03 - Cảnh báo giấy tờ xe:** Mở tab cảnh báo để xem danh sách xe sắp hết hạn đăng kiểm, bảo hiểm, phù hiệu trong 30 ngày tới. Khi đi đăng kiểm về thì nhập bản ghi mới để cập nhật hạn.
- **A04 - Quản lý tài xế và phân công:** Lưu thông tin số GPLX, hạng bằng và ngày hết hạn. Khi tạo chuyến mới chỉ cho chọn xe đang rảnh và tài xế còn hạn GPLX. Tạo xong chuyến sẽ đẩy xuống database và hiện ngay bên app Flutter của tài xế.
- **A05 - Kế hoạch và ghi nhận bảo dưỡng:** Xem các xe gần chạm mốc km hoặc mốc tháng bảo dưỡng. Khi xe bảo dưỡng xong, quản lý nhập ngày, số km thực tế, chi phí và tên gara để hệ thống tính lại chu kỳ cho đợt sau.
- **A06 - Theo dõi nhiên liệu:** Chọn từng xe và khoảng ngày để xem lịch sử đổ dầu, mức tiêu hao từng chặng. Những xe có lần đổ gần nhất vượt quá 20% mức trung bình của chính nó sẽ được lọc riêng ra danh sách cảnh báo.
- **A07 - Xử lý sự cố:** Xem danh sách sự cố từ mới nhất, bấm vào xem ảnh hiện trường và tọa độ GPS, sau đó đổi trạng thái xử lý để lưu lại tiến độ.
- **A08 - Báo cáo biểu đồ:** Chọn tháng hoặc khoảng ngày cần xem, app gọi API lấy số liệu tổng hợp rồi vẽ biểu đồ chi phí theo từng xe (nhiên liệu + bảo dưỡng) và thống kê loại sự cố hay gặp.

---

## 5. Sơ đồ cơ sở dữ liệu (ERD)

Nhóm thiết kế **9 bảng** trên PostgreSQL (Supabase), đủ khóa ngoại và các ràng buộc `NOT NULL`, `UNIQUE`:

```mermaid
erDiagram
    nguoi_dung ||--o| tai_xe : lien_ket
    xe ||--o{ giay_to_xe : co
    xe ||--o{ lan_bao_duong : lich_su
    muc_bao_duong ||--o{ lan_bao_duong : hang_muc
    xe ||--o{ chuyen_xe : chay
    tai_xe ||--o{ chuyen_xe : lai
    xe ||--o{ phieu_nhien_lieu : do_dau
    tai_xe ||--o{ phieu_nhien_lieu : nhap
    chuyen_xe ||--o{ su_co : phat_sinh

    nguoi_dung {
        int id PK
        varchar email UK
        varchar mat_khau_hash
        varchar ho_ten
        varchar sdt
        varchar vai_tro
    }

    tai_xe {
        int id PK
        int nguoi_dung_id FK
        varchar ho_ten
        varchar so_gplx UK
        varchar hang_gplx
        date han_gplx
        varchar sdt
    }

    xe {
        int id PK
        varchar bien_so UK
        varchar loai_xe
        numeric tai_trong
        int nam_sx
        int so_km_hien_tai
        varchar trang_thai
    }

    giay_to_xe {
        int id PK
        int xe_id FK
        varchar loai
        varchar so_hieu
        date ngay_cap
        date ngay_het_han
        text anh_url
    }

    muc_bao_duong {
        int id PK
        varchar ten_hang_muc
        int chu_ky_km
        int chu_ky_thang
    }

    lan_bao_duong {
        int id PK
        int xe_id FK
        int muc_id FK
        date ngay
        int so_km
        numeric chi_phi
        varchar gara
        text ghi_chu
    }

    chuyen_xe {
        int id PK
        int xe_id FK
        int tai_xe_id FK
        varchar diem_di
        varchar diem_den
        timestamp bat_dau
        timestamp ket_thuc
        int km_dau
        int km_cuoi
        varchar trang_thai
    }

    phieu_nhien_lieu {
        int id PK
        int xe_id FK
        int tai_xe_id FK
        timestamp ngay
        numeric so_lit
        numeric so_tien
        int so_km
        text anh_hoa_don
    }

    su_co {
        int id PK
        int chuyen_xe_id FK
        varchar loai
        text mo_ta
        text anh_url
        double vi_do
        double kinh_do
        timestamp thoi_diem
        varchar trang_thai_xu_ly
    }
```

Gom nhóm các bảng:
- **Tài khoản & nhân sự:** `nguoi_dung`, `tai_xe`.
- **Xe & giấy tờ:** `xe`, `giay_to_xe`.
- **Bảo dưỡng:** `muc_bao_duong`, `lan_bao_duong`.
- **Chạy chuyến, dầu & sự cố:** `chuyen_xe`, `phieu_nhien_lieu`, `su_co`.

---

## 6. Cách xử lý các phần kỹ thuật chính

### 6.1. Tính mức tiêu hao nhiên liệu và bắt xe ăn dầu bất thường
Thay vì kéo hết phiếu dầu về app rồi mới cộng trừ, nhóm xử lý thẳng trong PostgreSQL bằng hàm cửa sổ `LAG`:
- Dùng `LAG(so_km) OVER (PARTITION BY xe_id ORDER BY ngay, id)` để lấy số km của lần đổ ngay trước đó trên cùng một xe.
- Với các dòng có `so_km > so_km_truoc`, tính mức tiêu hao chặng đó theo công thức:

$$
\text{Tiêu hao (lít/100 km)} = \frac{\text{so\_lit}}{\text{so\_km} - \text{so\_km\_truoc}} \times 100
$$

- Tiếp theo tính mức tiêu hao trung bình các lần trước của chính xe đó. Nếu lần đổ mới nhất cao hơn mức trung bình trên **20%** thì trả cờ cảnh báo về App Admin.

### 6.2. Tính mốc bảo dưỡng (theo km và theo thời gian)
Mỗi hạng mục trong `muc_bao_duong` đều có cả `chu_ky_km` (ví dụ 10.000 km) và `chu_ky_thang` (ví dụ 6 tháng).
- Dựa vào lần bảo dưỡng gần nhất của cặp `(xe_id, muc_id)` trong `lan_bao_duong`:
  - Mốc km tiếp theo: `so_km_lan_cuoi + chu_ky_km` (đem so với `xe.so_km_hien_tai`).
  - Mốc ngày tiếp theo: `ngay_lan_cuoi + chu_ky_thang` tháng (đem so với ngày hiện tại).
- Điều kiện nào chạm trước thì cảnh báo theo điều kiện đó (ví dụ còn dưới 1.000 km hoặc còn dưới 15 ngày sẽ đưa lên danh sách nhắc bảo dưỡng).

### 6.3. Bảo mật, phân quyền và transaction
- Mật khẩu băm bằng `bcrypt` trước khi lưu, các API không bao giờ trả cột `mat_khau_hash` về client.
- Câu lệnh SQL viết bằng thư viện `pg` đều dùng tham số `$1, $2` chứ không cộng chuỗi.
- Kiểm tra vai trò bằng middleware JWT ở Backend, tài khoản `TAI_XE` gọi API của `QUAN_LY` sẽ bị chặn trả mã `403`.
- Khi tài xế bấm kết thúc chuyến (`PATCH /chuyen-xe/:id`), Backend bọc trong `BEGIN ... COMMIT` (transaction) để vừa đổi trạng thái chuyến, vừa lưu `km_cuoi`, vừa cập nhật `xe.so_km_hien_tai` cho khớp nhau; có lỗi thì `ROLLBACK`.

### 6.4. Lưu ý lúc triển khai
- **Kết nối DB từ Render:** Dùng chuỗi **Connection pooler (Session mode, cổng 5432)** của Supabase chứ không dùng Direct connection để tránh lỗi IPv6 trên Render.
- **Lưu ảnh:** Upload ảnh hóa đơn, giấy tờ, sự cố lên **Supabase Storage**, chỉ lưu đường link ảnh vào bảng PostgreSQL.
- **GitHub:** Dùng chung 1 repo chia 3 nhánh/thư mục (`admin-android/`, `client-flutter/`, `backend/`), thêm `.env` vào `.gitignore` từ đầu để không lộ key Supabase và mỗi thành viên tự commit bằng tài khoản riêng.