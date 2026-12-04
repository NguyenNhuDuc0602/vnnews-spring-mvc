package com.laptrinhjavaweb.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.laptrinhjavaweb.entity.ShortVideoEntity;

public interface ShortVideoRepository extends JpaRepository<ShortVideoEntity, Long> {

    List<ShortVideoEntity> findAllByOrderByIdDesc();

    List<ShortVideoEntity> findByAuthorUserNameOrderByIdDesc(String userName);

    List<ShortVideoEntity> findByStatusOrderByIdDesc(int status);

    List<ShortVideoEntity> findByStatusAndCategoryCodeOrderByIdDesc(int status, String categoryCode);

    List<ShortVideoEntity> findByStatusAndTitleContainingIgnoreCaseOrderByIdDesc(int status, String keyword);

    List<ShortVideoEntity> findByStatusAndCategoryCodeAndTitleContainingIgnoreCaseOrderByIdDesc(
            int status, String categoryCode, String keyword);
}
