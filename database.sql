CREATE DATABASE [LMS]

USE [LMS]

SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

CREATE TABLE [dbo].[Category](
	[ID_danh_muc] [int] IDENTITY(1,1) NOT NULL,
	[ten_danh_muc] [nvarchar](100) NOT NULL,
	[Description] [nvarchar](255) NULL,
	[status] [bit] NULL DEFAULT ((1)),
PRIMARY KEY CLUSTERED 
(
	[ID_danh_muc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

CREATE TABLE [dbo].[discounts](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[discount_name] [nvarchar](max) NOT NULL,
	[discount_value] [float] NOT NULL,
	[start_date] [date] NOT NULL,
	[end_date] [date] NOT NULL,
	[status] [bit] NULL DEFAULT ((1)),
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

CREATE TABLE [dbo].[User](
	[ID_nguoi_dung] [int] IDENTITY(1,1) NOT NULL,
	[ten_nguoi_dung] [nvarchar](100) NOT NULL,
	[ho_ten] [nvarchar](250) NOT NULL,
	[email] [varchar](100) NOT NULL,
	[mat_khau] [varchar](255) NOT NULL,
	[vai_tro] [bit] NULL,
	[anh_dai_dien] [varchar](255) NULL,
	[ngay_sinh] [date] NULL,
	[dia_chi] [nvarchar](255) NULL,
	[so_dien_thoai] [varchar](15) NULL,
	[status] [bit] NULL DEFAULT ((1)),
PRIMARY KEY CLUSTERED 
(
	[ID_nguoi_dung] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
CONSTRAINT [UQ_User_email] UNIQUE NONCLUSTERED 
(
	[email] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

CREATE TABLE [dbo].[Course](
	[ID_khoa_hoc] [int] IDENTITY(1,1) NOT NULL,
	[ten_khoa_hoc] [nvarchar](100) NOT NULL,
	[mo_ta] [nvarchar](max) NULL,
	[diem_dat] [float] NOT NULL,
	[danh_muc_ID] [int] NOT NULL,
	[gia_tien] [decimal](10, 2) NOT NULL,
	[anh_dai_dien] [varchar](255) NULL,
	[status] [bit] NULL DEFAULT ((1)),
PRIMARY KEY CLUSTERED 
(
	[ID_khoa_hoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
CONSTRAINT [FK_Course_Category] FOREIGN KEY([danh_muc_ID])
REFERENCES [dbo].[Category] ([ID_danh_muc])
) ON [PRIMARY]

CREATE TABLE [dbo].[discount_details](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[discount_id] [int] NOT NULL,
	[categories_id] [int] NULL,
	[course_id] [int] NULL,
	[status] [bit] NULL DEFAULT ((1)),
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
CONSTRAINT [FK_discount_details_discounts] FOREIGN KEY([discount_id])
REFERENCES [dbo].[discounts] ([id])
ON UPDATE CASCADE
ON DELETE CASCADE,
CONSTRAINT [FK_discount_details_Category] FOREIGN KEY([categories_id])
REFERENCES [dbo].[Category] ([ID_danh_muc]),
CONSTRAINT [FK_discount_details_Course] FOREIGN KEY([course_id])
REFERENCES [dbo].[Course] ([ID_khoa_hoc])
) ON [PRIMARY]

CREATE TABLE [dbo].[Video](
	[ID_video] [int] IDENTITY(1,1) NOT NULL,
	[ten_video] [nvarchar](100) NOT NULL,
	[duong_dan_video] [varchar](255) NOT NULL,
	[course_id] [int] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[ID_video] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
CONSTRAINT [FK_Video_Course] FOREIGN KEY([course_id])
REFERENCES [dbo].[Course] ([ID_khoa_hoc])
) ON [PRIMARY]

CREATE TABLE [dbo].[Question](
	[ID_cau_hoi] [int] IDENTITY(1,1) NOT NULL,
	[noi_dung_cau_hoi] [nvarchar](max) NOT NULL,
	[dap_an_dung] [nvarchar](100) NOT NULL,
	[dap_an_a] [nvarchar](300) NOT NULL,
	[dap_an_b] [nvarchar](300) NOT NULL,
	[dap_an_c] [nvarchar](300) NOT NULL,
	[dap_an_d] [nvarchar](300) NOT NULL,
	[course_id] [int] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[ID_cau_hoi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
CONSTRAINT [FK_Question_Course] FOREIGN KEY([course_id])
REFERENCES [dbo].[Course] ([ID_khoa_hoc])
) ON [PRIMARY]

CREATE TABLE [dbo].[Enrollments](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[user_id] [int] NOT NULL,
	[course_id] [int] NOT NULL,
	[price] [float] NOT NULL,
	[enrollment_date] [datetime] NOT NULL DEFAULT (getdate()),
	[finish_date] [date] NULL,
	[diem] [float] NULL,
	[order_code] [bigint] NULL,
	[status] [bit] NULL,
	[progress] [float] NULL DEFAULT ((0.0)),
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
CONSTRAINT [UQ_user_course] UNIQUE NONCLUSTERED 
(
	[user_id] ASC,
	[course_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
CONSTRAINT [FK_Enrollments_User] FOREIGN KEY([user_id])
REFERENCES [dbo].[User] ([ID_nguoi_dung]),
CONSTRAINT [FK_Enrollments_Course] FOREIGN KEY([course_id])
REFERENCES [dbo].[Course] ([ID_khoa_hoc])
) ON [PRIMARY]

CREATE TABLE [dbo].[cart](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[user_id] [int] NOT NULL,
	[course_id] [int] NOT NULL,
	[price] [float] NOT NULL,
	[status] [bit] NULL DEFAULT ((1)),
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
CONSTRAINT [FK_cart_User] FOREIGN KEY([user_id])
REFERENCES [dbo].[User] ([ID_nguoi_dung]),
CONSTRAINT [FK_cart_Course] FOREIGN KEY([course_id])
REFERENCES [dbo].[Course] ([ID_khoa_hoc])
) ON [PRIMARY]

CREATE TABLE [dbo].[enrollment_completed_videos](
	[enrollment_id] [int] NOT NULL,
	[video_id] [bigint] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[enrollment_id] ASC,
	[video_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
CONSTRAINT [FK_enrollment_completed_videos_Enrollments] FOREIGN KEY([enrollment_id])
REFERENCES [dbo].[Enrollments] ([id])
ON DELETE CASCADE
) ON [PRIMARY]

ALTER DATABASE [LMS] SET READ_WRITE



INSERT INTO Category (ten_danh_muc, Description, status) VALUES
(N'Lập trình', N'Các khóa học về lập trình phần mềm', 1),
( N'Phát triển Web', N'Các khóa học về thiết kế và phát triển website', 1),
( N'Cơ sở dữ liệu', N'Các khóa học về quản lý và thiết kế cơ sở dữ liệu', 1),
( N'Trí tuệ nhân tạo', N'Các khóa học về AI, Machine Learning, Deep Learning', 1),
( N'An ninh mạng', N'Các khóa học bảo mật, phòng chống tấn công mạng và an toàn thông tin',1);

-- Category 1: Lập trình
INSERT INTO Course (ten_khoa_hoc, mo_ta, diem_dat, danh_muc_ID, gia_tien, anh_dai_dien, status) VALUES
( N'Lập trình Python cơ bản', N'Khóa học giới thiệu về lập trình Python từ cơ bản đến nâng cao', 7, 1, 1500000.00, N'python.png', 1),
( N'Lập trình Java cơ bản', N'Khóa học Java cho người mới bắt đầu', 7, 1, 1600000.00, N'Java.jpg', 1),
( N'Lập trình C++ từ cơ bản đến nâng cao', N'Khóa học giúp bạn thành thạo C++', 7, 1, 1700000.00, N'C++.jpg', 1),
( N'Lập trình C# căn bản', N'Học cách phát triển ứng dụng với C#', 7, 1, 1500000.00, N'Cthang.jpg', 1),
( N'Lập trình Go cơ bản', N'Học ngôn ngữ Go (Golang)', 7, 1, 1800000.00, N'go.webp', 1),
( N'Lập trình Rust', N'Học Rust cho các ứng dụng hiệu năng cao', 7, 1, 10000.00, N'Rust.png', 1),
( N'Lập trình Kotlin', N'Học Kotlin cho Android và backend', 7, 1, 1500000.00, N'Kotlin.webp', 1),
( N'Lập trình Swift', N'Học Swift cho phát triển ứng dụng iOS', 7, 1, 2000000.00, N'Swift.png', 1),
( N'Lập trình PHP cơ bản', N'Học PHP cho phát triển web', 7, 1, 1500000.00, N'PHP.jpg', 1),
( N'Lập trình Ruby', N'Học Ruby và Ruby on Rails', 7, 1, 1700000.00, N'ruby.jpg', 1),
( N'Lập trình TypeScript', N'Học TypeScript cho dự án lớn', 7, 1, 1800000.00, N'TypeScript.jpg', 1),
( N'Lập trình R', N'Học R cho phân tích dữ liệu', 7, 1, 1600000.00, N'r.jpg', 1),
( N'Lập trình Scala', N'Học Scala cho big data', 7, 1, 1900000.00, N'scala.jpg', 1),
( N'Lập trình Perl', N'Học Perl cho xử lý chuỗi và dữ liệu', 7, 1, 1500000.00, N'perl.jpg', 1),
( N'Lập trình Lua', N'Học Lua cho game và script', 7, 1, 1500000.00, N'lua.jpg', 1),
( N'Lập trình Haskell', N'Học lập trình hàm với Haskell', 7, 1, 1600000.00, N'haskell.png', 1),
( N'Lập trình Matlab', N'Học Matlab cho kỹ thuật và toán học', 7, 1, 2000000.00, N'matlab.jpg', 1),
( N'Lập trình Shell Script', N'Học shell script cho Linux', 7, 1, 1005000.00, N'shell.jpg', 1),
( N'Lập trình Assembly', N'Học Assembly cho hệ thống nhúng', 7, 1, 2100000.00, N'assembly.jpg', 1),
( N'Lập trình VBA', N'Học VBA cho Excel', 7, 1, 1500000.00, N'vba.jpg', 1);

-- Category 2: Phát triển Web
INSERT INTO Course ( ten_khoa_hoc, mo_ta, diem_dat, danh_muc_ID, gia_tien, anh_dai_dien, status) VALUES
( N'HTML & CSS cơ bản', N'Học tạo giao diện web với HTML, CSS', 7, 2, 1000000.00, N'HTML&CSS.jpg', 1),
( N'JavaScript cơ bản', N'Học JavaScript cho web tương tác', 7, 2, 10000.00, N'JS.jpg', 1),
( N'Vue.js toàn tập', N'Học Vue.js từ cơ bản đến nâng cao', 7, 2, 1600000.00, N'VueJS.jpg', 1),
( N'React.js toàn tập', N'Học React.js chuyên sâu', 7, 2, 1700000.00, N'ReactJS.jpg', 1),
( N'Angular toàn tập', N'Học Angular framework', 7, 2, 1700000.00, N'AngularJS.jpg', 1),
( N'Bootstrap', N'Thiết kế web nhanh với Bootstrap', 7, 2, 1000000.00, N'Bootstrap.jpg', 1),
( N'Tailwind CSS', N'Thiết kế web hiện đại với Tailwind', 7, 2, 1100000.00, N'tailwind.webp', 1),
( N'Node.js cơ bản', N'Lập trình backend với Node.js', 7, 2, 1500000.00, N'nodeJS.jpg', 1),
( N'Express.js', N'Học Express.js cho backend', 7, 2, 1500000.00, N'express.png', 1),
( N'Next.js', N'Học Next.js cho SSR', 7, 2, 1600000.00, N'nextjs.jpg', 1),
( N'Nuxt.js', N'Học Nuxt.js cho SSR', 7, 2, 1600000.00, N'nuxtjs.jpeg', 1),
( N'PHP & Laravel', N'Học Laravel framework', 7, 2, 1700000.00, N'laravel.jpg', 1),
( N'ASP.NET Core MVC', N'Học ASP.NET Core MVC', 7, 2, 1800000.00, N'aspnet.jpg', 1),
( N'Django', N'Học Django cho backend Python', 7, 2, 1700000.00, N'django.jfif', 1),
( N'Flask', N'Học Flask cho backend Python', 7, 2, 1500000.00, N'flask.webp', 1),
( N'Ruby on Rails', N'Học RoR framework', 7, 2, 1800000.00, N'ror.jpg', 1),
( N'WordPress', N'Thiết kế website với WordPress', 7, 2, 1200000.00, N'WordPress.jpg', 1),
( N'Shopify Development', N'Thiết kế cửa hàng online với Shopify', 7, 2, 1600000.00, N'shopify.jpg', 1),
( N'Magento Development', N'Phát triển website thương mại điện tử với Magento', 7, 2, 1600000.00, N'magento.webp', 1),
( N'Web Security cơ bản', N'Học bảo mật website cơ bản', 7, 2, 1800000.00, N'WebSecurity.jpg', 1);

--Cơ sở dữ liệu
INSERT INTO Course ( ten_khoa_hoc, mo_ta, diem_dat, danh_muc_id, gia_tien, anh_dai_dien, status) VALUES
( N'SQL Cơ Bản', 'Học cách truy vấn dữ liệu với SQL từ cơ bản đến nâng cao.', 6, 3, 500000, 'SQL.jpg', 1),
( N'Quản trị Cơ sở dữ liệu MySQL', 'Quản lý và tối ưu hóa hệ thống MySQL.', 6, 3, 650000, 'MySQL.jpg', 1),
(N'PostgreSQL Toàn Tập', 'Nắm vững PostgreSQL cho ứng dụng thực tế.', 6, 3, 700000, 'PostgreSQL.jpg', 1),
( N'Thiết kế Cơ sở dữ liệu', 'Nguyên tắc và kỹ thuật thiết kế database hiệu quả.', 6, 3, 800000, 'DesignDT.jpg', 1),
( N'SQL Server Cơ Bản', 'Bắt đầu với Microsoft SQL Server.', 6, 3, 600000, 'SQLServer.jpg', 1),
( N'SQL Server Nâng Cao', 'Các tính năng nâng cao trong SQL Server.', 6, 3, 850000, 'SQLServer.jpg', 1),
( N'NoSQL với MongoDB', 'Khám phá cơ sở dữ liệu phi quan hệ MongoDB.', 6, 3, 750000, 'mongodb.webp', 1),
( N'Redis cho Người mới', 'Tìm hiểu Redis và cách ứng dụng caching.', 6, 3, 550000, 'redis.webp', 1),
( N'Oracle Database 12c', 'Quản trị cơ sở dữ liệu Oracle.', 6, 3, 900000, 'oracle.webp', 1),
( N'Data Warehousing', 'Xây dựng kho dữ liệu cho doanh nghiệp.', 6, 3, 950000, 'Datawarehouse.jpg', 1),
( N'Data Modeling', 'Kỹ thuật mô hình hóa dữ liệu chuyên sâu.', 6, 3, 820000, 'DataModel.jpg', 1),
( N'Backup & Restore Database', 'Chiến lược sao lưu và khôi phục dữ liệu.', 6, 3, 500000, 'backup.png', 1),
( N'Tối ưu hóa Truy vấn SQL', 'Tăng tốc độ truy vấn SQL.', 6, 3, 780000, 'query.jpg', 1),
( N'SQLite cho Ứng dụng di động', 'Sử dụng SQLite trong mobile app.', 6, 3, 620000, 'SQLite.jpg', 1),
( N'Big Data với Hadoop', 'Xử lý dữ liệu lớn bằng Hadoop.', 6, 3, 950000, 'hadoop.png', 1),
( N'ETL Fundamentals', 'Khái niệm và thực hành ETL.', 6, 3, 880000, 'etl.webp', 1),
( N'MariaDB cho Doanh nghiệp', 'Giải pháp database mã nguồn mở.', 6, 3, 780000, 'mariadb.webp', 1),
( N'Neo4j Graph Database', 'Làm việc với cơ sở dữ liệu đồ thị.', 6, 3, 850000, 'neo4j.jpg', 1),
( N'Database Security', 'Bảo mật hệ thống cơ sở dữ liệu.', 6, 3, 890000, 'DataSecurity.jpg', 1),
( N'Cloud Database với AWS RDS', 'Triển khai database trên đám mây.', 6, 3, 970000, 'aws rds.png', 1);

--AI trí tuệ nhân tạo
INSERT INTO Course ( ten_khoa_hoc, mo_ta, diem_dat, danh_muc_ID, gia_tien, anh_dai_dien, status) VALUES
( N'Nhập môn Trí tuệ nhân tạo', N'Giới thiệu khái niệm cơ bản và ứng dụng của trí tuệ nhân tạo', 7, 4, 2000000, N'AI.jpg', 1),
( N'Machine Learning cơ bản', N'Học các thuật toán học máy cơ bản và cách áp dụng chúng', 7, 4, 2500000.00, N'MachineLearning.jpg', 1),
( N'Xây dựng mô hình học sâu với TensorFlow', N'Hướng dẫn xây dựng mô hình Deep Learning bằng TensorFlow', 7, 4, 3000000.00, N'TensorFlow.jpg', 1),
( N'Ứng dụng AI trong xử lý ảnh', N'Áp dụng trí tuệ nhân tạo để nhận diện và xử lý hình ảnh', 7, 4, 2800000.00, N'AI4.jpg', 1),
( N'Xử lý ngôn ngữ tự nhiên (NLP)', N'Học về NLP và cách phân tích dữ liệu văn bản', 7, 4, 2700000.00, N'AI5.jpg', 1),
( N'AI trong tài chính', N'Ứng dụng AI để phân tích dữ liệu và dự đoán thị trường tài chính', 7, 4, 3500000.00, N'AI6.jpg', 1),
( N'Reinforcement Learning', N'Học cách huấn luyện AI thông qua phần thưởng và hình phạt', 7, 4, 3200000.00, N'AI7.jpg', 1),
( N'AI trong thương mại điện tử', N'Áp dụng AI để gợi ý sản phẩm và tối ưu bán hàng', 7, 4, 2006000.00, N'AI8.jpg', 1),
( N'Phân loại hình ảnh với CNN', N'Học cách xây dựng mạng tích chập để phân loại hình ảnh', 7, 4, 2900000.00, N'AI9.jpg', 1),
( N'Phát hiện gian lận bằng Machine Learning', N'Xây dựng mô hình phát hiện gian lận trong giao dịch', 7, 4, 3100000.00, N'AI10.webp', 1),
( N'Chatbot AI thông minh', N'Thiết kế và phát triển chatbot AI', 7, 4, 2400000.00, N'AI11.jpg', 1),
( N'AI trong y tế', N'Áp dụng AI để hỗ trợ chẩn đoán và điều trị', 7, 4, 304000.00, N'AI1.jpg', 1),
( N'Thị giác máy tính nâng cao', N'Học các kỹ thuật Computer Vision nâng cao', 7, 4, 3300000.00, N'AI3.webp', 1),
( N'Deep Learning với PyTorch', N'Xây dựng mạng nơ-ron với PyTorch', 7, 4, 3000000.00, N'AI4.jpg', 1),
( N'AI trong nhận diện giọng nói', N'Áp dụng AI để nhận diện và xử lý giọng nói', 7, 4, 2800000.00, N'AI5.jpg', 1),
( N'Tự động hóa với AI', N'Xây dựng hệ thống tự động hóa thông minh', 7, 4, 2600000.00, N'AI2.jpg', 1),
( N'Học máy có giám sát và không giám sát', N'Tìm hiểu 2 phương pháp học máy chính', 7, 4, 2500000.00, N'AI.jpg', 1),
( N'AI trong ngành game', N'Ứng dụng AI để phát triển trò chơi thông minh', 7, 4, 2900000.00, N'AIGame.jpg', 1),
( N'Dự đoán chuỗi thời gian bằng AI', N'Áp dụng AI cho dự báo dữ liệu thời gian', 7, 4, 3100000.00, N'AI7.jpg', 1),
( N'AI Ethics & Responsible AI', N'Tìm hiểu về đạo đức và trách nhiệm trong AI', 7, 4, 2000000.00, N'AI Ethics & Responsible AI.jpg', 1);

--an ninh mạng
INSERT INTO Course ( ten_khoa_hoc, mo_ta, diem_dat, danh_muc_ID, gia_tien, anh_dai_dien, status) VALUES
( N'Nhập môn An ninh mạng', N'Giới thiệu về bảo mật thông tin và các mối đe dọa mạng', 7, 5, 2000000.00, N'Aninhmang.jpg', 1),
( N'Bảo mật mạng máy tính', N'Các kỹ thuật bảo vệ hệ thống mạng trước tấn công', 7, 5, 2600000.00, N'NETSecurity.jpg', 1),
( N'Phòng chống tấn công DDoS', N'Học cách nhận diện và ngăn chặn tấn công DDoS', 7, 5, 2800000.00, N'Ddos.jpg', 1),
( N'Bảo mật ứng dụng web', N'Phát hiện và vá lỗi bảo mật trong ứng dụng web', 7, 5, 3000000.00, N'cyber4.png', 1),
( N'Mã hóa dữ liệu nâng cao', N'Các phương pháp mã hóa bảo vệ dữ liệu', 7, 5, 2700000.00, N'Mahoa.jpg', 1),
( N'Kiểm thử xâm nhập (PenTest)', N'Thực hành kiểm thử xâm nhập hệ thống', 7, 5, 3200000.00, N'PenTest.jpg', 1),
( N'An toàn thông tin trong doanh nghiệp', N'Xây dựng hệ thống bảo mật cho tổ chức', 7, 5, 3100000.00, N'cyber20.jpg', 1),
( N'Phát hiện và xử lý sự cố bảo mật', N'Quy trình xử lý khi bị tấn công mạng', 7, 5, 3000000.00, N'cyber8.jfif', 1),
( N'Quản trị bảo mật hệ điều hành', N'Bảo mật Windows, Linux và MacOS', 7, 5, 2800000.00, N'cyber9.jpg', 1),
( N'Bảo mật API', N'Ngăn chặn tấn công vào các API', 7, 5, 2600000.00, N'cyber10.jpg', 1),
( N'Phân tích mã độc', N'Tìm hiểu cách phân tích và loại bỏ malware', 7, 5, 3500000.00, N'Madoc.jpg', 1),
( N'Tường lửa và IDS/IPS', N'Bảo vệ mạng bằng Firewall và hệ thống phát hiện xâm nhập', 7, 5, 3300000.00, N'firewall.jpg', 1),
( N'Xác thực đa yếu tố (MFA)', N'Tăng cường bảo mật bằng nhiều lớp xác thực', 7, 5, 2400000.00, N'MFA.jpg', 1),
( N'Bảo mật điện toán đám mây', N'Các kỹ thuật bảo mật cho Cloud', 7, 5, 2900000.00, N'baomatdientoandammay.jpg', 1),
( N'An ninh mạng di động', N'Bảo vệ dữ liệu trên thiết bị di động', 7, 5, 2500000.00, N'cyber15.jpeg', 1),
( N'Điều tra số (Digital Forensics)', N'Phân tích và thu thập chứng cứ số', 7, 5, 3040000.00, N'cyber16.jfif', 1),
( N'Bảo mật IoT', N'Ngăn chặn tấn công vào thiết bị IoT', 7, 5, 2700000.00, N'IOT.jpg', 1),
( N'Chính sách bảo mật thông tin', N'Xây dựng và triển khai chính sách bảo mật', 7, 5, 2200000.00, N'cyber18.png', 1),
( N'Phát hiện phishing', N'Nhận diện và ngăn chặn email lừa đảo', 7, 5, 2000000.00, N'cyber19.jfif', 1),
( N'Bảo mật nâng cao cho chuyên gia', N'Khóa học chuyên sâu cho chuyên gia an ninh mạng', 7, 5, 3080000.00, N'cyber7.jfif', 1);


--người dùng
INSERT INTO [User] (ten_nguoi_dung, ngay_sinh, mat_khau, email, ho_ten, so_dien_thoai, dia_chi, vai_tro, status) VALUES
(N'minhtran','1995-03-21', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'minhtran@gmail.com', N'Trần Văn Minh', N'0987654321', N'456 Lê Lợi, Thành phố Quy Nhơn, Bình Định', 0, 1),
(N'linhpham', '1989-02-02',N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'linhpham@gmail.com', N'Phạm Thị Linh', N'0912345678', N'789 Nguyễn Huệ, Thành phố Quy Nhơn, Bình Định', 0, 1),
(N'tuannguyen','1999-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'tuannguyen@gmail.com', N'Nguyễn Anh Tuấn', N'0923456789', N'321 Trần Hưng Đạo, Quy Nhơn, Bình Định', 0, 1),
(N'hangle','1998-03-30', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'hangle@gmail.com', N'Lê Thị Hằng', N'0934567890', N'654 Hai Bà Trưng, Quy Nhơn, Bình Định', 0, 1),
(N'ducvo','1995-12-12', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'ducvo@gmail.com', N'Võ Minh Đức', N'0945678901', N'987 Phan Chu Trinh, Quy Nhơn, Bình Định', 0, 1),
(N'thuydo','1993-12-21', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'thuydo@gmail.com', N'Đỗ Thị Thúy', N'0956789012', N'147 Lý Thường Kiệt, Quy Nhơn, Bình Định', 0, 1),
(N'hoangbui','1995-02-22', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'hoangbui@gmail.com', N'Bùi Văn Hoàng', N'0967890123', N'258 Điện Biên Phủ, Quy Nhơn, Bình Định', 0, 1),
(N'lanma','2002-09-22', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'lanma@gmail.com', N'Mai Thị Lan', N'0978901234', N'369 Võ Thị Sáu, Quy Nhơn, Bình Định', 0, 1),
(N'namtrinh','2000-03-03', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'namtrinh@gmail.com', N'Trịnh Văn Nam', N'0989012345', N'741 Nguyễn Tất Thành, Quy Nhơn, Bình Định', 0, 1),
(N'hahoang','1992-12-12', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'hahoang@gmail.com', N'Hoàng Thị Hà', N'0901234567', N'852 Lê Duẩn, Quy Nhơn, Bình Định', 0, 1),
(N'longdang','1991-01-01', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'longdang@gmail.com', N'Đặng Văn Long', N'0913456789', N'963 Quang Trung, Quy Nhơn, Bình Định', 0, 1),
(N'thuyvuong','1987-08-08', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'thuyvuong@gmail.com', N'Vương Thị Thúy', N'0924567890', N'159 An Dương Vương, Quy Nhơn, Bình Định', 0, 1),
(N'hienle','1987-10-10', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'hienle@gmail.com', N'Lê Văn Hiến', N'0935678901', N'357 Ngô Quyền, Quy Nhơn, Bình Định', 0, 1),
(N'phongnguyen','1999-10-10', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'phongnguyen@gmail.com', N'Nguyễn Thị Phong', N'0946789012', N'468 Trường Chinh, Quy Nhơn, Bình Định', 0, 1),
(N'tuanpham','1987-12-03', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'tuanpham@gmail.com', N'Phạm Văn Tuấn', N'0957890123', N'579 Cách Mạng Tháng 8, Quy Nhơn, Bình Định', 0, 1),
(N'lieubui','1994-04-04', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'lieubui@gmail.com', N'Bùi Thị Liễu', N'0968901234', N'681 Pasteur, Quy Nhơn, Bình Định', 0, 1),
(N'thanhvo','1993-03-03', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'thanhvo@gmail.com', N'Võ Văn Thành', N'0979012345', N'792 Yersin, Quy Nhơn, Bình Định', 0, 1),
(N'hoadang','1999-11-11', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'hoadang@gmail.com', N'Đặng Thị Hoa', N'0980123456', N'814 Alexandre de Rhodes, Quy Nhơn, Bình Định', 0, 1),
(N'quangtran','1994-12-18', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'quangtran@gmail.com', N'Trần Văn Quang', N'0991234567', N'925 Nguyễn Thái Học, Quy Nhơn, Bình Định', 0, 1),
(N'lienhuynh','1993-12-12', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'lienhuynh@gmail.com', N'Huỳnh Thị Liên', N'0902345678', N'136 Phan Bội Châu, Quy Nhơn, Bình Định', 0, 1),
(N'dungphan','1986-02-02', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'dungphan@gmail.com', N'Phan Văn Dũng', N'0914567890', N'247 Lý Thái Tổ, Quy Nhơn, Bình Định', 0, 1),
(N'mydo','1996-06-06', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'mydo@gmail.com', N'Đỗ Thị Mỹ', N'0925678901', N'358 Lê Hồng Phong, Quy Nhơn, Bình Định', 0, 1),
(N'vinh_le','1993-02-02', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'vinhle@gmail.com', N'Lê Văn Vinh', N'0936789012', N'469 Ba Tháng Hai, Quy Nhơn, Bình Định', 0, 1),
(N'hoai_nguyen','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'hoainguyen@gmail.com', N'Nguyễn Thị Hoài', N'0947890123', N'571 Lê Thánh Tôn, Quy Nhơn, Bình Định', 0, 1),
(N'son_tran','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'sontran@gmail.com', N'Trần Văn Sơn', N'0958901234', N'682 Lý Tự Trọng, Quy Nhơn, Bình Định', 0, 1),
(N'van_pham','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'vanpham@gmail.com', N'Phạm Thị Vân', N'0969012345', N'793 Trần Phú, Quy Nhơn, Bình Định', 0, 1),
(N'cuong_vo','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'cuongvo@gmail.com', N'Võ Văn Cường', N'0970123456', N'815 Ngô Gia Tự, Quy Nhơn, Bình Định', 0, 1),
(N'yen_bui','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'yenbui@gmail.com', N'Bùi Thị Yến', N'0981234567', N'926 Hùng Vương, Quy Nhơn, Bình Định', 0, 1),
(N'hung_mai','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'hungmai@gmail.com', N'Mai Văn Hùng', N'0992345678', N'137 Tô Hiến Thành, Quy Nhơn, Bình Định', 0, 1),
(N'chi_dang','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'chidang@gmail.com', N'Đặng Thị Chi', N'0903456789', N'248 Nguyễn Du, Quy Nhơn, Bình Định', 0, 1),
(N'dat_hoang', '1984-09-09',N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'dathoang@gmail.com', N'Hoàng Văn Đạt', N'0915678901', N'359 Cao Thắng, Quy Nhơn, Bình Định', 0, 1),
(N'thu_trinh', '1984-09-09',N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'thutrinh@gmail.com', N'Trịnh Thị Thu', N'0926789012', N'461 Võ Văn Tần, Quy Nhơn, Bình Định', 0, 1),
(N'khai_vuong','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'khaivuong@gmail.com', N'Vương Văn Khải', N'0937890123', N'572 Đinh Tiên Hoàng, Quy Nhơn, Bình Định', 0, 1),
(N'ngoc_le','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'ngocle@gmail.com', N'Lê Thị Ngọc', N'0948901234', N'683 Lý Thái Tổ, Quy Nhơn, Bình Định', 0, 1),
(N'binh_nguyen','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'binhnguyen@gmail.com', N'Nguyễn Văn Bình', N'0959012345', N'794 Trần Cao Vân, Quy Nhơn, Bình Định', 0, 1),
(N'thao_pham','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'thaopham@gmail.com', N'Phạm Thị Thảo', N'0961234567', N'816 Lê Lai, Quy Nhơn, Bình Định', 0, 1),
(N'kien_bui','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'kienbui@gmail.com', N'Bùi Văn Kiên', N'0972345678', N'927 Mac Đĩnh Chi, Quy Nhơn, Bình Định', 0, 1),
(N'huong_vo', '1984-09-09',N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'huongvo@gmail.com', N'Võ Thị Hương', N'0983456789', N'138 Thích Quảng Đức, Quy Nhơn, Bình Định', 0, 1),
(N'duy_dang', '1984-09-09',N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'duydang@gmail.com', N'Đặng Văn Duy', N'0994567890', N'249 Phan Đăng Lưu, Quy Nhơn, Bình Định', 0, 1),
(N'loan_mai','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'loanmai@gmail.com', N'Mai Thị Loan', N'0905678901', N'351 Cống Quỳnh, Quy Nhơn, Bình Định', 0, 1),
(N'duc_hoang','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'duchoang@gmail.com', N'Hoàng Văn Đức', N'0916789012', N'462 Nguyễn Trãi, Quy Nhơn, Bình Định', 0, 1),
(N'mai_trinh', '1984-09-09',N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'maitrinh@gmail.com', N'Trịnh Thị Mai', N'0927890123', N'573 Bùi Thị Xuân, Quy Nhơn, Bình Định', 0, 1),
(N'phuc_vuong', '1984-09-09',N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'phucvuong@gmail.com', N'Vương Văn Phúc', N'0938901234', N'684 Suối Tiên, Quy Nhơn, Bình Định', 0, 1),
(N'oanh_le','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'oanhle@gmail.com', N'Lê Thị Oanh', N'0949012345', N'795 Nguyễn Công Trứ, Quy Nhơn, Bình Định', 0, 1),
(N'thanh_nguyen','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'thanhnguyen@gmail.com', N'Nguyễn Văn Thành', N'0951234567', N'817 Nguyễn Thị Minh Khai, Quy Nhơn, Bình Định', 0, 1),
(N'phuong_pham','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'phuongpham@gmail.com', N'Phạm Thị Phương', N'0962345678', N'928 Hoàng Diệu, Quy Nhơn, Bình Định', 0, 1),
(N'tam_bui','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'tambui@gmail.com', N'Bùi Văn Tâm', N'0973456789', N'139 An Nhơn, Quy Nhơn, Bình Định', 0, 1),
(N'quynh_vo','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'quynhvo@gmail.com', N'Võ Thị Quỳnh', N'0984567890', N'241 Phù Đổng Thiên Vương, Quy Nhơn, Bình Định', 0, 1),
(N'loc_dang','1984-09-09',N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'locdang@gmail.com', N'Đặng Văn Lộc', N'0995678901', N'352 Nguyễn Thiện Thuật, Quy Nhơn, Bình Định', 0, 1),
(N'huyen_mai','1984-09-09', N'$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6', N'huyenmai@gmail.com', N'Mai Thị Huyền', N'0906789012', N'463 Đống Đa, Quy Nhơn, Bình Định', 0, 1),
(N'admin','1984-09-09','$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6','admin@gmail.com',N'Admin',N'0987667890',N'107A Thanh Niên, Quy Nhơn, Bình Định',1,1),
(N'nhitty','1984-09-09','$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6','nhittypy000041@gmail.com',N'Trần Thị Yến Nhi','0987665555',N'47 Thanh Niên, Quy Nhơn, Bình Định',0,1),
(N'nhihu','2003-09-09','$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6','nhihupy00008@gmail.com',N'Hồ Uyển Nhi','0945453241',N'67 Điện Biên Phủ, Quy Nhơn, Bình Định',0,1),
('lyntb','1999-09-09','$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6','lyntbpy00011@gmail.com',N'Nguyễn Thị Bảo Ly','0901943596',N'6 Bùi Xuân Phái, Quy Nhơn, Bình Định',0,1),
('tientm','2005-09-09','$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6','tientmpy00023@gmail.com',N'Trương Minh Tiến','0975654321',N'98 Hùng Vương,Quy Nhơn, Bình Định',0,1),
('khanghp','2000-09-09','$2a$10$1AD7iUU7OdurxPsA62fgue19au2CkS6aKiiVzSa8tmdgHnbm3deq6','khanghppy00050@gmail.com',N'Huỳnh Phúc Khang','0352756473','13 Thanh Niên, Quy Nhơn, Bình Định',0,1);

--discount
INSERT INTO discounts(discount_name, discount_value, start_date, end_date, status) VALUES
(N'Giảm giá khóa học làm web', 20, '2025-08-21', '2025-08-30',1),
(N'Siêu giảm giá',50,'2025-08-22','2025-08-30',0);

delete from discounts

select * from discounts


--DISCOUNT-DETAIL
INSERT INTO discount_details(discount_id, categories_id, course_id, status) VALUES
(1,2,NULL,1),
(2,NULL, 4,1),
(2,NULL, 8,1),
(2,NULL, 12,1),
(2,NULL, 45,1),
(2,NULL, 47,1),
(2,NULL, 48,1),
(2,NULL, 68,1),
(2,NULL, 61,1);

--video
INSERT INTO Video (ten_video,duong_dan_video, course_id) VALUES
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',1),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',1),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',2),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',2),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',3),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',3),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',4),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',4),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',5),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',5),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',6),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',6),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',7),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',7),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',8),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',8),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',9),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',9),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',10),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',10),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',11),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',11),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',12),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',12),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',13),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',13),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',14),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',14),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',15),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',15),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',16),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',16),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',17),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',17),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',18),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',18),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',19),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',19),
(N'Bài 1','https://youtu.be/3gtOAlcovoQ?si=y1c4RX5BQpzlQ7kI',20),
(N'Bài 2','https://youtu.be/KjMRn1YQcLc?si=QUuOyE49BI-tCYph',20),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',21),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',21),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',22),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',22),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',23),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',23),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',24),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',24),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',25),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',25),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',26),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',26),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',27),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',27),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',28),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',28),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',29),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',29),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',30),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',30),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',31),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',31),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',32),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',32),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',33),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',33),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',34),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',34),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',35),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',35),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',36),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',36),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',37),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',37),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',38),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',38),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',39),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',39),
(N'Bài 1','https://youtu.be/wZFq43J8o6U?si=A2Trj5A53dtOlEOH',40),
(N'Bài 2','https://youtu.be/AFU7e7CGU-8?si=1430CzLC0FeJyQTM',40),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',41),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',41),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',42),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',42),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',43),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',43),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',44),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',44),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',45),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',45),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',46),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',46),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',47),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',47),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',48),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',48),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',49),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',49),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',50),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',50),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',51),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',51),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',52),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',52),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',53),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',53),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',54),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',54),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',55),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',55),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',56),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',56),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',57),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',57),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',58),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',58),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',59),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',59),
(N'Bài 1','https://youtu.be/zwGmLWz-zGU?si=exIbFqAAScbIVEe4',60),
(N'Bài 2','https://youtu.be/pRC56lX06wA?si=VEod7-62gpPI0jf1',60),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',61),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',61),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',62),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',62),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',63),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',63),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',64),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',64),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',65),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',65),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',66),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',66),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',67),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',67),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',68),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',68),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',69),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',69),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',70),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',70),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',71),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',71),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',72),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',72),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',73),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',73),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',74),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',74),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',75),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',75),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',76),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',76),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',77),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',77),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',78),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',78),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',79),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',79),
(N'Bài 1','https://youtu.be/gx4AHQ2g9Tw?si=7qOIJUrTfISBZhQz',80),
(N'Bài 2','https://youtu.be/i4fEZlVNwVs?si=oDYWEQ3por-pUbOE',80),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',81),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',81),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',82),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',82),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',83),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',83),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',84),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',84),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',85),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',85),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',86),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',86),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',87),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',87),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',88),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',88),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',89),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',89),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',90),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',90),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',91),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',91),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',92),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',92),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',93),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',93),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',94),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',94),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',95),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',95),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',96),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',96),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',97),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',97),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',98),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',98),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',99),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',99),
(N'Bài 1','https://youtu.be/XPPOvnYVYvY?si=wUGElS-zbHyk4ODr',100),
(N'Bài 2','https://youtu.be/IFlqAWh1Whs?si=fAJI6qJeY6p08g9r',100);

