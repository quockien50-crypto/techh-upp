
# techh-upp
241A010260 - Bành Kiến Quốc - Đã xác nhận tài khoản github 

241A010473 - Nguyễn Duy - Đã xác nhận tải khoản Github

241A010018 - Hà Quang Minh - Đã xác nhận tải khoản Github

241A010888 - Nguyễn ngọc sang - Đã xác nhận tải khoản Github

PHÂN CÔNG VIỆC: 
1. Bành kiến Quốc: Chuyên trách App Admin (Android - Java + XML)
   Phát triển ứng dụng quản lý trên Android: thực hiện các tính năng thêm/sửa/xóa thông tin đội xe, tài xế, và lập kế hoạch bảo dưỡng. 
	Xây dựng màn hình theo dõi nhiên liệu, hệ thống tự động cảnh báo xe hết hạn đăng kiểm/bảo hiểm (trước 30 ngày) và thiết kế báo cáo chi phí có biểu đồ. 
	Gọi API từ Backend bằng Retrofit, đảm bảo xử lý đủ 3 trạng thái giao diện: đang tải, thành công, và lỗi mạng. 
2. Nguyễn Duy:Chuyên trách App Client (Flutter - Dart)
	Phát triển ứng dụng Flutter dành cho tài xế: làm tính năng đăng nhập, nhận chuyến được phân công, và ghi nhật ký hành trình (số km đầu và cuối chuyến). 
	Lập trình các form nhập liệu: nhập phiếu đổ nhiên liệu (có đính kèm ảnh hóa đơn chụp từ điện thoại) và báo cáo sự cố (gửi kèm tọa độ vị trí và hình ảnh). 
	Xử lý điều hướng đa màn hình (Navigator), chặn gửi dữ liệu khi chưa hợp lệ, và lấy dữ liệu API bằng gói http hoặc dio. 
3. Nguyễn Ngọc Sang: Chuyên trách Backend (Node.js + Express) & Triển khai (Deploy)
	Xây dựng hệ thống REST API, xử lý xác thực bằng token JWT và băm mật khẩu người dùng bằng bcrypt. 
	Viết logic phân quyền bảo mật trực tiếp trên máy chủ (ví dụ: tài khoản tài xế không được phép gọi API của quản trị viên). 
	Chịu trách nhiệm đưa backend lên nền tảng Render, đảm bảo API chạy được trên Internet trước mốc kiểm tra tuần 11 để lấy điểm. 
4. Hà Quang Minh: Chuyên trách Database (PostgreSQL) & Điểm nhấn kỹ thuật
	Thiết kế cơ sở dữ liệu trên Supabase với tối thiểu 8 bảng có liên kết khóa ngoại (xe, tài xế, chuyến đi, phiếu nhiên liệu, lần bảo dưỡng...). 
	Giải quyết phần "Điểm nhấn kỹ thuật" quan trọng nhất của đề: Viết câu lệnh truy vấn SQL nâng cao (sử dụng hàm cửa sổ như LAG) để tính ra mức tiêu hao nhiên liệu (lít/100km) dựa trên hiệu số km giữa 2 lần đổ dầu liên tiếp của cùng một xe.
	Xử lý logic tự động tính mốc bảo dưỡng ưu tiên theo cả hai điều kiện: số km hoặc thời gian, điều kiện nào tới trước thì lấy. 
	Tạo tệp schema.sql, seed.sql và phụ trách tổng hợp tài liệu báo cáo PDF.
