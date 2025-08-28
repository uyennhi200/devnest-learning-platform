package com.poly.config;

import com.poly.service.CartService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.scheduling.annotation.Scheduled;

import java.util.logging.Logger;

@Configuration
@EnableScheduling
public class SchedulerConfig {

    private static final Logger logger = Logger.getLogger(SchedulerConfig.class.getName());

    @Autowired
    private CartService cartService;

    /**
     * Tự động kiểm tra và xử lý các thanh toán bị treo mỗi 5 phút
     * Điều này giúp đảm bảo rằng những thanh toán mà webhook không được gọi
     * hoặc có lỗi sẽ được xử lý tự động
     */
    @Scheduled(fixedRate = 300000) // 5 phút = 300,000 milliseconds
    public void checkPendingPayments() {
        try {
            logger.info("Starting scheduled check for pending payments...");
            int processedCount = cartService.checkAndProcessPendingPayments();
            
            if (processedCount > 0) {
                logger.info("Scheduled task processed " + processedCount + " pending payments");
            } else {
                logger.info("Scheduled task found no pending payments to process");
            }
        } catch (Exception e) {
            logger.severe("Error during scheduled pending payment check: " + e.getMessage());
            e.printStackTrace();
        }
    }

    /**
     * Cleanup các pending orders cũ hơn 24 giờ mỗi ngày lúc 2:00 AM
     * Điều này giúp tránh memory leak từ các pending orders không bao giờ được xử lý
     */
    @Scheduled(cron = "0 0 2 * * *") // 2:00 AM mỗi ngày
    public void cleanupOldPendingOrders() {
        try {
            logger.info("Starting cleanup of old pending orders...");
            int removedCount = cartService.cleanupOldPendingOrders(24); // 24 hours
            logger.info("Old pending orders cleanup completed. Removed: " + removedCount + " orders");
        } catch (Exception e) {
            logger.severe("Error during old pending orders cleanup: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
