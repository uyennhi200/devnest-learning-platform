# 🎓 LMS - Learning Management System

## 📌 Giới thiệu dự án
Dự án **Website Quản lý Khóa học Trực tuyến (LMS)** được phát triển nhằm hỗ trợ giảng viên, quản trị viên và học viên trong việc quản lý và tham gia các khóa học trực tuyến.  
Hệ thống cho phép quản lý khóa học, bài giảng, video, đề thi, chương trình giảm giá và cung cấp giao diện thân thiện cho người dùng.

## 🚀 Tính năng chính

### 👩‍🎓 Học viên (User)
- Đăng ký, đăng nhập, quên mật khẩu
- Cập nhật thông tin cá nhân
- Tìm kiếm, xem chi tiết khóa học
- Đăng ký khóa học, thanh toán
- Làm bài kiểm tra, xem kết quả
- Theo dõi tiến trình học tập

### 👨‍🏫 Quản trị viên (Admin)
Ngoài các quyền giống như học viên, quản trị viên có thêm:
- **Quản lý dữ liệu**
- **Quản lý người dùng**
- **Quản lý khóa học và danh mục**
- **Quản lý video, bài giảng**
- **Quản lý câu hỏi và đề thi**
- **Quản lý chương trình giảm giá**
- **Báo cáo và thống kê**
  - Thống kê người dùng, doanh thu, số lượng khóa học
  - Xuất báo cáo hỗ trợ đánh giá và ra quyết định quản lý

## 🛠️ Công nghệ sử dụng
- **Backend:** Spring Boot (Java)
- **Frontend:** Thymeleaf, HTML, CSS, Bootstrap, JavaScript
- **Database:** SQL Server
- **Build Tool:** Maven
- **Quản lý mã nguồn:** GitHub

## ⚙️ Cấu hình hệ thống
1. Cài đặt **Java JDK 17+**
2. Cài đặt **Maven 3.8+**
3. Cài đặt **SQL Server**
4. Tạo database tên `LMS`
5. Import file SQL có sẵn trong thư mục `/database`

Cấu hình kết nối DB trong file `application.properties`:
```properties
spring.datasource.url=jdbc:sqlserver://localhost:1433;databaseName=LMS;encrypt=true;trustServerCertificate=true;
spring.datasource.username=your_username
spring.datasource.password=your_password
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true
spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.SQLServerDialect
