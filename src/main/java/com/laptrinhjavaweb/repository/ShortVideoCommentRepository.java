package com.laptrinhjavaweb.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.laptrinhjavaweb.entity.ShortVideoCommentEntity;

public interface ShortVideoCommentRepository extends JpaRepository<ShortVideoCommentEntity, Long> {
    List<ShortVideoCommentEntity> findByShortVideoIdAndParentIsNullOrderByCreatedDateAsc(Long shortVideoId);
    long countByShortVideoId(Long shortVideoId);
}
