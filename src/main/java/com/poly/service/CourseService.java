package com.poly.service;

import com.poly.entity.Category;
import com.poly.entity.Course;
import com.poly.repository.CategoryRepository;
import com.poly.repository.CourseRepository;
import com.poly.repository.UserRepository;

import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.DateUtil;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Iterator;
import java.util.List;
import java.util.logging.Logger;
import java.util.stream.Collectors;

@Service
public class CourseService {

    private static final Logger logger = Logger.getLogger(CourseService.class.getName());
    private static final int PAGE_SIZE = 8;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private CategoryRepository categoryRepository;

    @Autowired
    private CourseRepository courseRepository;

    @Autowired
    private CategoryService cateService;


    private CartService cartService;

    public boolean existsByTenKhoaHoc(String tenKhoaHoc) {
        String trimmedTenKhoaHoc = tenKhoaHoc != null ? tenKhoaHoc.trim() : "";
        boolean exists = courseRepository.existsByTenKhoaHocIgnoreCase(trimmedTenKhoaHoc);
        logger.info("Checked course name: " + trimmedTenKhoaHoc + ", exists: " + exists);
        return exists;
    }

    public boolean existsByTenKhoaHocAndNotId(String tenKhoaHoc, Long id) {
        String trimmedTenKhoaHoc = tenKhoaHoc != null ? tenKhoaHoc.trim() : "";
        boolean exists = courseRepository.existsByTenKhoaHocIgnoreCaseAndIdNot(trimmedTenKhoaHoc, id);
        logger.info("Checked course name: " + trimmedTenKhoaHoc + " (excluding ID: " + id + "), exists: " + exists);
        return exists;
    }

    public Page<Course> getAllCategories(Pageable pageable) {
        return courseRepository.findAll(pageable);
    }

    public List<Category> getAllCate() {
        return categoryRepository.findAll();
    }

    public List<Course> findAll() {
        return courseRepository.findAll();
    }

    public Page<Course> findSearchAll(String query, Pageable pageable) {
        return courseRepository.findCoursesByTenKhoaHocAndStatusTrue(query, pageable);
    }

    public Course findById(Long id) {
        return courseRepository.findById(id).orElse(null);
    }

    public Course save(Course course) {
        return courseRepository.save(course);
    }

    public void delete(Long id) {
        courseRepository.deleteById(id);
    }

    public List<Course> getRandomCourses(int limit) {
        List<Course> courses = courseRepository.findTopNByStatusTrue(limit);
        logger.info("getRandomCourses: Returned " + courses.size() + " courses");
        return courses;
    }

    public List<Course> findRandomCoursesNotInCart(Long userId, int limit) {
        List<Long> cartCourseIds = cartService.getCoursesInCart(userId)
                .stream()
                .map(Course::getID_khoa_hoc)
                .collect(Collectors.toList());
        List<Course> courses = courseRepository.findTopNByStatusTrueAndIdNotIn(cartCourseIds, limit);
        logger.info("findRandomCoursesNotInCart: Returned " + courses.size() + " courses for userId " + userId);
        return courses;
    }

    public List<Course> getCoursesByType(String type) {
        if (type == null || type.equals("all")) {
            return courseRepository.findTopNByStatusTrue(8);
        }
        return courseRepository.findByCategoryTenDanhMucAndStatusTrue(type);
    }

    public List<Course> getCoursesByType(String type, int page) {
        Pageable pageable = PageRequest.of(page, PAGE_SIZE);
        Page<Course> coursePage;

        if (type == null || type.equals("all")) {
            coursePage = courseRepository.findByStatusTrue(pageable);
        } else {
            coursePage = courseRepository.findByCategoryTenDanhMucAndStatusTrue(type, pageable);
        }

        return coursePage.getContent();
    }

    public int getTotalPages(String type) {
        Pageable pageable = PageRequest.of(0, PAGE_SIZE);
        Page<Course> coursePage;

        if (type == null || type.equals("all")) {
            coursePage = courseRepository.findByStatusTrue(pageable);
        } else {
            coursePage = courseRepository.findByCategoryTenDanhMucAndStatusTrue(type, pageable);
        }

        return coursePage.getTotalPages();
    }

    public long getTotalStudents() {
        return courseRepository.countDistinctStudents();
    }

    public long getTotalCourses() {
        return courseRepository.countByStatusTrue();
    }

    public long getTotalInstructors() {
        return userRepository.countByVaiTroAndStatusTrue(true); // Đếm chuyên gia (vai_tro = true)
    }

