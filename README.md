# VNNews — Website Tin Tức Trực Tuyến (Spring MVC)

Website đọc tin tức và quản trị tòa soạn theo mô hình **VnExpress**, xây dựng bằng **Spring MVC 6**, **Spring Data JPA**, **Hibernate 6**, **Spring Security 6** (hỗ trợ đăng nhập bằng **Google OAuth2**) và **SQL Server**.

---

## Tính năng chính

### 1. Phía Độc giả (`/trang-chu`, `/bai-viet/{slug}`)
- **Trang chủ tin tức:** Hiển thị **Tin nổi bật** (`is_hot`), **Tin mới nhất** (có phân trang), **Top 5 Tin đọc nhiều** (`view_count`), lọc theo **Chuyên mục** và **Tìm kiếm** theo từ khóa.
- **Chi tiết bài viết:** URL thân thiện theo `slug`, tự động tăng lượt xem, hiển thị danh sách **Tin cùng chuyên mục**.
- **Bình luận bài viết (RESTful API + AJAX):**
  - Thêm / Sửa / Xóa bình luận không reload trang.
  - Hiển thị thời gian cập nhật kèm nhãn `(đã chỉnh sửa)` khi sửa bình luận.
  - Tự động đồng bộ bình luận mới theo thời gian thực (polling mỗi 4 giây).
- **Tài khoản & Trang cá nhân (`/tai-khoan`):**
  - Đăng ký tài khoản (`/dang-ky`), Đăng nhập thường (`BCrypt`), và **Đăng nhập bằng Google (OAuth2)**.
  - Quản lý thông tin cá nhân: thay đổi **Ảnh đại diện** (upload file), **Họ tên**, **Email**, **Mật khẩu**.
  - Lưu trữ và theo dõi **Ý kiến của bạn**, **Tin đã lưu**, **Tin đã xem**.

### 2. Phía Quản trị (`/quan-tri/trang-chu`)
- **Dashboard thống kê:** Tổng bài viết, bài chờ duyệt, bài đã xuất bản, tổng lượt xem, bình luận, tài khoản và Top bài đọc nhiều.
- **Phân quyền chặt 3 vai trò (`ADMIN`, `EDITOR`, `USER`):**
  - `EDITOR`: Viết bài, chỉ sửa/xóa được bài viết của chính mình khi chưa xuất bản, bấm **Gửi duyệt**.
  - `ADMIN`: Duyệt & **Xuất bản / Ẩn bài**, đánh dấu **Tin nổi bật**, sửa/xóa mọi bài viết.
- **Soạn thảo & Upload:** Tích hợp **CKEditor 4**, tự động sinh `slug` tiếng Việt, upload ảnh đại diện thật (`MultipartFile`).
- **Quản lý hệ thống (chỉ `ADMIN`):** Quản lý Chuyên mục (`Category`), Bình luận (`Comment` - Ẩn/Hiện/Xóa), Tài khoản (`User` - đổi Role, Khóa/Mở khóa).

---

## Công nghệ sử dụng

- **Backend:** Java 17, Spring MVC `6.1.13`, Spring Security `6.3.3` (+ OAuth2 Client), Spring Data JPA `3.3.4`, Hibernate `6.5.3`
- **Database:** Microsoft SQL Server (`mssql-jdbc`)
- **Frontend:** JSP, JSTL (Jakarta), SiteMesh `3.2.2`, Bootstrap 4 (Web) & Ace Admin / Bootstrap 3 (Admin), jQuery AJAX, CKEditor 4
- **Server:** Apache Tomcat `10.1` (Jakarta EE 10 / Servlet `6.0`)
- **Build tool:** Maven

---

## Hướng dẫn cài đặt & chạy dự án

### 1. Chuẩn bị Database (SQL Server)
Tạo database tên `springmvcbasic` trên SQL Server (`localhost:1433`) và cấu hình tài khoản kết nối trong:
`src/main/java/com/laptrinhjavaweb/config/JPAConfig.java`

*(Các bảng chính: `role`, `user`, `category`, `news`, `comment`, `saved_news`, `viewed_news`.)*

### 2. Cấu hình Google OAuth2
Sao chép file mẫu và điền thông tin Google Client ID / Secret của bạn:
```bash
cp src/main/resources/oauth.properties.example src/main/resources/oauth.properties
```
Trong Google Cloud Console, thêm **Authorized redirect URI**:
`http://localhost:8080/Spring-mvc/login/oauth2/code/google`

### 3. Build & Chạy trên Tomcat 10.1
```bash
mvn clean compile
```
Deploy lên **Apache Tomcat 10.1** (khuyên dùng **SmartTomcat** trên IntelliJ IDEA với Context Path `/Spring-mvc`), sau đó truy cập:
- Trang chủ: `http://localhost:8080/Spring-mvc/trang-chu`
- Trang quản trị: `http://localhost:8080/Spring-mvc/quan-tri/trang-chu`

---

## Tài khoản mẫu (nếu dùng dữ liệu seed)
- **Admin:** `admin` / `123456`
- **Biên tập viên:** `editor1` / `123456`
- **Độc giả:** `nguyenvana` / `123456`
