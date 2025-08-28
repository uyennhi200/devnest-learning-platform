package com.poly.service;

import com.poly.entity.Cart;
import com.poly.entity.Course;
import com.poly.entity.Enrollment;
import com.poly.entity.User;
import com.poly.repository.CartRepository;
import com.poly.repository.CourseRepository;
import com.poly.repository.EnrollmentsRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.payos.type.PaymentLinkData;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Logger;
import java.util.stream.Collectors;
import java.util.concurrent.ConcurrentHashMap;

@Service
public class CartService {

    private static final Logger logger = Logger.getLogger(CartService.class.getName());
    
    @Autowired
    private CartRepository cartRepository;
    
    @Autowired
    private CourseRepository courseRepository;

    @Autowired
    private CourseService courseService;

    @Autowired
    private UserService userService;
    
    @Autowired
    private EnrollmentsRepository enrollmentsRepository;
    
    @Autowired
    private PayOSService payOSService;
    
    // Lưu trữ orderCode và cartItems để sử dụng trong xử lý webhooks
    // Sử dụng ConcurrentHashMap để thread-safe
    private final Map<Long, OrderData> pendingOrders = new ConcurrentHashMap<>();

    public List<Cart> getCartItemsByUser(Long userId) {
        return cartRepository.findByUserId(userId);
    }

    public void removeFromCart(Integer cartId) {
        cartRepository.deleteById(cartId);
    }

    public Cart save(Cart cart) {
        return cartRepository.save(cart);
    }
    public List<Course> getCoursesInCart(Long userId) {
        return getCartItemsByUser(userId)
                .stream()
                .map(Cart::getCourse)
                .collect(Collectors.toList());
    }
    public List<Course> findRandomCoursesNotInCart(Long userId, int limit) {
        if (userId == null) {
            logger.warning("Attempted to find random courses with null userId");
            List<Course> courses = courseRepository.findTopNByStatusTrue(limit);
            logger.info("Returned " + courses.size() + " random courses for null userId");
            return courses.stream().limit(4).collect(Collectors.toList());
        }
        List<Long> cartCourseIds = getCoursesInCart(userId)
                .stream()
                .map(Course::getID_khoa_hoc)
                .filter(id -> id != null)
                .collect(Collectors.toList());
        List<Course> courses = courseRepository.findTopNByStatusTrueAndIdNotIn(cartCourseIds, limit);
        logger.info("Returned " + courses.size() + " random courses not in cart for userId " + userId);
        return courses.stream().limit(4).collect(Collectors.toList());
    }
    public boolean addToCart(Long userId, Long courseId) {
        User user = null;
        try {
            user = userService.getUserById(userId);
        } catch (RuntimeException e) {
            return false;
        }
        Course course = courseService.findById(courseId);
        if (user != null && course != null) {
            // Kiểm tra xem người dùng đã đăng ký khóa học này chưa
            Enrollment existingEnrollment = enrollmentsRepository.findByUserIdAndCourseId(userId, courseId);
            if (existingEnrollment != null) {
                return false; // Đã đăng ký rồi
            }
            // Kiểm tra xem khóa học đã có trong giỏ hàng chưa
            List<Cart> cartItems = getCartItemsByUser(userId);
            boolean alreadyInCart = cartItems.stream()
                    .anyMatch(item -> item.getCourse().getID_khoa_hoc().equals(courseId));
            if (alreadyInCart) {
                return false; // Đã có trong giỏ hàng
            }
            Cart cart = new Cart();
            cart.setUser(user);
            cart.setCourse(course);
            // Use discounted price if available, otherwise use original price
            cart.setPrice(course.isDiscounted() ? course.getDiscountedPrice() : course.getGia_tien());
            cart.setStatus(true);
            save(cart);
            return true;
        }
        return false;
    }
    
    // Lưu thông tin đơn hàng để xử lý webhook
    public void saveOrderInfo(Long orderCode, Long userId, List<Cart> cartItems) {
        logger.info("Saving order info for orderCode: " + orderCode + ", userId: " + userId + ", items: " + cartItems.size());
        pendingOrders.put(orderCode, new OrderData(userId, cartItems));
    }
    