    public ByteArrayInputStream exportCoursesToExcel() throws IOException {
        List<Course> courses = findAll();
        try (Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            Sheet sheet = workbook.createSheet("Courses");

            // Create header row
            Row headerRow = sheet.createRow(0);
            String[] columns = {"ID", "Tên khóa học", "Mô tả", "Điểm đạt", "Danh mục", "Giá tiền", "Ảnh đại diện", "Trạng thái"};
            for (int i = 0; i < columns.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(columns[i]);
            }

            // Create data rows
            int rowNum = 1;
            for (Course course : courses) {
                Row row = sheet.createRow(rowNum++);
                row.createCell(0).setCellValue(course.getID_khoa_hoc());
                row.createCell(1).setCellValue(course.getTen_khoa_hoc());
                row.createCell(2).setCellValue(course.getMo_ta() != null ? course.getMo_ta() : "");
                row.createCell(3).setCellValue(course.getDiem_dat());
                row.createCell(4).setCellValue(course.getCategory().getTenDanhMuc());
                row.createCell(5).setCellValue(course.getGia_tien());
                row.createCell(6).setCellValue(course.getAnh_dai_dien() != null ? course.getAnh_dai_dien() : "");
                row.createCell(7).setCellValue(course.isStatus() ? "Hoạt động" : "Không hoạt động");
            }

            // Auto-size columns
            for (int i = 0; i < columns.length; i++) {
                sheet.autoSizeColumn(i);
            }

            workbook.write(out);
            return new ByteArrayInputStream(out.toByteArray());
        }
    }

    public List<Course> importCoursesFromExcel(MultipartFile file) throws IOException {
        if (file == null || file.isEmpty()) {
            return Collections.emptyList();
        }

        List<Course> courses = new ArrayList<>();
        try (InputStream is = file.getInputStream(); Workbook workbook = new XSSFWorkbook(is)) {
            Sheet sheet = workbook.getSheetAt(0);
            if (sheet == null) {
                return Collections.emptyList();
            }

            Iterator<Row> rowIterator = sheet.iterator();
            if (rowIterator.hasNext()) {
                rowIterator.next(); // Bỏ header
            }

            int rowNum = 1;
            while (rowIterator.hasNext()) {
                Row row = rowIterator.next();
                rowNum++;

                String tenKhoaHoc = getCellValue(row.getCell(1));
                String moTa = getCellValue(row.getCell(2));
                String diemDatStr = getCellValue(row.getCell(3));
                String danhMuc = getCellValue(row.getCell(4));
                String giaTienStr = getCellValue(row.getCell(5));
                String anhDaiDien = getCellValue(row.getCell(6));
                String trangThai = getCellValue(row.getCell(7));

                if (tenKhoaHoc == null || tenKhoaHoc.trim().isEmpty()) continue;
                if (danhMuc == null || danhMuc.trim().isEmpty()) continue;
                if (diemDatStr == null || diemDatStr.trim().isEmpty()) continue;
                if (giaTienStr == null || giaTienStr.trim().isEmpty()) continue;

                Course course = new Course();
                course.setTen_khoa_hoc(tenKhoaHoc.trim());
                course.setMo_ta(moTa);

                try {
                    course.setDiem_dat(Double.parseDouble(diemDatStr));
                } catch (NumberFormatException e) {
                    continue; // bỏ qua dòng lỗi
                }
                try {
                    course.setGia_tien(Double.parseDouble(giaTienStr));
                } catch (NumberFormatException e) {
                    continue;
                }

                course.setAnh_dai_dien(
                    (anhDaiDien != null && !anhDaiDien.trim().isEmpty()) ? anhDaiDien : "default.png"
                );

                Category category = cateService.getCateByTen(danhMuc);
                if (category == null) continue;
                course.setCategory(category);

                if ("Hoạt động".equalsIgnoreCase(trangThai)) {
                    course.setStatus(true);
                } else if ("Không hoạt động".equalsIgnoreCase(trangThai)) {
                    course.setStatus(false);
                } else {
                    course.setStatus(true);
                }

                courses.add(course);
            }
        }
        return courses; // không lưu, chỉ trả về list hợp lệ
    }

    private String getCellValue(Cell cell) {
        if (cell == null) {
            return null;
        }
        switch (cell.getCellType()) {
            case STRING:
                return cell.getStringCellValue().trim();
            case NUMERIC:
                if (DateUtil.isCellDateFormatted(cell)) {
                    return new SimpleDateFormat("dd/MM/yyyy").format(cell.getDateCellValue());
                }
                double numericValue = cell.getNumericCellValue();
                if (numericValue == Math.floor(numericValue)) {
                    return String.valueOf((long) numericValue); // Tránh .0 nếu là số nguyên
                } else {
                    return String.valueOf(numericValue);
                }
            case BOOLEAN:
                return String.valueOf(cell.getBooleanCellValue());
            default:
                return null;
        }
    }
}