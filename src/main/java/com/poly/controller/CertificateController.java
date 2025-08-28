package com.poly.controller;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.util.Locale;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.poly.entity.Course;
import com.poly.entity.Enrollment;
import com.poly.entity.User;
import com.poly.repository.CourseRepository;
import com.poly.repository.UserRepository;
import com.poly.service.CourseService;
import com.poly.service.EnrollmentService;
import com.poly.service.MailService;

import jakarta.servlet.http.HttpSession;
import org.thymeleaf.context.Context;
import org.thymeleaf.spring6.SpringTemplateEngine;

import com.openhtmltopdf.pdfboxout.PdfRendererBuilder;

@Controller
public class CertificateController {

    private static final Logger logger = LoggerFactory.getLogger(CertificateController.class);

    @Autowired
    private SpringTemplateEngine templateEngine;

    @Autowired
    private CourseService courseService;

    @Autowired
    private EnrollmentService enrollmentService;

    @Autowired
    private CourseRepository courseRepo;

    @Autowired
    private UserRepository userRepo;

    @Autowired
    private MailService mailService;

    /**
     * Hàm tái sử dụng: Sinh PDF từ template CertificatePDF
     */
    private byte[] generateCertificatePdf(User user, Course course, Enrollment enrollment) {
        try (ByteArrayOutputStream outputStream = new ByteArrayOutputStream()) {
            Context context = new Context(Locale.getDefault());
            context.setVariable("user", user);
            context.setVariable("course", course);
            context.setVariable("enrollment", enrollment);

            String htmlContent = templateEngine.process("CertificatePDF", context);

            PdfRendererBuilder builder = new PdfRendererBuilder();
            builder.useFastMode();

            // Đăng ký font (có kiểm tra null như chỗ download)
            builder.useFont(() -> {
                InputStream fontStream = getClass().getResourceAsStream("/font/Merriweather-VariableFont_opsz,wdth,wght.ttf");
                if (fontStream == null) {
                    logger.error("Font Merriweather-VariableFont_opsz,wdth,wght.ttf not found");
                    throw new IllegalStateException("Font Merriweather not found");
                }
                return fontStream;
            }, "Merri");

            builder.useFont(() -> {
                InputStream fontStream = getClass().getResourceAsStream("/font/MeaCulpa-Regular.ttf");
                if (fontStream == null) {
                    logger.error("Font MeaCulpa-Regular.ttf not found");
                    throw new IllegalStateException("Font MeaCulpa not found");
                }
                return fontStream;
            }, "Mea Culpa");

            builder.useFont(() -> {
                InputStream fontStream = getClass().getResourceAsStream("/font/Roboto-Regular.ttf");
                if (fontStream == null) {
                    logger.error("Font Roboto-Regular.ttf not found");
                    throw new IllegalStateException("Font Roboto not found");
                }
                return fontStream;
            }, "Roboto");

            builder.useFont(() -> {
                InputStream fontStream = getClass().getResourceAsStream("/font/PlayfairDisplay-VariableFont_wght.ttf");
                if (fontStream == null) {
                    logger.error("Font PlayfairDisplay-VariableFont_wght.ttf not found");
                    throw new IllegalStateException("Font Playfair Display not found");
                }
                return fontStream;
            }, "Playfair Display");

            // Base URL để load ảnh y hệt chỗ download
            String baseUrl = getClass().getResource("/static/upload/").toExternalForm();
            builder.withHtmlContent(htmlContent, baseUrl);

            builder.toStream(outputStream);
            builder.run();
            return outputStream.toByteArray();
        } catch (Exception e) {
            logger.error("Error generating certificate PDF for userId={} courseId={}", 
                         user.getIdNguoiDung(), course.getID_khoa_hoc(), e);
            return null;
        }
    }


