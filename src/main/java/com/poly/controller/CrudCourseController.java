package com.poly.controller;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.List;
import java.util.logging.Logger;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.InputStreamResource;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.poly.entity.Course;
import com.poly.repository.CategoryRepository;
import com.poly.service.CourseService;

@Controller
@RequestMapping("/Crud_Course")
public class CrudCourseController {

    private static final Logger logger = Logger.getLogger(CrudCourseController.class.getName());

    @Autowired
    private CourseService courseService;

    @Autowired
    private CategoryRepository categoryRepo;

    private final String UPLOAD_DIR = "src/main/resources/static/upload/";

    // Hàm tiện ích để thêm các thuộc tính phân trang vào Model
    private void addPaginationAttributes(Model model, int page, int size) {
        Pageable pageable = PageRequest.of(page, size);
        Page<Course> coursePage = courseService.getAllCategories(pageable);
        model.addAttribute("courses", coursePage.getContent());
        model.addAttribute("currentPage", coursePage.getNumber());
        model.addAttribute("totalPages", coursePage.getTotalPages());
        model.addAttribute("pageSize", coursePage.getSize());
        model.addAttribute("totalItems", coursePage.getTotalElements());
        model.addAttribute("categories", categoryRepo.findAll());
        model.addAttribute("course", new Course());
    }

    @GetMapping
    public String listCourses(Model model,
                             @RequestParam(defaultValue = "0") int page,
                             @RequestParam(defaultValue = "10") int size) {
        addPaginationAttributes(model, page, size);
        return "Crud_Course";
    }

    @PostMapping("/add")
    public String addCourse(@ModelAttribute Course course,
                            @RequestParam("fileAnhDaiDien") MultipartFile file,
                            Model model,
                            @RequestParam(defaultValue = "0") int page,
                            @RequestParam(defaultValue = "10") int size) {
        try {
            // Chuẩn hóa tên khóa học
            String tenKhoaHoc = course.getTen_khoa_hoc() != null ? course.getTen_khoa_hoc().trim() : "";
            course.setTen_khoa_hoc(tenKhoaHoc);
            logger.info("Adding course with name: " + tenKhoaHoc);

            // Kiểm tra tên trùng
            if (courseService.existsByTenKhoaHoc(tenKhoaHoc)) {
                logger.warning("Duplicate course name detected: " + tenKhoaHoc);
                model.addAttribute("error", "Tên khóa học đã tồn tại. Vui lòng chọn tên khác.");
                addPaginationAttributes(model, page, size);
                return "Crud_Course";
            }

            // Xử lý ảnh
            if (file != null && !file.isEmpty()) {
                String contentType = file.getContentType();
                if (contentType == null || !contentType.startsWith("image/")) {
                    logger.warning("Invalid file type: " + contentType);
                    model.addAttribute("error", "Chỉ được phép upload file hình ảnh (.png, .jpg, .jpeg, .gif, ...)");
                    addPaginationAttributes(model, page, size);
                    return "Crud_Course";
                }

                String originalFileName = file.getOriginalFilename();
                Path uploadDir = Paths.get(UPLOAD_DIR);

                if (!Files.exists(uploadDir)) {
                    Files.createDirectories(uploadDir);
                }

                Path targetPath = uploadDir.resolve(originalFileName);
                Files.copy(file.getInputStream(), targetPath, StandardCopyOption.REPLACE_EXISTING);
                course.setAnh_dai_dien(originalFileName);
            } else {
                course.setAnh_dai_dien("default.png");
            }

            // Lưu khóa học
            courseService.save(course);
            model.addAttribute("success", "Thêm khóa học thành công!");
            addPaginationAttributes(model, page, size);
            return "Crud_Course";

        } catch (DataIntegrityViolationException e) {
            logger.severe("Data integrity violation: " + e.getMessage());
            model.addAttribute("error", "Tên khóa học đã tồn tại hoặc dữ liệu không hợp lệ.");
            addPaginationAttributes(model, page, size);
            return "Crud_Course";
        } catch (IOException e) {
            logger.severe("Error uploading image: " + e.getMessage());
            model.addAttribute("error", "Lỗi khi tải lên ảnh: " + e.getMessage());
            addPaginationAttributes(model, page, size);
            return "Crud_Course";
        } catch (Exception e) {
            logger.severe("Unexpected error: " + e.getMessage());
            model.addAttribute("error", "Lỗi khi thêm khóa học: " + e.getMessage());
            addPaginationAttributes(model, page, size);
            return "Crud_Course";
        }
    }