--câu hỏi, mỗi khóa 3 câu
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Python cơ bản là gì?', N'Lập trình Python cơ bản là một công nghệ phổ biến', N'Lập trình Python cơ bản là một công nghệ phổ biến', N'Lập trình Python cơ bản là một công cụ thiết kế', N'Lập trình Python cơ bản là một ngôn ngữ lập trình', N'Lập trình Python cơ bản là một framework', 1);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Python cơ bản là gì?', N'Lập trình Python cơ bản là một công nghệ phổ biến', N'Lập trình Python cơ bản là một công nghệ phổ biến', N'Lập trình Python cơ bản là một công cụ thiết kế', N'Lập trình Python cơ bản là một ngôn ngữ lập trình', N'Lập trình Python cơ bản là một framework', 1);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình Python cơ bản hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 1);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình Java cơ bản hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 2);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Java cơ bản thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 2);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình Java cơ bản hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 2);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình C++ từ cơ bản đến nâng cao hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 3);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình C++ từ cơ bản đến nâng cao hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 3);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình C++ từ cơ bản đến nâng cao hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 3);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình C# căn bản thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 4);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình C# căn bản thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 4);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình C# căn bản hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 4);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Go cơ bản thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 5);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Go cơ bản thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 5);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Go cơ bản là gì?', N'Lập trình Go cơ bản là một công nghệ phổ biến', N'Lập trình Go cơ bản là một công nghệ phổ biến', N'Lập trình Go cơ bản là một công cụ thiết kế', N'Lập trình Go cơ bản là một ngôn ngữ lập trình', N'Lập trình Go cơ bản là một framework', 5);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Rust là gì?', N'Lập trình Rust là một công nghệ phổ biến', N'Lập trình Rust là một công nghệ phổ biến', N'Lập trình Rust là một công cụ thiết kế', N'Lập trình Rust là một ngôn ngữ lập trình', N'Lập trình Rust là một framework', 6);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Rust thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 6);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình Rust hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 6);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình Kotlin hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 7);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Kotlin là gì?', N'Lập trình Kotlin là một công nghệ phổ biến', N'Lập trình Kotlin là một công nghệ phổ biến', N'Lập trình Kotlin là một công cụ thiết kế', N'Lập trình Kotlin là một ngôn ngữ lập trình', N'Lập trình Kotlin là một framework', 7);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình Kotlin hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 7);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Swift thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 8);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Swift thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 8);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Swift là gì?', N'Lập trình Swift là một công nghệ phổ biến', N'Lập trình Swift là một công nghệ phổ biến', N'Lập trình Swift là một công cụ thiết kế', N'Lập trình Swift là một ngôn ngữ lập trình', N'Lập trình Swift là một framework', 8);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình PHP cơ bản thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 9);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình PHP cơ bản hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 9);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình PHP cơ bản là gì?', N'Lập trình PHP cơ bản là một công nghệ phổ biến', N'Lập trình PHP cơ bản là một công nghệ phổ biến', N'Lập trình PHP cơ bản là một công cụ thiết kế', N'Lập trình PHP cơ bản là một ngôn ngữ lập trình', N'Lập trình PHP cơ bản là một framework', 9);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình Ruby hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 10);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Ruby thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 10);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình Ruby hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 10);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình TypeScript hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 11);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình TypeScript hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 11);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình TypeScript là gì?', N'Lập trình TypeScript là một công nghệ phổ biến', N'Lập trình TypeScript là một công nghệ phổ biến', N'Lập trình TypeScript là một công cụ thiết kế', N'Lập trình TypeScript là một ngôn ngữ lập trình', N'Lập trình TypeScript là một framework', 11);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình R là gì?', N'Lập trình R là một công nghệ phổ biến', N'Lập trình R là một công nghệ phổ biến', N'Lập trình R là một công cụ thiết kế', N'Lập trình R là một ngôn ngữ lập trình', N'Lập trình R là một framework', 12);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình R hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 12);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình R là gì?', N'Lập trình R là một công nghệ phổ biến', N'Lập trình R là một công nghệ phổ biến', N'Lập trình R là một công cụ thiết kế', N'Lập trình R là một ngôn ngữ lập trình', N'Lập trình R là một framework', 12);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Scala thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 13);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Scala là gì?', N'Lập trình Scala là một công nghệ phổ biến', N'Lập trình Scala là một công nghệ phổ biến', N'Lập trình Scala là một công cụ thiết kế', N'Lập trình Scala là một ngôn ngữ lập trình', N'Lập trình Scala là một framework', 13);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình Scala hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 13);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Perl là gì?', N'Lập trình Perl là một công nghệ phổ biến', N'Lập trình Perl là một công nghệ phổ biến', N'Lập trình Perl là một công cụ thiết kế', N'Lập trình Perl là một ngôn ngữ lập trình', N'Lập trình Perl là một framework', 14);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Perl thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 14);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Perl là gì?', N'Lập trình Perl là một công nghệ phổ biến', N'Lập trình Perl là một công nghệ phổ biến', N'Lập trình Perl là một công cụ thiết kế', N'Lập trình Perl là một ngôn ngữ lập trình', N'Lập trình Perl là một framework', 14);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Lua thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 15);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình Lua hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 15);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Lua thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 15);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Haskell là gì?', N'Lập trình Haskell là một công nghệ phổ biến', N'Lập trình Haskell là một công nghệ phổ biến', N'Lập trình Haskell là một công cụ thiết kế', N'Lập trình Haskell là một ngôn ngữ lập trình', N'Lập trình Haskell là một framework', 16);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Haskell thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 16);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Haskell là gì?', N'Lập trình Haskell là một công nghệ phổ biến', N'Lập trình Haskell là một công nghệ phổ biến', N'Lập trình Haskell là một công cụ thiết kế', N'Lập trình Haskell là một ngôn ngữ lập trình', N'Lập trình Haskell là một framework', 16);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Matlab là gì?', N'Lập trình Matlab là một công nghệ phổ biến', N'Lập trình Matlab là một công nghệ phổ biến', N'Lập trình Matlab là một công cụ thiết kế', N'Lập trình Matlab là một ngôn ngữ lập trình', N'Lập trình Matlab là một framework', 17);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Matlab thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 17);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Matlab là gì?', N'Lập trình Matlab là một công nghệ phổ biến', N'Lập trình Matlab là một công nghệ phổ biến', N'Lập trình Matlab là một công cụ thiết kế', N'Lập trình Matlab là một ngôn ngữ lập trình', N'Lập trình Matlab là một framework', 17);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Shell Script thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 18);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Shell Script là gì?', N'Lập trình Shell Script là một công nghệ phổ biến', N'Lập trình Shell Script là một công nghệ phổ biến', N'Lập trình Shell Script là một công cụ thiết kế', N'Lập trình Shell Script là một ngôn ngữ lập trình', N'Lập trình Shell Script là một framework', 18);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Shell Script thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 18);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình Assembly hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 19);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Assembly là gì?', N'Lập trình Assembly là một công nghệ phổ biến', N'Lập trình Assembly là một công nghệ phổ biến', N'Lập trình Assembly là một công cụ thiết kế', N'Lập trình Assembly là một ngôn ngữ lập trình', N'Lập trình Assembly là một framework', 19);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình Assembly thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 19);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình VBA hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 20);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Lập trình VBA hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 20);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Lập trình VBA là gì?', N'Lập trình VBA là một công nghệ phổ biến', N'Lập trình VBA là một công nghệ phổ biến', N'Lập trình VBA là một công cụ thiết kế', N'Lập trình VBA là một ngôn ngữ lập trình', N'Lập trình VBA là một framework', 20);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'HTML & CSS cơ bản thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 21);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'HTML & CSS cơ bản là gì?', N'HTML & CSS cơ bản là một công nghệ phổ biến', N'HTML & CSS cơ bản là một công nghệ phổ biến', N'HTML & CSS cơ bản là một công cụ thiết kế', N'HTML & CSS cơ bản là một ngôn ngữ lập trình', N'HTML & CSS cơ bản là một framework', 21);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'HTML & CSS cơ bản thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 21);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra JavaScript cơ bản hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 22);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'JavaScript cơ bản thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 22);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra JavaScript cơ bản hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 22);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Vue.js toàn tập hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 23);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Vue.js toàn tập hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 23);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Vue.js toàn tập hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 23);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'React.js toàn tập thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 24);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'React.js toàn tập thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 24);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra React.js toàn tập hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 24);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Angular toàn tập thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 25);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Angular toàn tập là gì?', N'Angular toàn tập là một công nghệ phổ biến', N'Angular toàn tập là một công nghệ phổ biến', N'Angular toàn tập là một công cụ thiết kế', N'Angular toàn tập là một ngôn ngữ lập trình', N'Angular toàn tập là một framework', 25);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Angular toàn tập hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 25);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Bootstrap hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 26);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Bootstrap thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 26);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Bootstrap là gì?', N'Bootstrap là một công nghệ phổ biến', N'Bootstrap là một công nghệ phổ biến', N'Bootstrap là một công cụ thiết kế', N'Bootstrap là một ngôn ngữ lập trình', N'Bootstrap là một framework', 26);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Tailwind CSS hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 27);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Tailwind CSS hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 27);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Tailwind CSS là gì?', N'Tailwind CSS là một công nghệ phổ biến', N'Tailwind CSS là một công nghệ phổ biến', N'Tailwind CSS là một công cụ thiết kế', N'Tailwind CSS là một ngôn ngữ lập trình', N'Tailwind CSS là một framework', 27);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Node.js cơ bản hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 28);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Node.js cơ bản là gì?', N'Node.js cơ bản là một công nghệ phổ biến', N'Node.js cơ bản là một công nghệ phổ biến', N'Node.js cơ bản là một công cụ thiết kế', N'Node.js cơ bản là một ngôn ngữ lập trình', N'Node.js cơ bản là một framework', 28);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Node.js cơ bản là gì?', N'Node.js cơ bản là một công nghệ phổ biến', N'Node.js cơ bản là một công nghệ phổ biến', N'Node.js cơ bản là một công cụ thiết kế', N'Node.js cơ bản là một ngôn ngữ lập trình', N'Node.js cơ bản là một framework', 28);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Express.js là gì?', N'Express.js là một công nghệ phổ biến', N'Express.js là một công nghệ phổ biến', N'Express.js là một công cụ thiết kế', N'Express.js là một ngôn ngữ lập trình', N'Express.js là một framework', 29);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Express.js là gì?', N'Express.js là một công nghệ phổ biến', N'Express.js là một công nghệ phổ biến', N'Express.js là một công cụ thiết kế', N'Express.js là một ngôn ngữ lập trình', N'Express.js là một framework', 29);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Express.js hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 29);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Next.js là gì?', N'Next.js là một công nghệ phổ biến', N'Next.js là một công nghệ phổ biến', N'Next.js là một công cụ thiết kế', N'Next.js là một ngôn ngữ lập trình', N'Next.js là một framework', 30);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Next.js hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 30);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Next.js là gì?', N'Next.js là một công nghệ phổ biến', N'Next.js là một công nghệ phổ biến', N'Next.js là một công cụ thiết kế', N'Next.js là một ngôn ngữ lập trình', N'Next.js là một framework', 30);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Nuxt.js hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 31);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Nuxt.js thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 31);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Nuxt.js hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 31);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'PHP & Laravel là gì?', N'PHP & Laravel là một công nghệ phổ biến', N'PHP & Laravel là một công nghệ phổ biến', N'PHP & Laravel là một công cụ thiết kế', N'PHP & Laravel là một ngôn ngữ lập trình', N'PHP & Laravel là một framework', 32);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'PHP & Laravel thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 32);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra PHP & Laravel hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 32);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'ASP.NET Core MVC thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 33);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'ASP.NET Core MVC là gì?', N'ASP.NET Core MVC là một công nghệ phổ biến', N'ASP.NET Core MVC là một công nghệ phổ biến', N'ASP.NET Core MVC là một công cụ thiết kế', N'ASP.NET Core MVC là một ngôn ngữ lập trình', N'ASP.NET Core MVC là một framework', 33);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra ASP.NET Core MVC hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 33);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Django là gì?', N'Django là một công nghệ phổ biến', N'Django là một công nghệ phổ biến', N'Django là một công cụ thiết kế', N'Django là một ngôn ngữ lập trình', N'Django là một framework', 34);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Django là gì?', N'Django là một công nghệ phổ biến', N'Django là một công nghệ phổ biến', N'Django là một công cụ thiết kế', N'Django là một ngôn ngữ lập trình', N'Django là một framework', 34);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Django là gì?', N'Django là một công nghệ phổ biến', N'Django là một công nghệ phổ biến', N'Django là một công cụ thiết kế', N'Django là một ngôn ngữ lập trình', N'Django là một framework', 34);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Flask thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 35);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Flask thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 35);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Flask hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 35);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ruby on Rails là gì?', N'Ruby on Rails là một công nghệ phổ biến', N'Ruby on Rails là một công nghệ phổ biến', N'Ruby on Rails là một công cụ thiết kế', N'Ruby on Rails là một ngôn ngữ lập trình', N'Ruby on Rails là một framework', 36);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ruby on Rails thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 36);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Ruby on Rails hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 36);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'WordPress thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 37);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'WordPress thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 37);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'WordPress thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 37);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Shopify Development là gì?', N'Shopify Development là một công nghệ phổ biến', N'Shopify Development là một công nghệ phổ biến', N'Shopify Development là một công cụ thiết kế', N'Shopify Development là một ngôn ngữ lập trình', N'Shopify Development là một framework', 38);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Shopify Development là gì?', N'Shopify Development là một công nghệ phổ biến', N'Shopify Development là một công nghệ phổ biến', N'Shopify Development là một công cụ thiết kế', N'Shopify Development là một ngôn ngữ lập trình', N'Shopify Development là một framework', 38);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Shopify Development thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 38);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Magento Development hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 39);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Magento Development hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 39);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Magento Development hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 39);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Web Security cơ bản hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 40);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Web Security cơ bản là gì?', N'Web Security cơ bản là một công nghệ phổ biến', N'Web Security cơ bản là một công nghệ phổ biến', N'Web Security cơ bản là một công cụ thiết kế', N'Web Security cơ bản là một ngôn ngữ lập trình', N'Web Security cơ bản là một framework', 40);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Web Security cơ bản thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 40);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra SQL Cơ Bản hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 41);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'SQL Cơ Bản là gì?', N'SQL Cơ Bản là một công nghệ phổ biến', N'SQL Cơ Bản là một công nghệ phổ biến', N'SQL Cơ Bản là một công cụ thiết kế', N'SQL Cơ Bản là một ngôn ngữ lập trình', N'SQL Cơ Bản là một framework', 41);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'SQL Cơ Bản là gì?', N'SQL Cơ Bản là một công nghệ phổ biến', N'SQL Cơ Bản là một công nghệ phổ biến', N'SQL Cơ Bản là một công cụ thiết kế', N'SQL Cơ Bản là một ngôn ngữ lập trình', N'SQL Cơ Bản là một framework', 41);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Quản trị Cơ sở dữ liệu MySQL là gì?', N'Quản trị Cơ sở dữ liệu MySQL là một công nghệ phổ biến', N'Quản trị Cơ sở dữ liệu MySQL là một công nghệ phổ biến', N'Quản trị Cơ sở dữ liệu MySQL là một công cụ thiết kế', N'Quản trị Cơ sở dữ liệu MySQL là một ngôn ngữ lập trình', N'Quản trị Cơ sở dữ liệu MySQL là một framework', 42);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Quản trị Cơ sở dữ liệu MySQL thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 42);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Quản trị Cơ sở dữ liệu MySQL thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 42);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'PostgreSQL Toàn Tập là gì?', N'PostgreSQL Toàn Tập là một công nghệ phổ biến', N'PostgreSQL Toàn Tập là một công nghệ phổ biến', N'PostgreSQL Toàn Tập là một công cụ thiết kế', N'PostgreSQL Toàn Tập là một ngôn ngữ lập trình', N'PostgreSQL Toàn Tập là một framework', 43);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'PostgreSQL Toàn Tập thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 43);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra PostgreSQL Toàn Tập hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 43);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Thiết kế Cơ sở dữ liệu thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 44);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Thiết kế Cơ sở dữ liệu hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 44);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Thiết kế Cơ sở dữ liệu hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 44);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra SQL Server Cơ Bản hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 45);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra SQL Server Cơ Bản hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 45);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'SQL Server Cơ Bản là gì?', N'SQL Server Cơ Bản là một công nghệ phổ biến', N'SQL Server Cơ Bản là một công nghệ phổ biến', N'SQL Server Cơ Bản là một công cụ thiết kế', N'SQL Server Cơ Bản là một ngôn ngữ lập trình', N'SQL Server Cơ Bản là một framework', 45);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'SQL Server Nâng Cao thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 46);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'SQL Server Nâng Cao thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 46);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'SQL Server Nâng Cao là gì?', N'SQL Server Nâng Cao là một công nghệ phổ biến', N'SQL Server Nâng Cao là một công nghệ phổ biến', N'SQL Server Nâng Cao là một công cụ thiết kế', N'SQL Server Nâng Cao là một ngôn ngữ lập trình', N'SQL Server Nâng Cao là một framework', 46);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra NoSQL với MongoDB hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 47);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'NoSQL với MongoDB thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 47);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'NoSQL với MongoDB là gì?', N'NoSQL với MongoDB là một công nghệ phổ biến', N'NoSQL với MongoDB là một công nghệ phổ biến', N'NoSQL với MongoDB là một công cụ thiết kế', N'NoSQL với MongoDB là một ngôn ngữ lập trình', N'NoSQL với MongoDB là một framework', 47);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Redis cho Người mới hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 48);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Redis cho Người mới thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 48);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Redis cho Người mới là gì?', N'Redis cho Người mới là một công nghệ phổ biến', N'Redis cho Người mới là một công nghệ phổ biến', N'Redis cho Người mới là một công cụ thiết kế', N'Redis cho Người mới là một ngôn ngữ lập trình', N'Redis cho Người mới là một framework', 48);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Oracle Database 12c thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 49);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Oracle Database 12c thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 49);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Oracle Database 12c thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 49);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Data Warehousing thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 50);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Data Warehousing hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 50);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Data Warehousing là gì?', N'Data Warehousing là một công nghệ phổ biến', N'Data Warehousing là một công nghệ phổ biến', N'Data Warehousing là một công cụ thiết kế', N'Data Warehousing là một ngôn ngữ lập trình', N'Data Warehousing là một framework', 50);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Data Modeling hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 51);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Data Modeling hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 51);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Data Modeling thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 51);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Backup & Restore Database hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 52);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Backup & Restore Database hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 52);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Backup & Restore Database hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 52);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Tối ưu hóa Truy vấn SQL hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 53);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Tối ưu hóa Truy vấn SQL là gì?', N'Tối ưu hóa Truy vấn SQL là một công nghệ phổ biến', N'Tối ưu hóa Truy vấn SQL là một công nghệ phổ biến', N'Tối ưu hóa Truy vấn SQL là một công cụ thiết kế', N'Tối ưu hóa Truy vấn SQL là một ngôn ngữ lập trình', N'Tối ưu hóa Truy vấn SQL là một framework', 53);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Tối ưu hóa Truy vấn SQL hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 53);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'SQLite cho Ứng dụng di động là gì?', N'SQLite cho Ứng dụng di động là một công nghệ phổ biến', N'SQLite cho Ứng dụng di động là một công nghệ phổ biến', N'SQLite cho Ứng dụng di động là một công cụ thiết kế', N'SQLite cho Ứng dụng di động là một ngôn ngữ lập trình', N'SQLite cho Ứng dụng di động là một framework', 54);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'SQLite cho Ứng dụng di động thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 54);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra SQLite cho Ứng dụng di động hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 54);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Big Data với Hadoop thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 55);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Big Data với Hadoop hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 55);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Big Data với Hadoop hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 55);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra ETL Fundamentals hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 56);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'ETL Fundamentals thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 56);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'ETL Fundamentals là gì?', N'ETL Fundamentals là một công nghệ phổ biến', N'ETL Fundamentals là một công nghệ phổ biến', N'ETL Fundamentals là một công cụ thiết kế', N'ETL Fundamentals là một ngôn ngữ lập trình', N'ETL Fundamentals là một framework', 56);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'MariaDB cho Doanh nghiệp là gì?', N'MariaDB cho Doanh nghiệp là một công nghệ phổ biến', N'MariaDB cho Doanh nghiệp là một công nghệ phổ biến', N'MariaDB cho Doanh nghiệp là một công cụ thiết kế', N'MariaDB cho Doanh nghiệp là một ngôn ngữ lập trình', N'MariaDB cho Doanh nghiệp là một framework', 57);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra MariaDB cho Doanh nghiệp hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 57);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra MariaDB cho Doanh nghiệp hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 57);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Neo4j Graph Database thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 58);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Neo4j Graph Database là gì?', N'Neo4j Graph Database là một công nghệ phổ biến', N'Neo4j Graph Database là một công nghệ phổ biến', N'Neo4j Graph Database là một công cụ thiết kế', N'Neo4j Graph Database là một ngôn ngữ lập trình', N'Neo4j Graph Database là một framework', 58);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Neo4j Graph Database thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 58);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Database Security hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 59);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Database Security hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 59);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Database Security hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 59);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Cloud Database với AWS RDS thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 60);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Cloud Database với AWS RDS là gì?', N'Cloud Database với AWS RDS là một công nghệ phổ biến', N'Cloud Database với AWS RDS là một công nghệ phổ biến', N'Cloud Database với AWS RDS là một công cụ thiết kế', N'Cloud Database với AWS RDS là một ngôn ngữ lập trình', N'Cloud Database với AWS RDS là một framework', 60);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Cloud Database với AWS RDS hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 60);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Nhập môn Trí tuệ nhân tạo là gì?', N'Nhập môn Trí tuệ nhân tạo là một công nghệ phổ biến', N'Nhập môn Trí tuệ nhân tạo là một công nghệ phổ biến', N'Nhập môn Trí tuệ nhân tạo là một công cụ thiết kế', N'Nhập môn Trí tuệ nhân tạo là một ngôn ngữ lập trình', N'Nhập môn Trí tuệ nhân tạo là một framework', 61);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Nhập môn Trí tuệ nhân tạo hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 61);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Nhập môn Trí tuệ nhân tạo hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 61);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Machine Learning cơ bản hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 62);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Machine Learning cơ bản là gì?', N'Machine Learning cơ bản là một công nghệ phổ biến', N'Machine Learning cơ bản là một công nghệ phổ biến', N'Machine Learning cơ bản là một công cụ thiết kế', N'Machine Learning cơ bản là một ngôn ngữ lập trình', N'Machine Learning cơ bản là một framework', 62);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Machine Learning cơ bản hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 62);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Xây dựng mô hình học sâu với TensorFlow hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 63);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Xây dựng mô hình học sâu với TensorFlow thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 63);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Xây dựng mô hình học sâu với TensorFlow hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 63);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ứng dụng AI trong xử lý ảnh là gì?', N'Ứng dụng AI trong xử lý ảnh là một công nghệ phổ biến', N'Ứng dụng AI trong xử lý ảnh là một công nghệ phổ biến', N'Ứng dụng AI trong xử lý ảnh là một công cụ thiết kế', N'Ứng dụng AI trong xử lý ảnh là một ngôn ngữ lập trình', N'Ứng dụng AI trong xử lý ảnh là một framework', 64);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ứng dụng AI trong xử lý ảnh thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 64);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ứng dụng AI trong xử lý ảnh thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 64);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Xử lý ngôn ngữ tự nhiên (NLP) là gì?', N'Xử lý ngôn ngữ tự nhiên (NLP) là một công nghệ phổ biến', N'Xử lý ngôn ngữ tự nhiên (NLP) là một công nghệ phổ biến', N'Xử lý ngôn ngữ tự nhiên (NLP) là một công cụ thiết kế', N'Xử lý ngôn ngữ tự nhiên (NLP) là một ngôn ngữ lập trình', N'Xử lý ngôn ngữ tự nhiên (NLP) là một framework', 65);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Xử lý ngôn ngữ tự nhiên (NLP) là gì?', N'Xử lý ngôn ngữ tự nhiên (NLP) là một công nghệ phổ biến', N'Xử lý ngôn ngữ tự nhiên (NLP) là một công nghệ phổ biến', N'Xử lý ngôn ngữ tự nhiên (NLP) là một công cụ thiết kế', N'Xử lý ngôn ngữ tự nhiên (NLP) là một ngôn ngữ lập trình', N'Xử lý ngôn ngữ tự nhiên (NLP) là một framework', 65);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Xử lý ngôn ngữ tự nhiên (NLP) là gì?', N'Xử lý ngôn ngữ tự nhiên (NLP) là một công nghệ phổ biến', N'Xử lý ngôn ngữ tự nhiên (NLP) là một công nghệ phổ biến', N'Xử lý ngôn ngữ tự nhiên (NLP) là một công cụ thiết kế', N'Xử lý ngôn ngữ tự nhiên (NLP) là một ngôn ngữ lập trình', N'Xử lý ngôn ngữ tự nhiên (NLP) là một framework', 65);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'AI trong tài chính là gì?', N'AI trong tài chính là một công nghệ phổ biến', N'AI trong tài chính là một công nghệ phổ biến', N'AI trong tài chính là một công cụ thiết kế', N'AI trong tài chính là một ngôn ngữ lập trình', N'AI trong tài chính là một framework', 66);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'AI trong tài chính thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 66);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'AI trong tài chính là gì?', N'AI trong tài chính là một công nghệ phổ biến', N'AI trong tài chính là một công nghệ phổ biến', N'AI trong tài chính là một công cụ thiết kế', N'AI trong tài chính là một ngôn ngữ lập trình', N'AI trong tài chính là một framework', 66);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Reinforcement Learning là gì?', N'Reinforcement Learning là một công nghệ phổ biến', N'Reinforcement Learning là một công nghệ phổ biến', N'Reinforcement Learning là một công cụ thiết kế', N'Reinforcement Learning là một ngôn ngữ lập trình', N'Reinforcement Learning là một framework', 67);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Reinforcement Learning là gì?', N'Reinforcement Learning là một công nghệ phổ biến', N'Reinforcement Learning là một công nghệ phổ biến', N'Reinforcement Learning là một công cụ thiết kế', N'Reinforcement Learning là một ngôn ngữ lập trình', N'Reinforcement Learning là một framework', 67);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Reinforcement Learning hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 67);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra AI trong thương mại điện tử hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 68);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra AI trong thương mại điện tử hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 68);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'AI trong thương mại điện tử là gì?', N'AI trong thương mại điện tử là một công nghệ phổ biến', N'AI trong thương mại điện tử là một công nghệ phổ biến', N'AI trong thương mại điện tử là một công cụ thiết kế', N'AI trong thương mại điện tử là một ngôn ngữ lập trình', N'AI trong thương mại điện tử là một framework', 68);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Phân loại hình ảnh với CNN thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 69);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Phân loại hình ảnh với CNN thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 69);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Phân loại hình ảnh với CNN hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 69);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Phát hiện gian lận bằng Machine Learning hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 70);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Phát hiện gian lận bằng Machine Learning là gì?', N'Phát hiện gian lận bằng Machine Learning là một công nghệ phổ biến', N'Phát hiện gian lận bằng Machine Learning là một công nghệ phổ biến', N'Phát hiện gian lận bằng Machine Learning là một công cụ thiết kế', N'Phát hiện gian lận bằng Machine Learning là một ngôn ngữ lập trình', N'Phát hiện gian lận bằng Machine Learning là một framework', 70);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Phát hiện gian lận bằng Machine Learning hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 70);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Chatbot AI thông minh thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 71);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Chatbot AI thông minh là gì?', N'Chatbot AI thông minh là một công nghệ phổ biến', N'Chatbot AI thông minh là một công nghệ phổ biến', N'Chatbot AI thông minh là một công cụ thiết kế', N'Chatbot AI thông minh là một ngôn ngữ lập trình', N'Chatbot AI thông minh là một framework', 71);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Chatbot AI thông minh hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 71);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'AI trong y tế thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 72);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra AI trong y tế hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 72);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'AI trong y tế thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 72);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Thị giác máy tính nâng cao là gì?', N'Thị giác máy tính nâng cao là một công nghệ phổ biến', N'Thị giác máy tính nâng cao là một công nghệ phổ biến', N'Thị giác máy tính nâng cao là một công cụ thiết kế', N'Thị giác máy tính nâng cao là một ngôn ngữ lập trình', N'Thị giác máy tính nâng cao là một framework', 73);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Thị giác máy tính nâng cao là gì?', N'Thị giác máy tính nâng cao là một công nghệ phổ biến', N'Thị giác máy tính nâng cao là một công nghệ phổ biến', N'Thị giác máy tính nâng cao là một công cụ thiết kế', N'Thị giác máy tính nâng cao là một ngôn ngữ lập trình', N'Thị giác máy tính nâng cao là một framework', 73);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Thị giác máy tính nâng cao thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 73);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Deep Learning với PyTorch thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 74);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Deep Learning với PyTorch là gì?', N'Deep Learning với PyTorch là một công nghệ phổ biến', N'Deep Learning với PyTorch là một công nghệ phổ biến', N'Deep Learning với PyTorch là một công cụ thiết kế', N'Deep Learning với PyTorch là một ngôn ngữ lập trình', N'Deep Learning với PyTorch là một framework', 74);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Deep Learning với PyTorch là gì?', N'Deep Learning với PyTorch là một công nghệ phổ biến', N'Deep Learning với PyTorch là một công nghệ phổ biến', N'Deep Learning với PyTorch là một công cụ thiết kế', N'Deep Learning với PyTorch là một ngôn ngữ lập trình', N'Deep Learning với PyTorch là một framework', 74);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'AI trong nhận diện giọng nói là gì?', N'AI trong nhận diện giọng nói là một công nghệ phổ biến', N'AI trong nhận diện giọng nói là một công nghệ phổ biến', N'AI trong nhận diện giọng nói là một công cụ thiết kế', N'AI trong nhận diện giọng nói là một ngôn ngữ lập trình', N'AI trong nhận diện giọng nói là một framework', 75);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'AI trong nhận diện giọng nói là gì?', N'AI trong nhận diện giọng nói là một công nghệ phổ biến', N'AI trong nhận diện giọng nói là một công nghệ phổ biến', N'AI trong nhận diện giọng nói là một công cụ thiết kế', N'AI trong nhận diện giọng nói là một ngôn ngữ lập trình', N'AI trong nhận diện giọng nói là một framework', 75);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'AI trong nhận diện giọng nói là gì?', N'AI trong nhận diện giọng nói là một công nghệ phổ biến', N'AI trong nhận diện giọng nói là một công nghệ phổ biến', N'AI trong nhận diện giọng nói là một công cụ thiết kế', N'AI trong nhận diện giọng nói là một ngôn ngữ lập trình', N'AI trong nhận diện giọng nói là một framework', 75);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Tự động hóa với AI hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 76);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Tự động hóa với AI là gì?', N'Tự động hóa với AI là một công nghệ phổ biến', N'Tự động hóa với AI là một công nghệ phổ biến', N'Tự động hóa với AI là một công cụ thiết kế', N'Tự động hóa với AI là một ngôn ngữ lập trình', N'Tự động hóa với AI là một framework', 76);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Tự động hóa với AI là gì?', N'Tự động hóa với AI là một công nghệ phổ biến', N'Tự động hóa với AI là một công nghệ phổ biến', N'Tự động hóa với AI là một công cụ thiết kế', N'Tự động hóa với AI là một ngôn ngữ lập trình', N'Tự động hóa với AI là một framework', 76);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Học máy có giám sát và không giám sát hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 77);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Học máy có giám sát và không giám sát thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 77);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Học máy có giám sát và không giám sát thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 77);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'AI trong ngành game thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 78);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra AI trong ngành game hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 78);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'AI trong ngành game thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 78);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Dự đoán chuỗi thời gian bằng AI thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 79);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Dự đoán chuỗi thời gian bằng AI hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 79);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Dự đoán chuỗi thời gian bằng AI hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 79);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'AI Ethics & Responsible AI là gì?', N'AI Ethics & Responsible AI là một công nghệ phổ biến', N'AI Ethics & Responsible AI là một công nghệ phổ biến', N'AI Ethics & Responsible AI là một công cụ thiết kế', N'AI Ethics & Responsible AI là một ngôn ngữ lập trình', N'AI Ethics & Responsible AI là một framework', 80);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra AI Ethics & Responsible AI hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 80);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'AI Ethics & Responsible AI là gì?', N'AI Ethics & Responsible AI là một công nghệ phổ biến', N'AI Ethics & Responsible AI là một công nghệ phổ biến', N'AI Ethics & Responsible AI là một công cụ thiết kế', N'AI Ethics & Responsible AI là một ngôn ngữ lập trình', N'AI Ethics & Responsible AI là một framework', 80);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Nhập môn An ninh mạng là gì?', N'Nhập môn An ninh mạng là một công nghệ phổ biến', N'Nhập môn An ninh mạng là một công nghệ phổ biến', N'Nhập môn An ninh mạng là một công cụ thiết kế', N'Nhập môn An ninh mạng là một ngôn ngữ lập trình', N'Nhập môn An ninh mạng là một framework', 81);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Nhập môn An ninh mạng thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 81);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Nhập môn An ninh mạng là gì?', N'Nhập môn An ninh mạng là một công nghệ phổ biến', N'Nhập môn An ninh mạng là một công nghệ phổ biến', N'Nhập môn An ninh mạng là một công cụ thiết kế', N'Nhập môn An ninh mạng là một ngôn ngữ lập trình', N'Nhập môn An ninh mạng là một framework', 81);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Bảo mật mạng máy tính là gì?', N'Bảo mật mạng máy tính là một công nghệ phổ biến', N'Bảo mật mạng máy tính là một công nghệ phổ biến', N'Bảo mật mạng máy tính là một công cụ thiết kế', N'Bảo mật mạng máy tính là một ngôn ngữ lập trình', N'Bảo mật mạng máy tính là một framework', 82);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Bảo mật mạng máy tính hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 82);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Bảo mật mạng máy tính hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 82);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Phòng chống tấn công DDoS là gì?', N'Phòng chống tấn công DDoS là một công nghệ phổ biến', N'Phòng chống tấn công DDoS là một công nghệ phổ biến', N'Phòng chống tấn công DDoS là một công cụ thiết kế', N'Phòng chống tấn công DDoS là một ngôn ngữ lập trình', N'Phòng chống tấn công DDoS là một framework', 83);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Phòng chống tấn công DDoS là gì?', N'Phòng chống tấn công DDoS là một công nghệ phổ biến', N'Phòng chống tấn công DDoS là một công nghệ phổ biến', N'Phòng chống tấn công DDoS là một công cụ thiết kế', N'Phòng chống tấn công DDoS là một ngôn ngữ lập trình', N'Phòng chống tấn công DDoS là một framework', 83);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Phòng chống tấn công DDoS hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 83);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Bảo mật ứng dụng web hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 84);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Bảo mật ứng dụng web là gì?', N'Bảo mật ứng dụng web là một công nghệ phổ biến', N'Bảo mật ứng dụng web là một công nghệ phổ biến', N'Bảo mật ứng dụng web là một công cụ thiết kế', N'Bảo mật ứng dụng web là một ngôn ngữ lập trình', N'Bảo mật ứng dụng web là một framework', 84);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Bảo mật ứng dụng web hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 84);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Mã hóa dữ liệu nâng cao là gì?', N'Mã hóa dữ liệu nâng cao là một công nghệ phổ biến', N'Mã hóa dữ liệu nâng cao là một công nghệ phổ biến', N'Mã hóa dữ liệu nâng cao là một công cụ thiết kế', N'Mã hóa dữ liệu nâng cao là một ngôn ngữ lập trình', N'Mã hóa dữ liệu nâng cao là một framework', 85);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Mã hóa dữ liệu nâng cao thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 85);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Mã hóa dữ liệu nâng cao hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 85);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Kiểm thử xâm nhập (PenTest) là gì?', N'Kiểm thử xâm nhập (PenTest) là một công nghệ phổ biến', N'Kiểm thử xâm nhập (PenTest) là một công nghệ phổ biến', N'Kiểm thử xâm nhập (PenTest) là một công cụ thiết kế', N'Kiểm thử xâm nhập (PenTest) là một ngôn ngữ lập trình', N'Kiểm thử xâm nhập (PenTest) là một framework', 86);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Kiểm thử xâm nhập (PenTest) thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 86);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Kiểm thử xâm nhập (PenTest) là gì?', N'Kiểm thử xâm nhập (PenTest) là một công nghệ phổ biến', N'Kiểm thử xâm nhập (PenTest) là một công nghệ phổ biến', N'Kiểm thử xâm nhập (PenTest) là một công cụ thiết kế', N'Kiểm thử xâm nhập (PenTest) là một ngôn ngữ lập trình', N'Kiểm thử xâm nhập (PenTest) là một framework', 86);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'An toàn thông tin trong doanh nghiệp thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 87);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'An toàn thông tin trong doanh nghiệp là gì?', N'An toàn thông tin trong doanh nghiệp là một công nghệ phổ biến', N'An toàn thông tin trong doanh nghiệp là một công nghệ phổ biến', N'An toàn thông tin trong doanh nghiệp là một công cụ thiết kế', N'An toàn thông tin trong doanh nghiệp là một ngôn ngữ lập trình', N'An toàn thông tin trong doanh nghiệp là một framework', 87);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'An toàn thông tin trong doanh nghiệp thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 87);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Phát hiện và xử lý sự cố bảo mật hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 88);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Phát hiện và xử lý sự cố bảo mật hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 88);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Phát hiện và xử lý sự cố bảo mật thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 88);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Quản trị bảo mật hệ điều hành là gì?', N'Quản trị bảo mật hệ điều hành là một công nghệ phổ biến', N'Quản trị bảo mật hệ điều hành là một công nghệ phổ biến', N'Quản trị bảo mật hệ điều hành là một công cụ thiết kế', N'Quản trị bảo mật hệ điều hành là một ngôn ngữ lập trình', N'Quản trị bảo mật hệ điều hành là một framework', 89);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Quản trị bảo mật hệ điều hành hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 89);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Quản trị bảo mật hệ điều hành là gì?', N'Quản trị bảo mật hệ điều hành là một công nghệ phổ biến', N'Quản trị bảo mật hệ điều hành là một công nghệ phổ biến', N'Quản trị bảo mật hệ điều hành là một công cụ thiết kế', N'Quản trị bảo mật hệ điều hành là một ngôn ngữ lập trình', N'Quản trị bảo mật hệ điều hành là một framework', 89);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Bảo mật API là gì?', N'Bảo mật API là một công nghệ phổ biến', N'Bảo mật API là một công nghệ phổ biến', N'Bảo mật API là một công cụ thiết kế', N'Bảo mật API là một ngôn ngữ lập trình', N'Bảo mật API là một framework', 90);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Bảo mật API thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 90);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Bảo mật API là gì?', N'Bảo mật API là một công nghệ phổ biến', N'Bảo mật API là một công nghệ phổ biến', N'Bảo mật API là một công cụ thiết kế', N'Bảo mật API là một ngôn ngữ lập trình', N'Bảo mật API là một framework', 90);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Phân tích mã độc là gì?', N'Phân tích mã độc là một công nghệ phổ biến', N'Phân tích mã độc là một công nghệ phổ biến', N'Phân tích mã độc là một công cụ thiết kế', N'Phân tích mã độc là một ngôn ngữ lập trình', N'Phân tích mã độc là một framework', 91);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Phân tích mã độc thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 91);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Phân tích mã độc là gì?', N'Phân tích mã độc là một công nghệ phổ biến', N'Phân tích mã độc là một công nghệ phổ biến', N'Phân tích mã độc là một công cụ thiết kế', N'Phân tích mã độc là một ngôn ngữ lập trình', N'Phân tích mã độc là một framework', 91);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Tường lửa và IDS/IPS thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 92);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Tường lửa và IDS/IPS hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 92);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Tường lửa và IDS/IPS hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 92);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Xác thực đa yếu tố (MFA) thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 93);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Xác thực đa yếu tố (MFA) hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 93);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Xác thực đa yếu tố (MFA) là gì?', N'Xác thực đa yếu tố (MFA) là một công nghệ phổ biến', N'Xác thực đa yếu tố (MFA) là một công nghệ phổ biến', N'Xác thực đa yếu tố (MFA) là một công cụ thiết kế', N'Xác thực đa yếu tố (MFA) là một ngôn ngữ lập trình', N'Xác thực đa yếu tố (MFA) là một framework', 93);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Bảo mật điện toán đám mây thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 94);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Bảo mật điện toán đám mây thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 94);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Bảo mật điện toán đám mây là gì?', N'Bảo mật điện toán đám mây là một công nghệ phổ biến', N'Bảo mật điện toán đám mây là một công nghệ phổ biến', N'Bảo mật điện toán đám mây là một công cụ thiết kế', N'Bảo mật điện toán đám mây là một ngôn ngữ lập trình', N'Bảo mật điện toán đám mây là một framework', 94);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'An ninh mạng di động thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 95);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'An ninh mạng di động thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 95);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'An ninh mạng di động là gì?', N'An ninh mạng di động là một công nghệ phổ biến', N'An ninh mạng di động là một công nghệ phổ biến', N'An ninh mạng di động là một công cụ thiết kế', N'An ninh mạng di động là một ngôn ngữ lập trình', N'An ninh mạng di động là một framework', 95);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Điều tra số (Digital Forensics) là gì?', N'Điều tra số (Digital Forensics) là một công nghệ phổ biến', N'Điều tra số (Digital Forensics) là một công nghệ phổ biến', N'Điều tra số (Digital Forensics) là một công cụ thiết kế', N'Điều tra số (Digital Forensics) là một ngôn ngữ lập trình', N'Điều tra số (Digital Forensics) là một framework', 96);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Điều tra số (Digital Forensics) hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 96);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Điều tra số (Digital Forensics) là gì?', N'Điều tra số (Digital Forensics) là một công nghệ phổ biến', N'Điều tra số (Digital Forensics) là một công nghệ phổ biến', N'Điều tra số (Digital Forensics) là một công cụ thiết kế', N'Điều tra số (Digital Forensics) là một ngôn ngữ lập trình', N'Điều tra số (Digital Forensics) là một framework', 96);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Bảo mật IoT là gì?', N'Bảo mật IoT là một công nghệ phổ biến', N'Bảo mật IoT là một công nghệ phổ biến', N'Bảo mật IoT là một công cụ thiết kế', N'Bảo mật IoT là một ngôn ngữ lập trình', N'Bảo mật IoT là một framework', 97);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Bảo mật IoT hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 97);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Bảo mật IoT thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 97);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Chính sách bảo mật thông tin thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 98);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Chính sách bảo mật thông tin là gì?', N'Chính sách bảo mật thông tin là một công nghệ phổ biến', N'Chính sách bảo mật thông tin là một công nghệ phổ biến', N'Chính sách bảo mật thông tin là một công cụ thiết kế', N'Chính sách bảo mật thông tin là một ngôn ngữ lập trình', N'Chính sách bảo mật thông tin là một framework', 98);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Chính sách bảo mật thông tin là gì?', N'Chính sách bảo mật thông tin là một công nghệ phổ biến', N'Chính sách bảo mật thông tin là một công nghệ phổ biến', N'Chính sách bảo mật thông tin là một công cụ thiết kế', N'Chính sách bảo mật thông tin là một ngôn ngữ lập trình', N'Chính sách bảo mật thông tin là một framework', 98);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Phát hiện phishing là gì?', N'Phát hiện phishing là một công nghệ phổ biến', N'Phát hiện phishing là một công nghệ phổ biến', N'Phát hiện phishing là một công cụ thiết kế', N'Phát hiện phishing là một ngôn ngữ lập trình', N'Phát hiện phishing là một framework', 99);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Phát hiện phishing thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 99);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Phát hiện phishing thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 99);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Bảo mật nâng cao cho chuyên gia hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 100);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Ai là người tạo ra Bảo mật nâng cao cho chuyên gia hoặc liên quan mật thiết?', N'James Gosling', N'James Gosling', N'Guido van Rossum', N'Dennis Ritchie', N'Bjarne Stroustrup', 100);
INSERT INTO Question (noi_dung_cau_hoi, dap_an_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, course_id) VALUES (N'Bảo mật nâng cao cho chuyên gia thường được sử dụng cho mục đích gì?', N'Phát triển ứng dụng web', N'Phát triển ứng dụng web', N'Phân tích dữ liệu', N'Bảo mật hệ thống', N'Học máy', 100);

