package com.laptrinhjavaweb.service.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.laptrinhjavaweb.dto.NewDTO;
import com.laptrinhjavaweb.entity.NewEntity;
import com.laptrinhjavaweb.entity.SavedNewsEntity;
import com.laptrinhjavaweb.entity.UserEntity;
import com.laptrinhjavaweb.entity.ViewedNewsEntity;
import com.laptrinhjavaweb.repository.NewRepository;
import com.laptrinhjavaweb.repository.SavedNewsRepository;
import com.laptrinhjavaweb.repository.UserRepository;
import com.laptrinhjavaweb.repository.ViewedNewsRepository;
import com.laptrinhjavaweb.service.IProfileNewsService;

@Service
public class ProfileNewsService implements IProfileNewsService {

    @Autowired
    private SavedNewsRepository savedNewsRepository;

    @Autowired
    private ViewedNewsRepository viewedNewsRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private NewRepository newRepository;

    @Override
    @Transactional
    public void recordView(String userName, Long newsId) {
        if (userName == null || newsId == null) {
            return;
        }
        ViewedNewsEntity existing = viewedNewsRepository.findOneByUserUserNameAndNewsId(userName, newsId);
        if (existing != null) {
            existing.setViewedDate(new Date());
            viewedNewsRepository.save(existing);
            return;
        }
        UserEntity user = userRepository.findOneByUserNameAndStatus(userName, 1);
        NewEntity news = newRepository.findById(newsId).orElse(null);
        if (user == null || news == null) {
            return;
        }
        ViewedNewsEntity entity = new ViewedNewsEntity();
        entity.setUser(user);
        entity.setNews(news);
        entity.setViewedDate(new Date());
        viewedNewsRepository.save(entity);
    }

    @Override
    @Transactional(readOnly = true)
    public boolean isSaved(String userName, Long newsId) {
        if (userName == null || newsId == null) {
            return false;
        }
        return savedNewsRepository.existsByUserUserNameAndNewsId(userName, newsId);
    }

    @Override
    @Transactional
    public boolean toggleSave(String userName, Long newsId) {
        SavedNewsEntity existing = savedNewsRepository.findOneByUserUserNameAndNewsId(userName, newsId);
        if (existing != null) {
            savedNewsRepository.delete(existing);
            return false;
        }
        UserEntity user = userRepository.findOneByUserNameAndStatus(userName, 1);
        NewEntity news = newRepository.findById(newsId)
                .orElseThrow(() -> new IllegalArgumentException("Bài viết không tồn tại!"));
        if (user == null) {
            throw new IllegalStateException("Tài khoản không hợp lệ!");
        }
        SavedNewsEntity entity = new SavedNewsEntity();
        entity.setUser(user);
        entity.setNews(news);
        entity.setCreatedDate(new Date());
        savedNewsRepository.save(entity);
        return true;
    }

    @Override
    @Transactional(readOnly = true)
    public List<NewDTO> findSavedNews(String userName) {
        List<NewDTO> results = new ArrayList<>();
        for (SavedNewsEntity item : savedNewsRepository.findByUserUserNameOrderByCreatedDateDesc(userName)) {
            if (item.getNews() != null) {
                results.add(toDTO(item.getNews(), item.getCreatedDate()));
            }
        }
        return results;
    }

    @Override
    @Transactional(readOnly = true)
    public List<NewDTO> findViewedNews(String userName) {
        List<NewDTO> results = new ArrayList<>();
        for (ViewedNewsEntity item : viewedNewsRepository.findByUserUserNameOrderByViewedDateDesc(userName)) {
            if (item.getNews() != null) {
                results.add(toDTO(item.getNews(), item.getViewedDate()));
            }
        }
        return results;
    }

    @Override
    @Transactional(readOnly = true)
    public long countSavedNews(String userName) {
        return savedNewsRepository.countByUserUserName(userName);
    }

    @Override
    @Transactional(readOnly = true)
    public long countViewedNews(String userName) {
        return viewedNewsRepository.countByUserUserName(userName);
    }

    private NewDTO toDTO(NewEntity entity, Date actionDate) {
        NewDTO dto = new NewDTO();
        dto.setId(entity.getId());
        dto.setTitle(entity.getTitle());
        dto.setSlug(entity.getSlug());
        dto.setThumbnail(entity.getThumbnail());
        dto.setShortDescription(entity.getShortDescription());
        dto.setViewCount(entity.getViewCount());
        dto.setPublishedDate(actionDate);
        if (entity.getCategory() != null) {
            dto.setCategoryCode(entity.getCategory().getCode());
            dto.setCategoryName(entity.getCategory().getName());
        }
        return dto;
    }
}
