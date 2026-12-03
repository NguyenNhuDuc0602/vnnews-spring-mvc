package com.laptrinhjavaweb.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.laptrinhjavaweb.entity.CommentEntity;

public interface CommentRepository extends JpaRepository<CommentEntity, Long> {
    List<CommentEntity> findByNewsIdAndStatusAndParentIsNullOrderByCreatedDateDesc(Long newsId, int status);
    List<CommentEntity> findByParentIdAndStatusOrderByCreatedDateAsc(Long parentId, int status);
    List<CommentEntity> findAllByOrderByIdDesc();
    List<CommentEntity> findByUserUserNameOrderByCreatedDateDesc(String userName);
}
