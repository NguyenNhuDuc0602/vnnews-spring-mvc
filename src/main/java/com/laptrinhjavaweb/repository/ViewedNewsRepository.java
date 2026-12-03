package com.laptrinhjavaweb.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.laptrinhjavaweb.entity.ViewedNewsEntity;

public interface ViewedNewsRepository extends JpaRepository<ViewedNewsEntity, Long> {
    List<ViewedNewsEntity> findByUserUserNameOrderByViewedDateDesc(String userName);
    ViewedNewsEntity findOneByUserUserNameAndNewsId(String userName, Long newsId);
    long countByUserUserName(String userName);
}
