# Hệ thống Fallback cho Thanh toán PayOS

## Tổng quan

Hệ thống đã được cải thiện với nhiều cơ chế fallback để đảm bảo rằng thanh toán từ PayOS luôn được xử lý thành công, ngay cả khi webhook không hoạt động.

## Các cơ chế Fallback

### 1. Webhook Processing (Primary)

- Xử lý webhook từ PayOS khi thanh toán thành công
- Endpoint: `POST /payment/webhook`
- Tự động xử lý enrollment và xóa giỏ hàng

### 2. Return URL Processing (Fallback 1)

- Khi người dùng quay về từ PayOS sau thanh toán
- Endpoint: `GET /payment/success`
- Kiểm tra orderCode từ URL và xác minh với PayOS API
- Xử lý thanh toán nếu webhook chưa được gọi

### 3. Manual Payment Processing (Fallback 2)

- Xử lý thủ công dựa trên pending orders trong memory
- Được gọi trong `/payment/success` nếu fallback 1 thất bại

### 4. Scheduled Task (Fallback 3)

- Tự động chạy mỗi 5 phút
- Kiểm tra tất cả pending orders với PayOS API
- Xử lý các thanh toán đã thành công nhưng chưa được xử lý

### 5. Admin Manual Processing (Fallback 4)

- Giao diện admin để xử lý thủ công
- URL: `/payment/admin/manage`
- Cho phép admin xử lý specific order hoặc tất cả pending orders

## API Endpoints cho Admin

### Kiểm tra Pending Orders

```
GET /payment/admin/pending-orders
```

Trả về danh sách các orderCode đang chờ xử lý.

### Xử lý tất cả Pending Payments

```
POST /payment/admin/check-pending-payments
```

Kiểm tra và xử lý tất cả các thanh toán bị treo.

### Xử lý Order cụ thể

```
POST /payment/admin/process-order/{orderCode}
```

Xử lý một order cụ thể bằng orderCode.

## Scheduled Tasks

### Kiểm tra Pending Payments

- **Tần suất**: Mỗi 5 phút
- **Chức năng**: Tự động kiểm tra và xử lý các thanh toán bị treo

### Cleanup Old Pending Orders

- **Tần suất**: Mỗi ngày lúc 2:00 AM
- **Chức năng**: Xóa các pending orders cũ hơn 24 giờ để tránh memory leak

## Cải thiện Error Handling

### Webhook Processing

- Luôn trả về status "success" để tránh PayOS retry vô hạn
- Log chi tiết mọi lỗi để admin có thể xử lý thủ công
- Automatic retry thông qua scheduled task

### PayOS API Integration

- Thêm method `getPaymentLinkInformation()` để kiểm tra trạng thái thanh toán
- Fallback verification khi webhook không hoạt động

## Cách sử dụng

### Trường hợp bình thường

1. Người dùng thanh toán qua PayOS
2. Webhook tự động xử lý thanh toán
3. Người dùng được redirect về `/payment/success`
4. Hiển thị thông báo thành công

### Trường hợp webhook thất bại

1. Người dùng thanh toán qua PayOS
2. Webhook không được gọi hoặc thất bại
3. Người dùng quay về `/payment/success` với orderCode
4. Hệ thống tự động kiểm tra với PayOS API và xử lý thanh toán
5. Nếu vẫn thất bại, scheduled task sẽ xử lý sau 5 phút

### Trường hợp cần can thiệp thủ công

1. Admin truy cập `/payment/admin/manage`
2. Kiểm tra pending orders
3. Xử lý thủ công nếu cần

## Monitoring và Logging

### Log Levels

- **INFO**: Các hoạt động bình thường
- **WARNING**: Thanh toán thất bại nhưng sẽ được retry
- **SEVERE**: Lỗi nghiêm trọng cần can thiệp thủ công

### Key Log Messages

- `"Webhook processing completed successfully"`
- `"Payment processed successfully using return URL orderCode"`
- `"Scheduled task processed X pending payments"`
- `"Admin triggered processing for specific order"`

## Cấu hình

### Thời gian Scheduled Task

Có thể thay đổi tần suất kiểm tra trong `SchedulerConfig.java`:

```java
@Scheduled(fixedRate = 300000) // 5 phút = 300,000 milliseconds
```

### Thời gian Cleanup

Có thể thay đổi thời gian cleanup trong `SchedulerConfig.java`:

```java
cartService.cleanupOldPendingOrders(24); // 24 hours
```

## Troubleshooting

### Người dùng báo đã thanh toán nhưng chưa có khóa học

1. Kiểm tra log xem webhook có được gọi không
2. Truy cập admin panel kiểm tra pending orders
3. Xử lý thủ công bằng orderCode nếu cần
4. Scheduled task sẽ tự động xử lý trong vòng 5 phút

### Memory Usage cao

- Kiểm tra số lượng pending orders: `GET /payment/admin/pending-orders`
- Chạy cleanup thủ công nếu cần
- Xem xét giảm thời gian cleanup từ 24h xuống ít hơn

## Best Practices

1. **Monitor logs thường xuyên** để phát hiện pattern lỗi
2. **Kiểm tra admin panel hàng ngày** để đảm bảo không có pending orders tồn đọng
3. **Setup alerts** cho log SEVERE để phản ứng nhanh với lỗi
4. **Backup pending orders** nếu cần restart server để tránh mất dữ liệu
