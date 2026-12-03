package com.laptrinhjavaweb.service;

import java.util.List;

import com.laptrinhjavaweb.dto.NewDTO;

public interface IProfileNewsService {
    void recordView(String userName, Long newsId);
    boolean isSaved(String userName, Long newsId);
    boolean toggleSave(String userName, Long newsId);
    List<NewDTO> findSavedNews(String userName);
    List<NewDTO> findViewedNews(String userName);
    long countSavedNews(String userName);
    long countViewedNews(String userName);
}
