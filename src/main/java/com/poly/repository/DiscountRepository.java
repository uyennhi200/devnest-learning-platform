package com.poly.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.poly.entity.Discount;

import java.time.LocalDate;
import java.util.List;

public interface DiscountRepository extends JpaRepository<Discount, Long> {
    
    @Query("SELECT d FROM Discount d WHERE d.status = true AND d.start_date <= :today AND d.end_date >= :today")
    List<Discount> findActiveDiscounts(@Param("today") LocalDate today);

   
  

        @Query("SELECT COUNT(d) > 0 FROM Discount d WHERE LOWER(d.discount_name) = LOWER(:name)")
        boolean existsByDiscountNameIgnoreCase(@Param("name") String name);

        @Query("SELECT COUNT(d) > 0 FROM Discount d WHERE LOWER(d.discount_name) = LOWER(:name) AND d.id <> :id")
        boolean existsByDiscountNameIgnoreCaseAndIdNot(@Param("name") String name, @Param("id") Long id);
    }