--tham gia khóa học
INSERT INTO enrollments(user_id,course_id,price,enrollment_date, finish_date,diem, status) VALUES
(1,1,500000,'2025-06-22','2025-08-15',7,1),
(2,1,500000,'2025-08-22','2025-08-25',7,1),
(3,1,500000,'2025-07-22','2025-08-10',7,1),
(4,1,500000,'2025-07-26','2025-08-11',7,1),
(5,1,500000,'2025-07-20','2025-08-10',7,1),
(6,1,500000,'2025-07-29','2025-08-11',7,1),
(7,1,500000,'2025-07-10','2025-08-10',7,1),
(8,1,500000,'2025-07-11','2025-08-11',7,1),
(9,1,500000,'2025-07-12','2025-08-10',7,1),
(10,1,500000,'2025-07-22','2025-08-02',7,1),
(11,1,500000,'2025-07-22','2025-08-02',7,1),
(12,1,500000,'2025-07-12','2025-08-03',7,1),
(13,1,500000,'2025-07-25','2025-08-04',7,1),
(14,1,500000,'2025-07-25','2025-08-15',7,1),
(15,1,500000,'2025-08-22','2025-08-23',7,1),
(16,1,500000,'2025-08-22','2025-08-23',7,1),
(17,1,500000,'2025-06-22','2025-08-06',7,1),
(18,1,500000,'2025-08-22','2025-08-24',7,1),
(19,1,500000,'2025-06-22','2025-08-15',7,1),
(20,1,500000,'2025-08-22','2025-08-24',7,1),
(21,1,500000,'2025-06-22','2025-08-15',7,1),
(22,1,500000,'2025-08-22','2025-08-25',7,1),
(23,1,500000,'2025-06-22','2025-08-15',7,1),
(24,1,500000,'2025-07-12','2025-08-15',7,1),
(25,1,500000,'2025-08-12','2025-08-15',7,1),
(26,1,500000,'2025-08-12','2025-08-15',7,1),
(27,1,500000,'2025-08-12','2025-08-15',7,1),
(28,1,500000,'2025-08-12','2025-08-15',7,1),
(29,1,500000,'2025-08-16','2025-08-17',7,1),
(30,1,500000,'2025-08-16','2025-08-18',7,1),
(31,1,500000,'2025-08-17','2025-08-19',7,1),
(32,1,500000,'2025-08-16','2025-08-19',7,1),
(33,1,500000,'2025-08-17','2025-08-19',7,1),
(34,1,500000,'2025-08-11','2025-08-15',7,1),
(35,1,500000,'2025-08-11','2025-08-15',7,1),
(36,1,500000,'2025-08-10','2025-08-11',7,1),
(37,1,500000,'2025-08-10','2025-08-11',7,1),
(38,1,500000,'2025-08-10','2025-08-11',7,1),
(39,1,500000,'2025-07-21','2025-08-02',7,1),
(40,1,500000,'2025-07-21','2025-08-03',7,1),
(41,1,500000,'2025-07-23','2025-08-03',7,1),
(42,1,500000,'2025-07-23','2025-08-02',7,1),
(43,1,500000,'2025-07-24','2025-08-03',7,1),
(44,1,500000,'2025-07-25','2025-08-04',7,1),
(45,1,500000,'2025-07-24','2025-08-05',7,1),
(46,1,500000,'2025-07-25','2025-08-05',7,1),
(47,1,500000,'2025-07-27','2025-08-06',7,1),
(48,1,500000,'2025-07-27','2025-08-07',7,1),
(49,1,500000,'2025-07-27','2025-08-08',7,1),
(50,1,500000,'2025-07-19','2025-08-09',7,1),
(51,1,500000,'2025-07-11','2025-08-01',7,1),
(52,1,500000,'2025-07-01','2025-08-01',7,1),
(53,1,500000,'2025-07-02','2025-08-02',7,1),
(54,1,500000,'2025-07-03','2025-08-03',7,1),
(55,1,500000,'2025-07-12','2025-08-02',7,1),
(56,1,500000,'2025-07-17','2025-08-02',7,1),
(1,2,500000,'2025-07-12','2025-08-03',7,1),
(2,2,500000,'2025-07-25','2025-08-03',7,1),
(3,2,500000,'2025-07-26','2025-08-04',7,1),
(4,2,500000,'2025-07-26','2025-08-05',7,1),
(5,2,500000,'2025-08-11','2025-08-06',7,1),
(6,2,500000,'2025-07-14','2025-08-07',7,1),
(7,2,500000,'2025-07-12','2025-08-03',7,1),
(8,2,500000,'2025-07-17','2025-08-04',7,1),
(9,2,500000,'2025-07-17','2025-08-03',7,1),
(10,2,500000,'2025-07-18','2025-08-04',7,1),
(11,2,500000,'2025-07-18','2025-08-05',7,1),
(12,2,500000,'2025-07-18','2025-08-04',7,1),
(13,2,500000,'2025-07-29','2025-08-06',7,1),
(14,2,500000,'2025-07-29','2025-08-06',7,1),
(15,2,500000,'2025-07-22','2025-08-06',7,1),
(16,2,500000,'2025-07-30','2025-08-03',7,1),
(17,2,500000,'2025-07-30','2025-08-05',7,1),
(18,2,500000,'2025-07-11','2025-08-06',7,1),
(19,2,500000,'2025-07-15','2025-08-05',7,1),
(20,2,500000,'2025-07-15','2025-08-08',7,1),
(21,2,500000,'2025-07-15','2025-08-04',7,1),
(22,2,500000,'2025-07-17','2025-08-07',7,1),
(23,2,500000,'2025-07-21','2025-08-03',7,1),
(24,2,500000,'2025-08-22','2025-08-24',7,1),
(25,2,500000,'2025-06-22','2025-08-02',7,1),
(26,2,500000,'2025-05-22','2025-08-01',7,1),
(27,2,500000,'2025-06-22','2025-08-02',7,1),
(28,2,500000,'2025-08-22','2025-08-24',7,1),
(29,2,500000,'2025-08-01','2025-08-11',7,1),
(30,2,500000,'2025-08-02','2025-08-12',7,1),
(31,2,500000,'2025-08-01','2025-08-13',7,1),
(32,2,500000,'2025-08-02','2025-08-14',7,1),
(33,2,500000,'2025-08-03','2025-08-15',7,1),
(34,2,500000,'2025-08-03','2025-08-15',7,1),
(35,2,500000,'2025-08-04','2025-08-14',7,1),
(36,2,500000,'2025-08-04','2025-08-14',7,1),
(37,2,500000,'2025-08-04','2025-08-14',7,1),
(38,2,500000,'2025-08-05','2025-08-13',7,1),
(39,2,500000,'2025-08-06','2025-08-14',7,1),
(40,2,500000,'2025-08-07','2025-08-13',7,1),
(41,2,500000,'2025-08-07','2025-08-13',7,1),
(42,2,500000,'2025-08-04','2025-08-17',7,1),
(43,2,500000,'2025-08-11','2025-08-12',7,1),
(44,2,500000,'2025-08-05','2025-08-13',7,1),
(45,2,500000,'2025-08-02','2025-08-12',7,1),
(46,2,500000,'2025-08-03','2025-08-13',7,1),
(47,2,500000,'2025-08-04','2025-08-12',7,1),
(48,2,500000,'2025-08-05','2025-08-13',7,1),
(49,2,500000,'2025-08-10','2025-08-14',7,1),
(50,2,500000,'2025-08-11','2025-08-16',7,1),
(51,2,500000,'2025-08-10','2025-08-16',7,1),
(52,2,500000,'2025-08-12','2025-08-17',7,1),
(53,2,500000,'2025-08-14','2025-08-17',7,1),
(54,2,500000,'2025-08-12','2025-08-15',7,1),
(55,2,500000,'2025-08-11','2025-08-13',7,1),
(56,2,500000,'2025-07-22','2025-08-01',7,1),
(1,3,500000,'2025-08-22','2025-08-23',7,1),
(2,3,500000,'2025-06-22','2025-08-02',7,1),
(3,3,500000,'2025-08-20','2025-08-22',7,1),
(4,3,500000,'2025-08-21','2025-08-23',7,1),
(5,3,500000,'2025-08-17','2025-08-18',7,1),
(6,3,500000,'2025-08-17','2025-08-19',7,1),
(7,3,500000,'2025-08-18','2025-08-21',7,1),
(8,3,500000,'2025-08-16','2025-08-18',7,1),
(9,3,500000,'2025-08-13','2025-08-21',7,1),
(10,3,500000,'2025-08-13','2025-08-21',7,1),
(11,3,500000,'2025-08-13','2025-08-20',7,1),
(12,3,500000,'2025-06-21','2025-08-22',7,1),
(13,3,500000,'2025-06-23','2025-08-18',7,1),
(14,3,500000,'2025-06-24','2025-08-17',7,1),
(15,3,500000,'2025-06-22','2025-08-16',7,1),
(16,3,500000,'2025-08-17','2025-08-18',7,1),
(17,3,500000,'2025-08-19','2025-08-22',7,1),
(18,3,500000,'2025-08-19','2025-08-22',7,1),
(19,3,500000,'2025-08-19','2025-08-21',7,1),
(20,3,500000,'2025-08-19','2025-08-20',7,1),
(21,3,500000,'2025-08-19','2025-08-23',7,1),
(22,3,500000,'2025-08-11','2025-08-13',7,1),
(23,3,500000,'2025-08-11','2025-08-12',7,1),
(24,3,500000,'2025-08-11','2025-08-14',7,1),
(25,3,500000,'2025-08-12','2025-08-14',7,1),
(27,3,500000,'2025-08-12','2025-08-17',7,1),
(34,3,500000,'2025-08-02','2025-08-10',7,1),
(35,3,500000,'2025-08-01','2025-08-14',7,1),
(31,3,500000,'2025-08-01','2025-08-15',7,1),
(51,3,500000,'2025-08-04','2025-08-12',7,1),
(41,3,500000,'2025-08-04','2025-08-11',7,1),
(46,3,500000,'2025-08-04','2025-08-25',7,1),
(1,4,500000,'2025-08-04','2025-08-05',7,1),
(3,4,500000,'2025-08-04','2025-08-05',7,1),
(5,4,500000,'2025-08-07','2025-08-09',7,1),
(7,4,500000,'2025-08-07','2025-08-09',7,1),
(9,4,500000,'2025-08-07','2025-08-10',7,1),
(10,4,500000,'2025-08-07','2025-08-11',7,1),
(13,4,500000,'2025-08-07','2025-08-12',7,1),
(12,4,500000,'2025-08-07','2025-08-09',7,1),
(53,4,500000,'2025-08-08','2025-08-15',7,1),
(51,4,500000,'2025-08-08','2025-08-21',7,1),
(16,4,500000,'2025-08-08','2025-08-11',7,1),
(17,4,500000,'2025-08-08','2025-08-11',7,1),
(18,4,500000,'2025-08-08','2025-08-13',7,1),
(19,4,500000,'2025-08-08','2025-08-13',7,1),
(21,4,500000,'2025-08-08','2025-08-13',7,1),
(31,4,500000,'2025-08-08','2025-08-13',7,1),
(41,4,500000,'2025-08-08','2025-08-15',7,1),
(36,4,500000,'2025-08-08','2025-08-14',7,1),
(34,4,500000,'2025-08-08','2025-08-09',7,1),
(43,4,500000,'2025-08-09','2025-08-10',7,1),
(44,4,500000,'2025-08-09','2025-08-09',7,1),
(46,4,500000,'2025-08-09','2025-08-15',7,1),
(47,4,500000,'2025-08-08','2025-08-15',7,1),
(48,4,500000,'2025-08-09','2025-08-15',7,1),
(49,4,500000,'2025-07-22','2025-07-25',7,1),
(32,4,500000,'2025-07-22','2025-07-25',7,1),
(25,4,500000,'2025-07-24','2025-07-25',7,1),
(29,4,500000,'2025-07-25','2025-07-26',7,1),
(1,5,500000,'2025-07-26','2025-07-27',7,1),
(11,5,500000,'2025-07-26','2025-07-26',7,1),
(12,5,500000,'2025-07-27','2025-07-27',7,1),
(13,5,500000,'2025-07-26','2025-07-27',7,1),
(14,5,500000,'2025-07-25','2025-07-27',7,1),
(15,5,500000,'2025-07-24','2025-08-08',7,1),
(16,5,500000,'2025-07-23','2025-08-09',7,1),
(17,5,500000,'2025-07-22','2025-08-09',7,1),
(18,5,500000,'2025-07-21','2025-08-09',7,1),
(19,5,500000,'2025-07-20','2025-08-10',7,1),
(21,5,500000,'2025-07-19','2025-08-10',7,1),
(31,5,500000,'2025-07-19','2025-08-10',7,1),
(41,5,500000,'2025-07-18','2025-08-10',7,1),
(51,5,500000,'2025-07-17','2025-08-10',7,1),
(22,5,500000,'2025-07-11','2025-08-10',7,1),
(23,5,500000,'2025-07-14','2025-08-11',7,1),
(24,5,500000,'2025-07-16','2025-08-11',7,1),
(25,5,500000,'2025-07-18','2025-08-11',7,1),
(26,5,500000,'2025-08-15','2025-08-16',7,1),
(27,5,500000,'2025-08-15','2025-08-16',7,1),
(28,5,500000,'2025-08-15','2025-08-17',7,1),
(29,5,500000,'2025-08-15','2025-08-17',7,1),
(10,5,500000,'2025-08-18','2025-08-19',7,1),
(30,5,500000,'2025-08-18','2025-08-19',7,1),
(40,5,500000,'2025-08-18','2025-08-19',7,1),
(50,5,500000,'2025-08-19','2025-08-21',7,1),
(1,6,500000,'2025-08-19','2025-08-22',7,1),
(11,6,500000,'2025-08-19','2025-08-19',7,1),
(12,6,500000,'2025-08-19','2025-08-19',7,1),
(3,6,500000,'2025-08-20','2025-08-25',7,1),
(21,6,500000,'2025-08-22','2025-08-25',7,1),
(41,6,500000,'2025-08-22','2025-08-25',7,1),
(14,6,500000,'2025-08-22','2025-08-23',7,1),
(13,6,500000,'2025-08-22','2025-08-23',7,1),
(16,6,500000,'2025-08-22','2025-08-23',7,1),
(17,6,500000,'2025-07-11','2025-07-16',7,1),
(18,6,500000,'2025-07-11','2025-07-15',7,1),
(19,6,500000,'2025-07-12','2025-07-15',7,1),
(10,6,500000,'2025-07-12','2025-07-15',7,1),
(31,6,500000,'2025-07-14','2025-08-15',7,1),
(43,6,500000,'2025-07-14','2025-08-15',7,1),
(51,6,500000,'2025-07-16','2025-08-14',7,1),
(53,6,500000,'2025-07-18','2025-08-13',7,1),
(1,7,500000,'2025-07-18','2025-08-12',7,1),
(11,7,500000,'2025-07-30','2025-08-12',7,1),
(12,7,500000,'2025-07-11','2025-08-11',7,1),
(13,7,500000,'2025-07-14','2025-08-15',7,1),
(14,7,500000,'2025-07-16','2025-08-15',7,1),
(15,7,500000,'2025-07-17','2025-08-13',7,1),
(16,7,500000,'2025-07-18','2025-08-12',7,1),
(17,7,500000,'2025-07-20','2025-08-11',7,1);

--hoàn thành video
INSERT INTO enrollment_completed_videos (enrollment_id, video_id)
SELECT e.id AS enrollment_id, v.ID_video AS video_id
FROM Enrollments e
JOIN Video v ON e.course_id = v.course_id;

select * from [user]

select * from course

INSERT INTO enrollments (user_id, course_id, price, enrollment_date, finish_date, diem, status) VALUES
(1, 101, 10000, '2025-08-22', NULL, NULL, 0),
(2, 101, 10000, '2025-08-22', NULL, NULL, 0),
(3, 101, 10000, '2025-08-22', NULL, NULL, 0),
(4, 101, 10000, '2025-08-22', NULL, NULL, 0),
(55, 101, 10000, '2025-08-22', NULL, NULL, 0),
(5, 101, 10000, '2025-08-22', NULL, NULL, 0);
