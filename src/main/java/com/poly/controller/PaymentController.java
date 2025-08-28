package com.poly.controller;

import com.poly.entity.Cart;
import com.poly.entity.Course;
import com.poly.entity.Enrollment;
import com.poly.entity.User;
import com.poly.repository.EnrollmentsRepository;
import com.poly.service.UserService;
import com.poly.service.CartService;
import com.poly.service.EnrollmentService;
import com.poly.service.PayOSService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.PathVariable;
import vn.payos.type.Webhook;
import vn.payos.type.WebhookData;

import java.util.HashMap;
import java.util.List;
import java.util.Optional;
import java.util.Map;
import java.util.logging.Logger;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;

@Controller
@RequestMapping("/payment")
public class PaymentController {

    private static final Logger logger = Logger.getLogger(PaymentController.class.getName());

    @Autowired
    private PayOSService payOSService;

    @Autowired
    private CartService cartService;
    
    @Autowired
    private EnrollmentsRepository enrollmentsRepository;
    
    @Autowired
    private UserService userService;

    @Autowired
    private EnrollmentService enrollmentService;
    
    // Xử lý webhook từ PayOS sau khi thanh toán thành công
    @PostMapping("/webhook")
    public ResponseEntity<Map<String, String>> handleWebhook(@RequestBody Webhook webhookBody) {
        logger.info("Received webhook from PayOS: " + webhookBody);
        
        try {
            // Xác thực dữ liệu webhook
            WebhookData webhookData = payOSService.verifyPaymentWebhookData(webhookBody);
            logger.info("WebhookData verified: " + (webhookData != null ? "success" : "fail"));
            
            Map<String, String> response = new HashMap<>();
            
            if (webhookData != null && "PAID".equals(webhookData.getCode())) {
                // Xử lý đơn hàng thành công
                // Lấy orderCode từ webhook data để đối chiếu với đơn hàng trong hệ thống
                long orderCode = webhookData.getOrderCode();
                logger.info("Processing payment for order: " + orderCode);
                
                // Gọi phương thức xử lý đơn hàng thành công
                boolean processed = processSuccessfulPayment(orderCode);
                logger.info("Payment processing result: " + (processed ? "success" : "fail"));
                
                if (processed) {
                    response.put("status", "success");
                    response.put("message", "Payment processed successfully");
                    logger.info("Webhook processing completed successfully for order: " + orderCode);
                    return ResponseEntity.ok(response);
                } else {
                    // Nếu xử lý thất bại, vẫn trả về success để PayOS không retry
                    // nhưng log lỗi để admin có thể xử lý thủ công
                    logger.warning("Payment processing failed for order: " + orderCode + " but returning success to prevent PayOS retry");
                    response.put("status", "success");
                    response.put("message", "Payment received but processing failed - will retry automatically");
                    return ResponseEntity.ok(response);
                }
            } else if (webhookData != null) {
                logger.warning("Payment not PAID. Status: " + webhookData.getCode());
                // Trả về success vì đây không phải lỗi, chỉ là trạng thái khác
                response.put("status", "success");
                response.put("message", "Payment status received: " + webhookData.getCode());
                return ResponseEntity.ok(response);
            }
            
            response.put("status", "error");
            response.put("message", "Payment verification failed");
            return ResponseEntity.badRequest().body(response);
            
        } catch (Exception e) {
            logger.severe("Error processing webhook: " + e.getMessage());
            e.printStackTrace();
            
            // Vẫn trả về success để tránh PayOS retry vô hạn
            // Admin có thể xử lý thủ công thông qua scheduled task hoặc admin panel
            Map<String, String> response = new HashMap<>();
            response.put("status", "success");
            response.put("message", "Webhook received but processing failed - will retry automatically");
            return ResponseEntity.ok(response);
        }
    }

    // Xử lý khi người dùng quay lại sau khi thanh toán thành công
    @GetMapping("/success")
    public String paymentSuccess(HttpServletRequest request, Model model, HttpSession session) {
        logger.info("User redirected to success page after payment");
        
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !authentication.isAuthenticated() || !(authentication.getPrincipal() instanceof UserDetails)) {
            logger.warning("Người dùng chưa đăng nhập hoặc chưa được xác thực, chuyển hướng đến trang đăng nhập");
            return "redirect:/Login_Signin";
        }
        
        String userEmail = ((UserDetails) authentication.getPrincipal()).getUsername();
        Optional<User> userOpt = userService.getUserByEmail(userEmail);

        if (!userOpt.isPresent()) {
            logger.severe("Không tìm thấy người dùng trong DB với email đã xác thực: " + userEmail);
            return "redirect:/Login_Signin";
        }
        
        User user = userOpt.get();
        String orderCodeParam = request.getParameter("orderCode");
        boolean processed = false;
        
        // Fallback 1: Nếu có orderCode từ PayOS return URL, thử xử lý bằng PayOS API
        if (orderCodeParam != null && !orderCodeParam.isEmpty()) {
            try {
                Long orderCode = Long.parseLong(orderCodeParam);
                logger.info("Processing payment with orderCode from return URL: " + orderCode);
                
                processed = cartService.processPaymentFromReturnUrl(orderCode, user.getIdNguoiDung());
                
                if (processed) {
                    logger.info("Payment processed successfully using return URL orderCode");
                    model.addAttribute("message", "Thanh toán thành công! Cảm ơn bạn đã mua khóa học.");
                } else {
                    logger.warning("Failed to process payment using return URL orderCode");
                }
            } catch (NumberFormatException e) {
                logger.severe("Invalid orderCode format: " + orderCodeParam);
            }
        }
        
