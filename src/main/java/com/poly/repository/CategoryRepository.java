package com.poly.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import com.poly.entity.Category;

@Repository
public interface CategoryRepository extends JpaRepository<Category, Integer> {

    // Kiểm tra trùng tên chính xác
    boolean existsByTenDanhMuc(String tenDanhMuc);

    // ✅ Kiểm tra trùng tên (không phân biệt hoa thường)
    boolean existsByTenDanhMucIgnoreCase(String tenDanhMuc);

    // ✅ Kiểm tra trùng tên khi update (không phân biệt hoa thường, bỏ qua ID hiện
    // tại)
    boolean existsByTenDanhMucIgnoreCaseAndIdNot(String tenDanhMuc, Integer id);

    @Query("SELECT c FROM Category c WHERE c.status = true AND (LOWER(c.tenDanhMuc) LIKE LOWER(CONCAT('%', :keyword, '%')) OR LOWER(c.description) LIKE LOWER(CONCAT('%', :keyword, '%')))")
    List<Category> findByTenDanhMucOrDescriptionContainingIgnoreCaseAndStatusTrue(@Param("keyword") String keyword);

    Optional<Category> findByTenDanhMuc(String tenDanhMuc);

    List<Category> findByStatus(boolean b);

    // ...existing code...
    List<Category> findAllByTenDanhMuc(String tenDanhMuc);
    // ...existing code...
}
