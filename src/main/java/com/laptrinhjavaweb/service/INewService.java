package com.laptrinhjavaweb.service;

import java.util.List;

import org.springframework.data.domain.Pageable;

import com.laptrinhjavaweb.dto.NewDTO;

public interface INewService {
    int STATUS_DRAFT = 0;
    int STATUS_PENDING = 1;
    int STATUS_PUBLISHED = 2;
    int STATUS_HIDDEN = 3;

    List<NewDTO> findAll(Pageable pageable);
    int getTotalItem();
    List<NewDTO> findAllForAdmin(Pageable pageable, String username, boolean isAdmin);
    int getTotalItemForAdmin(String username, boolean isAdmin);
    NewDTO findById(long id);
    NewDTO findByIdForAdmin(long id, String username, boolean isAdmin);
    NewDTO save(NewDTO dto);
    NewDTO updateStatus(long id, int status, String username, boolean isAdmin);
    void delete(long[] ids);

    NewDTO findPublishedNews(String categoryCode, String keyword, int page, int limit);
    NewDTO findHotNews();
    List<NewDTO> findMostViewedNews();
    NewDTO findPublishedBySlugAndIncreaseView(String slug);
    NewDTO findPublishedByIdAndIncreaseView(Long id);
    List<NewDTO> findRelatedNews(String categoryCode, Long excludeId);
    List<NewDTO> findVideoNews(String categoryCode, String keyword);
}