    // Xử lý thanh toán thành công
    public boolean processPaymentByOrderCode(long orderCode) {
        logger.info("Processing payment for orderCode: " + orderCode);
        logger.info("Current pending orders: " + pendingOrders.keySet());
        
        OrderData orderData = pendingOrders.get(orderCode);
        if (orderData == null) {
            logger.warning("No order data found for orderCode: " + orderCode);
            // Không tìm thấy thông tin đơn hàng
            return false;
        }
        
        try {
            Long userId = orderData.getUserId();
            List<Cart> cartItems = orderData.getCartItems();
            User user = userService.getUserById(userId);
            
            logger.info("Found order data for userId: " + userId + " with " + cartItems.size() + " items");
            
            // Đăng ký các khóa học cho người dùng
            for (Cart cart : cartItems) {
                Course course = cart.getCourse();
                
                // Kiểm tra xem người dùng đã đăng ký khóa học này chưa
                Enrollment existingEnrollment = enrollmentsRepository.findByUserIdAndCourseId(userId, course.getID_khoa_hoc());
                if (existingEnrollment == null) {
                    // Tạo đăng ký mới
                    Enrollment enrollment = new Enrollment();
                    enrollment.setUser(user);
                    enrollment.setCourse(course);
                    enrollment.setEnrollmentDate(LocalDateTime.now());
                    enrollment.setPrice(cart.getPrice());
                    enrollment.setOrderCode(orderCode);
                    enrollment.setStatus(true);
                    enrollmentsRepository.save(enrollment);
                    logger.info("Enrolled user: " + userId + " in course: " + course.getID_khoa_hoc());
                } else {
                    logger.info("User: " + userId + " already enrolled in course: " + course.getID_khoa_hoc());
                }
                
                // Xóa item giỏ hàng
                cartRepository.delete(cart);
                logger.info("Removed cart item: " + cart.getId() + " for course: " + course.getID_khoa_hoc());
            }
            
            // Xóa thông tin đơn hàng khỏi danh sách đơn hàng đang chờ
            pendingOrders.remove(orderCode);
            logger.info("Order processed successfully. Removed orderCode: " + orderCode + " from pending orders");
            return true;
        } catch (Exception e) {
            logger.severe("Error processing payment: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Phương thức thủ công để xử lý thanh toán khi webhook không hoạt động
     * Sử dụng cho trang success khi người dùng quay trở lại sau khi thanh toán
     */
    public boolean processManualPayment(Long userId) {
        logger.info("Manual payment processing for userId: " + userId);
        
        try {
            // Lấy tất cả các đơn hàng đang chờ của người dùng
            for (Map.Entry<Long, OrderData> entry : pendingOrders.entrySet()) {
                OrderData orderData = entry.getValue();
                if (orderData.getUserId().equals(userId)) {
                    long orderCode = entry.getKey();
                    logger.info("Found pending order: " + orderCode + " for userId: " + userId);
                    
                    // Xử lý đơn hàng
                    return processPaymentByOrderCode(orderCode);
                }
            }
            logger.warning("No pending orders found for userId: " + userId);
            return false;
        } catch (Exception e) {
            logger.severe("Error in manual payment processing: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Trả về danh sách tất cả các orderCode đang chờ xử lý
     */
    public List<Long> getAllPendingOrderCodes() {
        return pendingOrders.keySet().stream().toList();
    }
    
    /**
     * Kiểm tra và xử lý các thanh toán từ PayOS cho những đơn hàng bị treo
     * Phương thức này có thể được gọi bởi scheduled task hoặc admin
     */
    public int checkAndProcessPendingPayments() {
        logger.info("Checking pending payments with PayOS API...");
        int processedCount = 0;
        
        // Tạo một bản sao để tránh ConcurrentModificationException
        Map<Long, OrderData> pendingOrdersCopy = new HashMap<>(pendingOrders);
        
        for (Map.Entry<Long, OrderData> entry : pendingOrdersCopy.entrySet()) {
            Long orderCode = entry.getKey();
            
            try {
                // Kiểm tra trạng thái thanh toán từ PayOS
                PaymentLinkData paymentInfo = payOSService.getPaymentLinkInformation(orderCode);
                
                if (paymentInfo != null && "PAID".equals(paymentInfo.getStatus())) {
                    logger.info("Found PAID order from PayOS API: " + orderCode);
                    
                    // Xử lý thanh toán
                    boolean processed = processPaymentByOrderCode(orderCode);
                    if (processed) {
                        processedCount++;
                        logger.info("Successfully processed pending payment: " + orderCode);
                    } else {
                        logger.warning("Failed to process pending payment: " + orderCode);
                    }
                } else if (paymentInfo != null) {
                    logger.info("Order " + orderCode + " status: " + paymentInfo.getStatus());
                }
                
            } catch (Exception e) {
                logger.severe("Error checking payment status for order " + orderCode + ": " + e.getMessage());
                e.printStackTrace();
            }
        }
        
        logger.info("Processed " + processedCount + " pending payments");
        return processedCount;
    }
    
    /**
     * Xử lý thanh toán dựa trên orderCode có trong URL return từ PayOS
     * Fallback khi webhook không hoạt động
     */
    public boolean processPaymentFromReturnUrl(Long orderCode, Long userId) {
        logger.info("Processing payment from return URL - orderCode: " + orderCode + ", userId: " + userId);
        
        try {
            // Kiểm tra trạng thái thanh toán từ PayOS
            PaymentLinkData paymentInfo = payOSService.getPaymentLinkInformation(orderCode);
            
            if (paymentInfo != null && "PAID".equals(paymentInfo.getStatus())) {
                logger.info("Payment confirmed as PAID from PayOS API");
                
                // Nếu có trong pending orders, xử lý bình thường
                if (pendingOrders.containsKey(orderCode)) {
                    return processPaymentByOrderCode(orderCode);
                }
                
                // Nếu không có trong pending orders, có thể là đã restart server
                // Thử khôi phục từ database hoặc thông tin người dùng
                return processPaymentWithUserFallback(orderCode, userId);
            } else {
                logger.warning("Payment not confirmed from PayOS API. Status: " + 
                    (paymentInfo != null ? paymentInfo.getStatus() : "null"));
                return false;
            }
            
        } catch (Exception e) {
            logger.severe("Error processing payment from return URL: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Xử lý thanh toán khi không có thông tin trong pendingOrders
     * Fallback cuối cùng khi server restart hoặc mất dữ liệu
     */
    private boolean processPaymentWithUserFallback(Long orderCode, Long userId) {
        logger.info("Processing payment with user fallback - orderCode: " + orderCode + ", userId: " + userId);
        
        try {
            // Kiểm tra xem đã có enrollment với orderCode này chưa
            List<Enrollment> existingEnrollments = enrollmentsRepository.findByOrderCode(orderCode);
            if (!existingEnrollments.isEmpty()) {
                logger.info("Order " + orderCode + " already processed. Found " + existingEnrollments.size() + " enrollments");
                return true;
            }
            
            // Lấy các items trong giỏ hàng hiện tại của user
            List<Cart> cartItems = getCartItemsByUser(userId);
            
            if (cartItems.isEmpty()) {
                logger.warning("No cart items found for user " + userId + ". Cannot process fallback payment.");
                return false;
            }
            
            User user = userService.getUserById(userId);
            if (user == null) {
                logger.severe("User not found: " + userId);
                return false;
            }
            
            // Xử lý enrollment cho tất cả items trong giỏ hàng
            for (Cart cart : cartItems) {
                Course course = cart.getCourse();
                
                // Kiểm tra xem đã enroll chưa
                Enrollment existingEnrollment = enrollmentsRepository.findByUserIdAndCourseId(userId, course.getID_khoa_hoc());
                if (existingEnrollment == null) {
                    Enrollment enrollment = new Enrollment();
                    enrollment.setUser(user);
                    enrollment.setCourse(course);
                    enrollment.setEnrollmentDate(LocalDateTime.now());
                    enrollment.setPrice(cart.getPrice());
                    enrollment.setOrderCode(orderCode);
                    enrollment.setStatus(true);
                    
                    enrollmentsRepository.save(enrollment);
                    logger.info("Fallback enrolled user: " + userId + " in course: " + course.getID_khoa_hoc());
                }
                
                // Xóa item khỏi giỏ hàng
                cartRepository.delete(cart);
            }
            
            logger.info("Fallback payment processing completed for orderCode: " + orderCode);
            return true;
            
        } catch (Exception e) {
            logger.severe("Error in fallback payment processing: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Lấy thông tin chi tiết về pending order
     */
    public OrderData getPendingOrderData(Long orderCode) {
        return pendingOrders.get(orderCode);
    }
    
    /**
     * Xóa pending order (dùng cho cleanup)
     */
    public boolean removePendingOrder(Long orderCode) {
        OrderData removed = pendingOrders.remove(orderCode);
        logger.info("Removed pending order: " + orderCode + " - " + (removed != null ? "success" : "not found"));
        return removed != null;
    }
    
    /**
     * Cleanup các pending orders cũ hơn số giờ chỉ định
     */
    public int cleanupOldPendingOrders(int hoursOld) {
        logger.info("Starting cleanup of pending orders older than " + hoursOld + " hours");
        
        int removedCount = 0;
        Map<Long, OrderData> pendingOrdersCopy = new HashMap<>(pendingOrders);
        
        for (Map.Entry<Long, OrderData> entry : pendingOrdersCopy.entrySet()) {
            Long orderCode = entry.getKey();
            OrderData orderData = entry.getValue();
            
            if (orderData.isOlderThan(hoursOld)) {
                if (removePendingOrder(orderCode)) {
                    removedCount++;
                    logger.info("Cleaned up old pending order: " + orderCode);
                }
            }
        }
        
        logger.info("Cleanup completed. Removed " + removedCount + " old pending orders");
        return removedCount;
    }
    
    // Lớp để lưu trữ thông tin đơn hàng
    private static class OrderData {
        private final Long userId;
        private final List<Cart> cartItems;
        private final LocalDateTime createdAt;
        
        public OrderData(Long userId, List<Cart> cartItems) {
            this.userId = userId;
            this.cartItems = cartItems;
            this.createdAt = LocalDateTime.now();
        }
        
        public Long getUserId() {
            return userId;
        }
        
        public List<Cart> getCartItems() {
            return cartItems;
        }
        
        public LocalDateTime getCreatedAt() {
            return createdAt;
        }
        
        public boolean isOlderThan(int hours) {
            return createdAt.isBefore(LocalDateTime.now().minusHours(hours));
        }
    }
    @Transactional
    public void clearCartByUser(Long userId) {
        cartRepository.deleteByUserId(userId);
    }
    

}