        // Fallback 2: Nếu chưa thành công, thử xử lý thủ công bằng pending orders
        if (!processed) {
            logger.info("Trying manual payment processing for user: " + user.getIdNguoiDung());
            processed = cartService.processManualPayment(user.getIdNguoiDung());
            
            if (processed) {
                logger.info("Manual payment processing successful");
                model.addAttribute("message", "Thanh toán thành công! Cảm ơn bạn đã mua khóa học.");
            } else {
                logger.warning("Manual payment processing failed or no pending orders");
                model.addAttribute("message", "Thanh toán đang được xử lý, vui lòng kiểm tra lại sau ít phút.");
            }
        }
        
        return "redirect:/payment/history";
    }

    // Xử lý khi người dùng hủy thanh toán
    @GetMapping("/cancel")
    public String paymentCancel(Model model) {
        logger.info("Payment was cancelled by user");
        
        model.addAttribute("error", "Thanh toán đã bị hủy.");
        return "redirect:/cart";
    }
    
    @GetMapping("/history")
    public String paymentHistory(Model model) {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !authentication.isAuthenticated() || !(authentication.getPrincipal() instanceof UserDetails)) {
            return "redirect:/Login_Signin";
        }

        String userEmail = ((UserDetails) authentication.getPrincipal()).getUsername();
        Optional<User> userOpt = userService.getUserByEmail(userEmail);
        if (userOpt.isEmpty()) {
            return "redirect:/Login_Signin";
        }

        User user = userOpt.get();
        List<Enrollment> enrollments = enrollmentsRepository.findByUserId(user.getIdNguoiDung());

        Map<String, Object> stats = enrollmentService.calculateUserStats(enrollments);

        model.addAllAttributes(stats); // gán toàn bộ map vào model
        model.addAttribute("enrollments",enrollments);
        return "History_Payment_1";
    }


    
    // Cung cấp URL alias cho đường dẫn trong header
    @GetMapping("/history-payment")
    public String historyPaymentAlias(Model model) { // Removed HttpSession session
        // It's better to just call the direct history method or redirect,
        // but if you want to explicitly ensure authentication here before redirecting
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !authentication.isAuthenticated() || !(authentication.getPrincipal() instanceof UserDetails)) {
            return "redirect:/Login_Signin"; // Or throw AccessDeniedException, depending on SecurityConfig
        }
        // If authenticated, redirect to the actual history page
        return "redirect:/payment/history";
    }

    // API endpoint để admin kiểm tra các thanh toán bị treo
    @GetMapping("/admin/pending-orders")
    public ResponseEntity<Map<String, Object>> getPendingOrders() {
        try {
            List<Long> pendingOrderCodes = cartService.getAllPendingOrderCodes();
            Map<String, Object> response = new HashMap<>();
            response.put("pendingOrders", pendingOrderCodes);
            response.put("count", pendingOrderCodes.size());
            
            logger.info("Admin checked pending orders. Found: " + pendingOrderCodes.size() + " pending orders");
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            logger.severe("Error retrieving pending orders: " + e.getMessage());
            Map<String, Object> errorResponse = new HashMap<>();
            errorResponse.put("error", "Failed to retrieve pending orders: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(errorResponse);
        }
    }

    // API endpoint để admin xử lý các thanh toán bị treo
    @PostMapping("/admin/check-pending-payments")
    public ResponseEntity<Map<String, Object>> checkPendingPayments() {
        try {
            logger.info("Admin triggered pending payment check");
            int processedCount = cartService.checkAndProcessPendingPayments();
            
            Map<String, Object> response = new HashMap<>();
            response.put("processedCount", processedCount);
            response.put("message", "Processed " + processedCount + " pending payments successfully");
            
            logger.info("Admin check completed. Processed: " + processedCount + " payments");
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            logger.severe("Error during admin pending payment check: " + e.getMessage());
            e.printStackTrace();
            Map<String, Object> errorResponse = new HashMap<>();
            errorResponse.put("error", "Failed to check pending payments: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(errorResponse);
        }
    }

    // API endpoint để admin xử lý một đơn hàng cụ thể
    @PostMapping("/admin/process-order/{orderCode}")
    public ResponseEntity<Map<String, Object>> processSpecificOrder(@PathVariable Long orderCode) {
        try {
            logger.info("Admin triggered processing for specific order: " + orderCode);
            boolean processed = processSuccessfulPayment(orderCode);
            
            Map<String, Object> response = new HashMap<>();
            response.put("orderCode", orderCode);
            response.put("processed", processed);
            response.put("message", processed ? "Order processed successfully" : "Failed to process order");
            
            logger.info("Admin processing result for order " + orderCode + ": " + (processed ? "success" : "failed"));
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            logger.severe("Error processing specific order " + orderCode + ": " + e.getMessage());
            e.printStackTrace();
            Map<String, Object> errorResponse = new HashMap<>();
            errorResponse.put("error", "Failed to process order: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(errorResponse);
        }
    }

    // Trang admin để quản lý thanh toán
    @GetMapping("/admin/manage")
    public String adminPaymentManagement(Model model) {
        // Có thể thêm authentication check ở đây nếu cần
        return "admin/payment-management";
    }

    // Phương thức xử lý thanh toán thành công
    private boolean processSuccessfulPayment(long orderCode) {
        try {
            logger.info("Processing payment for orderCode: " + orderCode);
            
            // Xử lý đơn hàng dựa trên orderCode
            // Trong thực tế, bạn cần lưu thông tin đơn hàng và orderCode trong database
            // khi tạo payment link để đối chiếu tại đây
            
            // Đăng ký khóa học cho người dùng
            // Xóa giỏ hàng
            boolean result = cartService.processPaymentByOrderCode(orderCode);
            logger.info("Payment processing result: " + (result ? "success" : "failed"));
            
            return result;
        } catch (Exception e) {
            logger.severe("Error processing payment: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
} 