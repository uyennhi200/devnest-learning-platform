

package com.poly.service;

import com.poly.dto.DiscountDTO;
import com.poly.entity.Discount;
import org.apache.poi.ss.usermodel.Workbook;
import org.springframework.data.domain.Page;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

public interface DiscountService {
    Page<DiscountDTO> getAllDiscounts(int page, int size);
    List<DiscountDTO> getAllDiscounts();
    
    DiscountDTO getDiscountById(Long id);
    
    DiscountDTO createDiscount(DiscountDTO discountDTO);
    
    DiscountDTO updateDiscount(Long id, DiscountDTO discountDTO);
    
    void deleteDiscount(Long id);
    
    List<DiscountDTO> getActiveDiscounts();
    
    Workbook exportDiscountsToExcel();
    List<DiscountDTO> importDiscountsFromExcel(MultipartFile file) throws Exception;
}
