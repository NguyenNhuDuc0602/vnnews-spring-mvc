package com.laptrinhjavaweb.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import com.laptrinhjavaweb.entity.ShortVideoLikeEntity;

public interface ShortVideoLikeRepository extends JpaRepository<ShortVideoLikeEntity, Long> {
    ShortVideoLikeEntity findOneByShortVideoIdAndUserUserName(Long shortVideoId, String userName);
    boolean existsByShortVideoIdAndUserUserName(Long shortVideoId, String userName);
    long countByShortVideoId(Long shortVideoId);
}