    @GetMapping("/certificate/{courseId}/{userId}")
    public String showCertificate(HttpSession session,
                                  @PathVariable Long courseId,
                                  @PathVariable Long userId,
                                  Model model,
                                  RedirectAttributes redirectAttributes) {

        User user = userRepo.findById(userId).orElse(null);
        Course course = courseRepo.findById(courseId).orElse(null);
        Enrollment enrollment = enrollmentService.findByUserAndCourse(userId, courseId);

        User currentUser = (User) session.getAttribute("user");

        if (currentUser == null || !currentUser.getIdNguoiDung().equals(userId)) {
            redirectAttributes.addFlashAttribute("certificateErrorMessage", "Bạn không có quyền xem chứng chỉ này.");
            return "redirect:/index";
        }

        if (enrollment == null) {
            redirectAttributes.addFlashAttribute("errorMessage1", "Bạn chưa mua khóa học này nên không thể xem chứng chỉ.");
            return "redirect:/course-detail/" + courseId;
        }

        if (enrollment.getFinishDate() == null) {
            redirectAttributes.addFlashAttribute("errorMessage1", "Bạn chưa hoàn thành khóa học nên chưa thể xem chứng chỉ.");
            return "redirect:/course-detail/" + courseId;
        }

        model.addAttribute("user", user);
        model.addAttribute("course", course);
        model.addAttribute("enrollment", enrollment);

        // Kiểm tra điểm đạt
        if (user != null && course != null && enrollment.getDiem() != null
                && enrollment.getDiem() >= course.getDiem_dat()) {

            String subject = "Chúc mừng bạn nhận được chứng chỉ khóa học " + course.getTen_khoa_hoc();
            double score10 = enrollment.getDiem() / 10.0;

            String content = """
                <html>
                <body style="font-family: Arial, sans-serif; color: #333;">
                    <div style="max-width: 600px; margin: 0 auto; padding: 20px; border: 1px solid #ddd; border-radius: 8px;">
                        <h2 style="color: #2c3e50; text-align: center;">Chúc mừng bạn đã hoàn thành khóa học!</h2>
                        <p>Kính gửi <strong style="text-transform: capitalize;">%s</strong>,</p>
                        <p>Chúng tôi xin chúc mừng bạn đã hoàn thành xuất sắc khóa học <strong style="text-transform: capitalize;">"%s"</strong> 
                        với số điểm <strong>%.0f/10</strong>.</p>
                        <p><strong>Chứng chỉ của bạn đã được đính kèm trong email này dưới dạng tệp PDF.</strong></p>
                        <p>Chúng tôi hy vọng bạn sẽ tiếp tục khám phá các khóa học khác để nâng cao kiến thức và kỹ năng của mình!</p>
                        <p>Trân trọng,<br><strong>Đội ngũ DevNest Learning</strong></p>
                    </div>
                </body>
                </html>
                """.formatted(user.getHoTen(), course.getTen_khoa_hoc(), score10);

            // Sinh PDF chung
            byte[] pdfBytes = generateCertificatePdf(user, course, enrollment);

            try {
                if (pdfBytes != null) {
                    mailService.sendCertificateMailWithAttachment(
                            user.getEmail(),
                            subject,
                            content,
                            pdfBytes,
                            "certificate_" + userId + "_" + courseId + ".pdf"
                    );
                } else {
                    mailService.sendCertificateMail(user.getEmail(), subject, content);
                }
            } catch (Exception e) {
                logger.error("Failed to send certificate email for userId={} courseId={}", userId, courseId, e);
            }
        } else {
            logger.warn("Invalid data for certificate: userId={}, courseId={}, enrollment={}", userId, courseId, enrollment);
        }

        return "Certificate";
    }

    @GetMapping("/certificate/download/{courseId}/{userId}")
    public ResponseEntity<ByteArrayResource> downloadCertificate(@PathVariable Long courseId,
                                                                 @PathVariable Long userId) {
        try {
            Course course = courseService.findById(courseId);
            Enrollment enrollment = enrollmentService.findByUserAndCourse(userId, courseId);

            if (course == null || enrollment == null || enrollment.getUser() == null) {
                return ResponseEntity.badRequest().body(null);
            }

            User user = enrollment.getUser();
            byte[] pdfBytes = generateCertificatePdf(user, course, enrollment);

            if (pdfBytes == null) {
                return ResponseEntity.internalServerError().body(null);
            }

            HttpHeaders headers = new HttpHeaders();
            headers.add(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=certificate_" + userId + "_" + courseId + ".pdf");

            return ResponseEntity.ok()
                    .headers(headers)
                    .contentType(MediaType.APPLICATION_PDF)
                    .body(new ByteArrayResource(pdfBytes));

        } catch (Exception e) {
            logger.error("Failed to generate certificate for userId: {} and courseId: {}", userId, courseId, e);
            return ResponseEntity.internalServerError().body(null);
        }
    }
}
