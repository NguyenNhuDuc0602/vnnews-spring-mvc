package com.laptrinhjavaweb.service.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.laptrinhjavaweb.dto.CategoryDTO;
import com.laptrinhjavaweb.entity.CategoryEntity;
import com.laptrinhjavaweb.repository.CategoryRepository;
import com.laptrinhjavaweb.service.ICategoryService;
import com.laptrinhjavaweb.util.SlugUtil;

@Service
public class CategoryService implements ICategoryService {

    @Autowired
    private CategoryRepository categoryRepository;

    @Override
    public Map<String, String> findAll() {
        Map<String, String> result = new HashMap<>();
        List<CategoryEntity> entities = categoryRepository.findAll();
        for (CategoryEntity item : entities) {
            result.put(item.getCode(), item.getName());
        }
        return result;
    }

    @Override
    @Transactional(readOnly = true)
    public List<CategoryDTO> findAllList() {
        List<CategoryDTO> results = new ArrayList<>();
        for (CategoryEntity entity : categoryRepository.findAll()) {
            results.add(toDTO(entity));
        }
        return results;
    }

    @Override
    @Transactional
    public CategoryDTO save(CategoryDTO dto) {
        if (dto.getName() == null || dto.getName().trim().isEmpty()) {
            throw new IllegalArgumentException("Tên chuyên mục không được để trống!");
        }
        String name = dto.getName().trim();
        if (name.length() > 100) {
            throw new IllegalArgumentException("Tên chuyên mục tối đa 100 ký tự!");
        }
        String code = (dto.getCode() != null && !dto.getCode().trim().isEmpty())
                ? SlugUtil.toSlug(dto.getCode())
                : SlugUtil.toSlug(name);
        if (code.isEmpty()) {
            throw new IllegalArgumentException("Mã chuyên mục không hợp lệ!");
        }
        boolean duplicate = dto.getId() == null
                ? categoryRepository.existsByCode(code)
                : categoryRepository.existsByCodeAndIdNot(code, dto.getId());
        if (duplicate) {
            throw new IllegalArgumentException("Mã chuyên mục '" + code + "' đã tồn tại!");
        }

        CategoryEntity entity = dto.getId() != null
                ? categoryRepository.findById(dto.getId())
                        .orElseThrow(() -> new IllegalArgumentException("Chuyên mục không tồn tại!"))
                : new CategoryEntity();
        entity.setName(name);
        entity.setCode(code);
        return toDTO(categoryRepository.save(entity));
    }

    @Override
    @Transactional
    public void delete(long[] ids) {
        if (ids == null || ids.length == 0) {
            throw new IllegalArgumentException("Vui lòng chọn chuyên mục cần xóa!");
        }
        for (long id : ids) {
            categoryRepository.deleteById(id);
        }
    }

    private CategoryDTO toDTO(CategoryEntity entity) {
        CategoryDTO dto = new CategoryDTO();
        dto.setId(entity.getId());
        dto.setName(entity.getName());
        dto.setCode(entity.getCode());
        return dto;
    }
}
