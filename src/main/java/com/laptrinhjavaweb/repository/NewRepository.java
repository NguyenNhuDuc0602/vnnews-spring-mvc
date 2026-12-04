package com.laptrinhjavaweb.repository;

import java.util.List;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import com.laptrinhjavaweb.entity.NewEntity;

public interface NewRepository extends JpaRepository<NewEntity, Long> {

    Page<NewEntity> findByStatusOrderByPublishedDateDesc(int status, Pageable pageable);

    Page<NewEntity> findByStatusAndCategoryCodeOrderByPublishedDateDesc(int status, String categoryCode, Pageable pageable);

    Page<NewEntity> findByStatusAndTitleContainingIgnoreCaseOrderByPublishedDateDesc(int status, String keyword, Pageable pageable);

    List<NewEntity> findTop1ByStatusAndIsHotTrueOrderByPublishedDateDesc(int status);

    List<NewEntity> findTop5ByStatusOrderByViewCountDesc(int status);

    List<NewEntity> findTop4ByStatusAndCategoryCodeAndIdNotOrderByPublishedDateDesc(int status, String categoryCode, Long id);

    NewEntity findOneBySlugAndStatus(String slug, int status);

    NewEntity findOneByIdAndStatus(Long id, int status);

    Page<NewEntity> findAllByOrderByIdDesc(Pageable pageable);

    Page<NewEntity> findByAuthorUserNameOrderByIdDesc(String userName, Pageable pageable);

    long countByAuthorUserName(String userName);

    boolean existsBySlug(String slug);

    boolean existsBySlugAndIdNot(String slug, Long id);

    long countByStatus(int status);

    @Query("SELECT COALESCE(SUM(n.viewCount), 0) FROM NewEntity n")
    long sumViewCount();

    List<NewEntity> findByStatusAndVideoUrlIsNotNullAndVideoUrlNotOrderByPublishedDateDesc(int status, String empty);

    List<NewEntity> findByStatusAndCategoryCodeAndVideoUrlIsNotNullAndVideoUrlNotOrderByPublishedDateDesc(int status, String categoryCode, String empty);

    List<NewEntity> findByStatusAndVideoUrlIsNotNullAndVideoUrlNotAndTitleContainingIgnoreCaseOrderByPublishedDateDesc(int status, String empty, String keyword);

    List<NewEntity> findByStatusAndCategoryCodeAndVideoUrlIsNotNullAndVideoUrlNotAndTitleContainingIgnoreCaseOrderByPublishedDateDesc(int status, String categoryCode, String empty, String keyword);
}
