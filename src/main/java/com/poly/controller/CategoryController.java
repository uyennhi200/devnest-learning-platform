package com.poly.controller;

import com.poly.entity.Category;
import com.poly.service.CategoryService;
import jakarta.validation.Valid;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.InputStreamResource;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
public class CategoryController {

    @Autowired
    private CategoryService categoryService;

    @GetMapping("/Crud_Categories")
    public String showCategoryManagement(Model model,
                                         @RequestParam(defaultValue = "0") int page,
                                         @RequestParam(defaultValue = "10") int size) {
        Page<Category> categoryPage = categoryService.getAllCategories(PageRequest.of(page, size));
        model.addAttribute("categoryPage", categoryPage);
        model.addAttribute("category", new Category());
        // Xóa thông báo cũ nếu có
     
        return "Crud_Categories";
    }

    @PostMapping("/Crud_Categories/add")
    public String addCategory(@ModelAttribute("category") Category category,
                              @RequestParam(defaultValue = "0") int page,
                              @RequestParam(defaultValue = "5") int size,
                              Model model) {
        if (categoryService.existsByTenDanhMucIgnoreCase(category.getTenDanhMuc())) {
            model.addAttribute("error", "Tên danh mục đã tồn tại, vui lòng nhập tên khác!");
            model.addAttribute("showAddModal", true);
            model.addAttribute("categoryPage", categoryService.getAllCategories(PageRequest.of(page, size)));
            return "Crud_Categories";
        }

        categoryService.createCategory(category);
        return "redirect:/Crud_Categories?page=" + page + "&size=" + size;
    }

    @PostMapping("/Crud_Categories/update/{id}")
    public String updateCategory(@PathVariable Integer id,
                                 @Valid @ModelAttribute("category") Category category,
                                 BindingResult result,
                                 Model model,
                                 @RequestParam(defaultValue = "0") int page,
                                 @RequestParam(defaultValue = "10") int size) {

        Page<Category> categoryPage = categoryService.getAllCategories(PageRequest.of(page, size));
        model.addAttribute("categoryPage", categoryPage);

        if (result.hasErrors()) {
            model.addAttribute("showEditModal", true);
            return "Crud_Categories";
        }

        if (categoryService.existsByTenDanhMucIgnoreCaseAndIdNot(category.getTenDanhMuc(), id)) {
            model.addAttribute("showEditModal", true);
            model.addAttribute("error", "Tên danh mục đã tồn tại");
            return "Crud_Categories";
        }

        categoryService.updateCategory(id, category);
        return "redirect:/Crud_Categories";
    }
    @GetMapping("/Crud_Categories/delete/{id}")
    public String deleteCategory(@PathVariable Integer id,
                                 @RequestParam(defaultValue = "0") int page,
                                 @RequestParam(defaultValue = "10") int size,
                                 Model model,
                                 RedirectAttributes redirectAttributes) {
        try {
            categoryService.deleteCategory(id);
            redirectAttributes.addFlashAttribute("message", "Xóa thành công");
            return "redirect:/Crud_Categories?page=" + page + "&size=" + size;
        } catch (Exception e) {
            Page<Category> categoryPage = categoryService.getAllCategories(PageRequest.of(page, size));
            model.addAttribute("categoryPage", categoryPage);
            model.addAttribute("category", new Category());
            model.addAttribute("error", "Không thể xóa vì thể loại này đã có khóa học con");
            return "Crud_Categories"; // Trả về ngay view, không redirect
        }
    }


    @GetMapping("/Crud_Categories/export")
    public ResponseEntity<InputStreamResource> exportCategories() throws IOException {
        ByteArrayInputStream in = categoryService.exportCategoriesToExcel();
        HttpHeaders headers = new HttpHeaders();
        headers.add("Content-Disposition", "attachment; filename=categories.xlsx");
        return ResponseEntity.ok()
                .headers(headers)
                .contentType(MediaType.parseMediaType(
                        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
                .body(new InputStreamResource(in));
    }

//    @PostMapping("/Crud_Categories/import")
//    public String importCategories(@RequestParam("file") MultipartFile file,
//                                   Model model,
//                                   @RequestParam(defaultValue = "0") int page,
//                                   @RequestParam(defaultValue = "10") int size) {
//        try {
//            categoryService.importCategoriesFromExcel(file);
//        } catch (IOException e) {
//            model.addAttribute("error", "Lỗi khi nhập file Excel: " + e.getMessage());
//            Page<Category> categoryPage = categoryService.getAllCategories(PageRequest.of(page, size));
//            model.addAttribute("categoryPage", categoryPage);
//            model.addAttribute("category", new Category());
//            return "Crud_Categories";
//        }
//        return "redirect:/Crud_Categories";
//    }
    
    @PostMapping("/Crud_Categories/import")
    public String importCategories(@RequestParam("file") MultipartFile file,
                                   RedirectAttributes redirectAttributes,
                                   Model model,
                                   @RequestParam(defaultValue = "0") int page,
                                   @RequestParam(defaultValue = "10") int size){
        if (file.isEmpty()) {
            redirectAttributes.addFlashAttribute("error", "Vui lòng chọn một file Excel để tải lên.");
            return "redirect:/Crud_Categories";
        }

        try {
            List<Category> importedCategories = categoryService.importCategoriesFromExcel(file);

            if (importedCategories.isEmpty()) {
                redirectAttributes.addFlashAttribute("error", "Không có danh mục nào được import từ file Excel.");
                return "redirect:/Crud_Categories";
            }
//          model.addAttribute("error", "Lỗi khi nhập file Excel: " + e.getMessage());
//          Page<Category> categoryPage = categoryService.getAllCategories(PageRequest.of(page, size));
//          model.addAttribute("categoryPage", categoryPage);
//          model.addAttribute("category", new Category());
            int added = 0;
            int skipped = 0;
            for (Category category : importedCategories) {
                if (!categoryService.existsByTenDanhMucIgnoreCase(category.getTenDanhMuc())) {
                    category.setId(null); // tránh ghi đè ID cũ
                    categoryService.createCategory(category);
//                    categoryRepository.save(category);
                    added++;
                } else {
                    skipped++;
                }
            }

            redirectAttributes.addFlashAttribute("message",
                    "Đã nhập " + added + " danh mục (bỏ qua " + skipped + " danh mục trùng) từ file Excel.");

        } catch (IOException e) {
            redirectAttributes.addFlashAttribute("error", "Lỗi khi đọc file Excel: " + e.getMessage());
        } catch (Exception e) {
            redirectAttributes.addFlashAttribute("error", "Đã xảy ra lỗi khi nhập danh mục: " + e.getMessage());
            e.printStackTrace();
        }

        return "redirect:/Crud_Categories";
    }

}