    @PostMapping("/update")
    public String updateCourse(@ModelAttribute Course course,
                               @RequestParam("imageFile") MultipartFile file,
                               @RequestParam("oldImage") String oldImage,
                               Model model,
                               @RequestParam(defaultValue = "0") int page,
                               @RequestParam(defaultValue = "10") int size) {
        try {
            // Chuẩn hóa tên khóa học
            String tenKhoaHoc = course.getTen_khoa_hoc() != null ? course.getTen_khoa_hoc().trim() : "";
            course.setTen_khoa_hoc(tenKhoaHoc);
            logger.info("Updating course with name: " + tenKhoaHoc);

            // ✅ Chỉ check tên trùng nhưng bỏ qua khóa học hiện tại
            if (courseService.existsByTenKhoaHocAndNotId(tenKhoaHoc, course.getID_khoa_hoc())) {
                logger.warning("Duplicate course name detected during update: " + tenKhoaHoc);
                model.addAttribute("error", "Tên khóa học đã tồn tại. Vui lòng chọn tên khác.");
                addPaginationAttributes(model, page, size);
                return "Crud_Course";
            }

            // Xử lý ảnh
            if (file != null && !file.isEmpty()) {
                String contentType = file.getContentType();
                if (contentType == null || !contentType.startsWith("image/")) {
                    logger.warning("Invalid file type: " + contentType);
                    model.addAttribute("error", "Chỉ được phép upload file hình ảnh (.png, .jpg, .jpeg, .gif, ...)");
                    addPaginationAttributes(model, page, size);
                    return "Crud_Course";
                }

                String originalFileName = file.getOriginalFilename();
                Path uploadDir = Paths.get(UPLOAD_DIR);
                if (!Files.exists(uploadDir)) {
                    Files.createDirectories(uploadDir);
                }
                Path targetPath = uploadDir.resolve(originalFileName);
                Files.copy(file.getInputStream(), targetPath, StandardCopyOption.REPLACE_EXISTING);
                course.setAnh_dai_dien(originalFileName);
            } else {
                course.setAnh_dai_dien(oldImage);
            }

            // Lưu khóa học
            courseService.save(course);
            model.addAttribute("success", "Cập nhật khóa học thành công!");
            addPaginationAttributes(model, page, size);
            return "Crud_Course";

        } catch (DataIntegrityViolationException e) {
            logger.severe("Data integrity violation during update: " + e.getMessage());
            model.addAttribute("error", "Tên khóa học đã tồn tại hoặc dữ liệu không hợp lệ.");
            addPaginationAttributes(model, page, size);
            return "Crud_Course";
        } catch (IOException e) {
            logger.severe("Error uploading image during update: " + e.getMessage());
            model.addAttribute("error", "Lỗi khi tải lên ảnh: " + e.getMessage());
            addPaginationAttributes(model, page, size);
            return "Crud_Course";
        } catch (Exception e) {
            logger.severe("Unexpected error during update: " + e.getMessage());
            model.addAttribute("error", "Lỗi khi cập nhật khóa học: " + e.getMessage());
            addPaginationAttributes(model, page, size);
            return "Crud_Course";
        }
    }


    @GetMapping("/edit/{id}")
    public String editCourse(@PathVariable Long id, Model model,
                            @RequestParam(defaultValue = "0") int page,
                            @RequestParam(defaultValue = "10") int size) {
        try {
            Course course = courseService.findById(id);
            if (course == null) {
                logger.warning("Course not found with ID: " + id);
                model.addAttribute("error", "Không tìm thấy khóa học với ID: " + id);
            } else {
                model.addAttribute("course", course);
            }
            addPaginationAttributes(model, page, size);
            return "Crud_Course";
        } catch (Exception e) {
            logger.severe("Error loading course: " + e.getMessage());
            model.addAttribute("error", "Lỗi khi tải khóa học: " + e.getMessage());
            addPaginationAttributes(model, page, size);
            return "Crud_Course";
        }
    }

