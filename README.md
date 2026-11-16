<<<<<<< HEAD
# Backend Node.js + Express — Bài tập tuần 11

## 1. Mục tiêu
- Xây dựng REST API bằng Node.js và Express.
- Đăng ký/đăng nhập người dùng.
- Băm mật khẩu bằng bcryptjs; không lưu mật khẩu dạng văn bản.
- Xác thực bằng JWT.
- Phân quyền phía máy chủ: tài xế (`driver`) không thể truy cập API quản trị (`admin`).
- Triển khai backend lên Render để API truy cập được qua Internet.

## 2. Công nghệ
Node.js 18+, Express, JSON Web Token, bcryptjs, dotenv, CORS và Render.

## 3. Cài đặt và chạy local
```bash
npm install
```
Tạo file `.env` từ `.env.example`, sau đó thay `JWT_SECRET` bằng chuỗi bí mật dài, ngẫu nhiên.

```bash
npm run dev
```
Mặc định API chạy tại `http://localhost:3000`.

## 4. Các API

| Method | Endpoint | Mục đích | Quyền |
|---|---|---|---|
| GET | `/` | Kiểm tra server | Công khai |
| POST | `/api/auth/register` | Tạo tài khoản tài xế | Công khai |
| POST | `/api/auth/login` | Đăng nhập, nhận JWT | Công khai |
| GET | `/api/driver/profile` | Xem hồ sơ tài xế | driver |
| GET | `/api/admin/dashboard` | Trang quản trị | admin |

### Ví dụ đăng ký
POST `/api/auth/register`
```json
{ "username": "taixe01", "password": "MatKhauDemo123" }
```
API công khai chỉ tạo tài khoản `driver`. Không cho phép người dùng tự gửi `role: "admin"` để nâng quyền.

### Ví dụ đăng nhập
POST `/api/auth/login`
```json
{ "username": "taixe01", "password": "MatKhauDemo123" }
```
Sao chép `token` trong kết quả và gửi ở header:
```
Authorization: Bearer <token>
```

## 5. Kiểm tra phân quyền
1. Đăng ký và đăng nhập tài khoản tài xế.
2. Dùng JWT gọi `GET /api/driver/profile`: dự kiến HTTP 200.
3. Dùng chính JWT đó gọi `GET /api/admin/dashboard`: dự kiến HTTP 403.
4. Gọi API bảo vệ mà không có token: dự kiến HTTP 401.

Tài khoản admin không được tạo qua endpoint đăng ký công khai. Khi kết nối cơ sở dữ liệu, cần tạo admin bằng quy trình quản trị đáng tin cậy và lưu mật khẩu đã băm.

## 6. Triển khai trên Render
1. Đưa toàn bộ thư mục dự án lên một GitHub repository.
2. Đăng nhập Render, chọn **New → Web Service**, kết nối repository.
3. Chọn môi trường **Node**.
4. Build Command: `npm install`
5. Start Command: `npm start`
6. Trong **Environment Variables**, thêm:
   - `JWT_SECRET`: chuỗi ngẫu nhiên dài, không dùng giá trị ví dụ.
   - `JWT_EXPIRES_IN`: `2h` (có thể giữ mặc định).
7. Deploy và đợi trạng thái triển khai thành công.
8. Mở URL Render được cấp, ví dụ `https://ten-ung-dung.onrender.com/`. Kết quả mong đợi:
```json
{ "message": "Backend API is running" }
```
9. Dùng Postman/Thunder Client kiểm tra các endpoint ở mục 4 và 5. Lưu URL API cùng ảnh chụp kết quả kiểm thử để nộp.

## 7. Lưu ý quan trọng
- Đây là bản bài tập minh họa dùng mảng trong bộ nhớ, không phải hệ thống production. Dữ liệu người dùng sẽ mất khi tiến trình khởi động lại hoặc deploy lại.
- Muốn dùng thực tế cần kết nối MongoDB/PostgreSQL, kiểm tra dữ liệu đầu vào, giới hạn số lần đăng nhập, cấu hình CORS theo domain, HTTPS và quy trình cấp/thu hồi quyền quản trị.
- Không đưa file `.env` hoặc JWT secret lên GitHub. Chỉ commit `.env.example`.
- Cần kiểm thử lại sau mỗi lần deploy; không ghi rằng API đã hoạt động trên Internet trước khi tự kiểm tra URL Render.

## 8. Checklist trước khi nộp
- [ ] Source code đã push lên GitHub.
- [ ] `.env` không bị push lên GitHub.
- [ ] Render deploy thành công.
- [ ] URL `/` trả về thông báo server đang chạy.
- [ ] Đăng ký/đăng nhập trả về JWT.
- [ ] Tài xế truy cập API tài xế thành công.
- [ ] Tài xế bị từ chối khi truy cập API admin (403).
- [ ] Có URL Render và ảnh chụp kết quả kiểm thử.
=======
# techh-upp
241A010260 - Bành Kiến Quốc - Đã xác nhận tài khoản github 

241A010473 - Nguyễn Duy - Đã xác nhận tải khoản Github

241A010018 - Hà Quang Minh - Đã xác nhận tải khoản Github

241A010888 - Nguyễn ngọc sang - Đã xác nhận tải khoản Github
>>>>>>> 1c0fd69997ccdba9b8fc39ecf3eafcd8fad81b80
