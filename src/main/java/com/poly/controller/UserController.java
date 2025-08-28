package com.poly.controller;

import com.poly.entity.User;
import com.poly.repository.UserRepository;
import com.poly.service.UserService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.io.IOException;
import java.util.List;

@Controller
public class UserController {

    @Autowired
    private org.springframework.security.crypto.password.PasswordEncoder passwordEncoder;
    @Autowired
    private UserService userService;

    @Autowired
    private UserRepository userRepository;

    @GetMapping("/Crud_User")
    public String showUserManagement(
            Model model,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @ModelAttribute("errorMessage") String errorMessage,
            @ModelAttribute("successMessage") String successMessage) {

        Pageable pageable = PageRequest.of(page, size);
        Page<User> userPage = userService.getAllUsers(pageable);

        model.addAttribute("userPage", userPage);
        model.addAttribute("user", new User());

        // Flash attribute đã được Thymeleaf tự động đưa vào model nếu tồn tại
        return "Crud_User";
    }

    @PostMapping("/Crud_User/add")
    public String addUser(@Valid @ModelAttribute("user") User user, BindingResult result, Model model,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        // Kiểm tra lỗi từ validation
        if (result.hasErrors()) {
            Page<User> userPage = userService.getAllUsers(PageRequest.of(page, size));
            model.addAttribute("userPage", userPage);
            model.addAttribute("showAddModal", true);
            return "Crud_User";
        }

        try {
            userService.createUser(user);
            model.addAttribute("message", "Thêm người dùng thành công!");
        } catch (RuntimeException e) {
            String errorMessage = e.getMessage();
            if (errorMessage.contains("Email đã tồn tại")) {
                result.addError(new FieldError("user", "email", "Email đã tồn tại! Vui lòng sử dụng email khác."));
            } else if (errorMessage.contains("Tên người dùng đã tồn tại")) {
                result.addError(
                        new FieldError("user", "tenNguoiDung", "Tên người dùng đã tồn tại! Vui lòng chọn tên khác."));
            } else {
                model.addAttribute("error", "Lỗi khi thêm người dùng: " + errorMessage);
            }
            Page<User> userPage = userService.getAllUsers(PageRequest.of(page, size));
            model.addAttribute("userPage", userPage);
            model.addAttribute("showAddModal", true);
            return "Crud_User";
        }
        return "redirect:/Crud_User";
    }

    @PostMapping("/Crud_User/update/{id}")
    public String updateUser(@PathVariable Long id, @ModelAttribute("user") User user, BindingResult result,
            Model model,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        // Lấy user cũ từ DB
        User oldUser = userService.getUserById(id);

        // Nếu mật khẩu nhập mới (không trống), kiểm tra ràng buộc
        if (user.getMatKhau() != null && !user.getMatKhau().trim().isEmpty()) {
            if (user.getMatKhau().length() < 6) {
                result.addError(new FieldError("user", "matKhau", "Mật khẩu phải có ít nhất 6 ký tự"));
            }
        }

        // Nếu có lỗi thì trả về form
        if (result.hasErrors()) {
            Page<User> userPage = userService.getAllUsers(PageRequest.of(page, size));
            model.addAttribute("userPage", userPage);
            model.addAttribute("showEditModal", true);
            return "Crud_User";
        }

        try {
            // Nếu mật khẩu để trống thì giữ mật khẩu cũ
            if (user.getMatKhau() == null || user.getMatKhau().trim().isEmpty()) {
                user.setMatKhau(oldUser.getMatKhau());
            } else {
                // Nếu nhập mật khẩu mới thì băm lại
                user.setMatKhau(passwordEncoder.encode(user.getMatKhau()));
            }

            userService.updateUser(id, user);
            model.addAttribute("message", "Cập nhật người dùng thành công!");
        } catch (RuntimeException e) {
            String errorMessage = e.getMessage();
            if (errorMessage.contains("Email đã tồn tại")) {
                result.addError(new FieldError("user", "email", "Email đã tồn tại! Vui lòng sử dụng email khác."));
            } else if (errorMessage.contains("Tên người dùng đã tồn tại")) {
                result.addError(
                        new FieldError("user", "tenNguoiDung", "Tên người dùng đã tồn tại! Vui lòng chọn tên khác."));
            } else {
                model.addAttribute("error", "Lỗi khi cập nhật người dùng: " + errorMessage);
            }
            Page<User> userPage = userService.getAllUsers(PageRequest.of(page, size));
            model.addAttribute("userPage", userPage);
            model.addAttribute("showEditModal", true);
            return "Crud_User";
        }
        return "redirect:/Crud_User";
    }

    @GetMapping("/Crud_User/delete/{id}")
    public String deleteUser(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        if (userRepository.existsByIdNguoiDungAndEnrollmentsIsNotEmpty(id)) {
            redirectAttributes.addFlashAttribute("errorMessage", "Không thể xóa vì người dùng đã đăng ký khóa học.");
        } else {
            userService.deleteUser(id);
            redirectAttributes.addFlashAttribute("successMessage", "Xóa người dùng thành công.");
        }
        return "redirect:/Crud_User";
    }

    @PostMapping("/Crud_User/import")
    public String importUsersFromExcel(@RequestParam("file") MultipartFile file,
            RedirectAttributes redirectAttributes) {
        if (file.isEmpty()) {
            redirectAttributes.addFlashAttribute("error", "Vui lòng chọn một file Excel để tải lên.");
            return "redirect:/Crud_User";
        }

        try {
            List<User> importedUsers = userService.importUsersFromExcel(file);

            if (importedUsers.isEmpty()) {
                redirectAttributes.addFlashAttribute("error", "Không có người dùng hợp lệ nào import từ file Excel.");
                return "redirect:/Crud_User";
            }

            int added = 0;
            int skipped = 0;

            for (User user : importedUsers) {
                if (!userService.existsByEmail(user.getEmail())) {
                    userService.createUser(user);
                    added++;
                } else {
                    skipped++;
                }
            }

            redirectAttributes.addFlashAttribute("message",
                    "Đã nhập " + added + " người dùng (bỏ qua " + skipped + " người dùng trùng) từ file Excel.");

        } catch (IOException e) {
            redirectAttributes.addFlashAttribute("error", "Lỗi khi đọc file Excel: " + e.getMessage());
        } catch (Exception e) {
            redirectAttributes.addFlashAttribute("error", "Đã xảy ra lỗi khi nhập người dùng: " + e.getMessage());
            e.printStackTrace();
        }

        return "redirect:/Crud_User";
    }

    @GetMapping("/Crud_User/export")
    public ResponseEntity<ByteArrayResource> exportUsersToExcel() throws IOException {
        byte[] excelBytes = userService.exportUsersToExcel();
        ByteArrayResource resource = new ByteArrayResource(excelBytes);

        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=users.xlsx")
                .contentType(MediaType.APPLICATION_OCTET_STREAM)
                .contentLength(excelBytes.length)
                .body(resource);
    }
}