    @GetMapping("/delete/{id}")
    public String deleteCourse(@PathVariable Long id, Model model,
                              @RequestParam(defaultValue = "0") int page,
                              @RequestParam(defaultValue = "10") int size) {
        try {
            courseService.delete(id);
            model.addAttribute("success", "Xóa khóa học thành công!");
            addPaginationAttributes(model, page, size);
            return "Crud_Course";
        } catch (Exception e) {
            logger.severe("Error deleting course: " + e.getMessage());
            model.addAttribute("error", "Khoá học đã có người đăng ký nên không thể xoá");
            addPaginationAttributes(model, page, size);
            return "Crud_Course";
        }
    }

    private void saveFile(MultipartFile file, String fileName) throws IOException {
        Path uploadPath = Paths.get(UPLOAD_DIR);
        if (!Files.exists(uploadPath)) {
            Files.createDirectories(uploadPath);
        }
        Path filePath = uploadPath.resolve(fileName);
        file.transferTo(filePath.toFile());
    }

    @GetMapping("/export")
    public ResponseEntity<InputStreamResource> exportCourses() throws IOException {
        ByteArrayInputStream in = courseService.exportCoursesToExcel();
        HttpHeaders headers = new HttpHeaders();
        headers.add("Content-Disposition", "attachment; filename=courses.xlsx");
        return ResponseEntity.ok()
                .headers(headers)
                .contentType(MediaType.parseMediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
                .body(new InputStreamResource(in));
    }

//    @PostMapping("/import")
//    public String importCourses(@RequestParam("file") MultipartFile file, Model model,
//                               @RequestParam(defaultValue = "0") int page,
//                               @RequestParam(defaultValue = "10") int size) {
//        try {
//            courseService.importCoursesFromExcel(file);
//            model.addAttribute("success", "Nhập danh sách khóa học từ Excel thành công!");
//            addPaginationAttributes(model, page, size);
//            return "Crud_Course";
//        } catch (IOException e) {
//            logger.severe("Error importing Excel file: " + e.getMessage());
//            model.addAttribute("error", "Lỗi khi nhập file Excel: " + e.getMessage());
//            addPaginationAttributes(model, page, size);
//            return "Crud_Course";
//        }
//    }
    
    @PostMapping("/import")
    public String importCourses(@RequestParam("file") MultipartFile file,
                                RedirectAttributes redirectAttributes) {
        if (file.isEmpty()) {
            redirectAttributes.addFlashAttribute("error", "Vui lòng chọn một file Excel để tải lên.");
            return "redirect:/Crud_Course";
        }

        try {
            List<Course> importedCourses = courseService.importCoursesFromExcel(file);

            if (importedCourses.isEmpty()) {
                redirectAttributes.addFlashAttribute("error", "Không có khóa học nào được import từ file Excel.");
                return "redirect:/Crud_Course";
            }

            int added = 0;
            int skipped = 0;

            for (Course course : importedCourses) {
            	 
                if (!courseService.existsByTenKhoaHoc(course.getTen_khoa_hoc())) {
                	// Lưu khóa học
                    courseService.save(course);
                    added++;
                } else {
                    skipped++;
                }
            }

            redirectAttributes.addFlashAttribute("message",
                "Đã nhập " + added + " khóa học (bỏ qua " + skipped + " khóa học trùng) từ file Excel.");

        } catch (IOException e) {
            redirectAttributes.addFlashAttribute("error", "Lỗi khi đọc file Excel: " + e.getMessage());
        } catch (Exception e) {
            redirectAttributes.addFlashAttribute("error", "Đã xảy ra lỗi khi nhập khóa học: " + e.getMessage());
            e.printStackTrace();
        }

        return "redirect:/Crud_Course";
    }

}