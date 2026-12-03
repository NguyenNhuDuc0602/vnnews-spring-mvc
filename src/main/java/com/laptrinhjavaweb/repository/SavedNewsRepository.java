package com.laptrinhjavaweb.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.laptrinhjavaweb.entity.SavedNewsEntity;

public interface SavedNewsRepository extends JpaRepository<SavedNewsEntity, Long> {
    List<SavedNewsEntity> findByUserUserNameOrderByCreatedDateDesc(String userName);
    SavedNewsEntity findOneByUserUserNameAndNewsId(String userName, Long newsId);
    boolean existsByUserUserNameAndNewsId(String userName, Long newsId);
    long countByUserUserName(String userName);
}
