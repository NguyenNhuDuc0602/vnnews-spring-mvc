package com.laptrinhjavaweb.api.admin;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import com.laptrinhjavaweb.dto.CategoryDTO;
import com.laptrinhjavaweb.service.ICategoryService;

@RestController
public class CategoryAPI {

    @Autowired
    private ICategoryService categoryService;

    @PostMapping("/api/category")
    public ResponseEntity<?> createCategory(@RequestBody CategoryDTO dto) {
        try {
            return ResponseEntity.ok(categoryService.save(dto));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PutMapping("/api/category")
    public ResponseEntity<?> updateCategory(@RequestBody CategoryDTO dto) {
        try {
            return ResponseEntity.ok(categoryService.save(dto));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @DeleteMapping("/api/category")
    public ResponseEntity<String> deleteCategory(@RequestBody long[] ids) {
        try {
            categoryService.delete(ids);
            return ResponseEntity.ok().build();
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        } catch (DataIntegrityViolationException e) {
            return ResponseEntity.badRequest().body("Không thể xóa chuyên mục đang có bài viết hoặc video!");
        }
    }
}
