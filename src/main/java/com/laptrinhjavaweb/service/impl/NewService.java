package com.laptrinhjavaweb.service.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.laptrinhjavaweb.dto.NewDTO;
import com.laptrinhjavaweb.entity.CategoryEntity;
import com.laptrinhjavaweb.entity.NewEntity;
import com.laptrinhjavaweb.entity.UserEntity;
import com.laptrinhjavaweb.repository.CategoryRepository;
import com.laptrinhjavaweb.repository.NewRepository;
import com.laptrinhjavaweb.repository.UserRepository;
import com.laptrinhjavaweb.service.INewService;
import com.laptrinhjavaweb.util.SlugUtil;

@Service
public class NewService implements INewService {

    @Autowired
    private NewRepository newRepository;

    @Autowired
    private CategoryRepository categoryRepository;

    @Autowired
    private UserRepository userRepository;

    @Override
    @Transactional(readOnly = true)
    public List<NewDTO> findAll(Pageable pageable) {
        List<NewDTO> results = new ArrayList<>();
        List<NewEntity> entities = newRepository.findAll(pageable).getContent();
        for (NewEntity entity : entities) {
            results.add(toDTO(entity));
        }
        return results;
    }

    @Override
    public int getTotalItem() {
        return (int) newRepository.count();
    }

    @Override
    @Transactional(readOnly = true)
    public List<NewDTO> findAllForAdmin(Pageable pageable, String username, boolean isAdmin) {
        Page<NewEntity> pageData = isAdmin
                ? newRepository.findAllByOrderByIdDesc(pageable)
                : newRepository.findByAuthorUserNameOrderByIdDesc(username, pageable);
        return toDTOList(pageData.getContent());
    }

    @Override
    @Transactional(readOnly = true)
    public int getTotalItemForAdmin(String username, boolean isAdmin) {
        return isAdmin
                ? (int) newRepository.count()
                : (int) newRepository.countByAuthorUserName(username);
    }

    @Override
    @Transactional(readOnly = true)
    public NewDTO findById(long id) {
        NewEntity entity = newRepository.findById(id).orElse(null);
        return entity != null ? toDTO(entity) : null;
    }

    @Override
    @Transactional(readOnly = true)
    public NewDTO findByIdForAdmin(long id, String username, boolean isAdmin) {
        NewEntity entity = newRepository.findById(id).orElse(null);
        if (entity == null) {
            return null;
        }
        if (!isAdmin && (entity.getAuthor() == null || !entity.getAuthor().getUserName().equals(username))) {
            throw new AccessDeniedException("Bạn không có quyền truy cập bài viết này!");
        }
        return toDTO(entity);
    }

    @Override
    @Transactional
    public NewDTO save(NewDTO dto) {
        if (dto.getCategoryCode() == null || dto.getCategoryCode().trim().isEmpty()) {
            throw new IllegalArgumentException("Vui lòng chọn thể loại bài viết!");
        }
        if (dto.getTitle() == null || dto.getTitle().trim().isEmpty()) {
            throw new IllegalArgumentException("Tiêu đề bài viết không được để trống!");
        }
        if (dto.getTitle().trim().length() > 255) {
            throw new IllegalArgumentException("Tiêu đề bài viết tối đa 255 ký tự!");
        }
        if (dto.getShortDescription() == null || dto.getShortDescription().trim().isEmpty()) {
            throw new IllegalArgumentException("Mô tả ngắn không được để trống!");
        }
        if (dto.getShortDescription().trim().length() > 1000) {
            throw new IllegalArgumentException("Mô tả ngắn tối đa 1000 ký tự!");
        }
        String plainContent = dto.getContent() != null
                ? dto.getContent().replaceAll("<[^>]*>", "").replace("&nbsp;", " ").trim()
                : "";
        if (plainContent.isEmpty()) {
            throw new IllegalArgumentException("Nội dung bài viết không được để trống!");
        }

        String currentUsername = getCurrentUsername();
        boolean isAdmin = isCurrentUserAdmin();

        NewEntity entity;
        if (dto.getId() != null) {
            entity = newRepository.findById(dto.getId())
                    .orElseThrow(() -> new IllegalArgumentException("Bài viết không tồn tại!"));
            if (!isAdmin) {
                if (entity.getAuthor() == null || !entity.getAuthor().getUserName().equals(currentUsername)) {
                    throw new AccessDeniedException("Bạn chỉ được sửa bài viết của chính mình!");
                }
                if (entity.getStatus() != null && entity.getStatus() == STATUS_PUBLISHED) {
                    throw new AccessDeniedException("Bài viết đã xuất bản, chỉ ADMIN mới có quyền sửa!");
                }
            }
        } else {
            entity = new NewEntity();
            entity.setViewCount(0);
            if (currentUsername != null) {
                UserEntity author = userRepository.findOneByUserNameAndStatus(currentUsername, 1);
                entity.setAuthor(author);
            }
            entity.setStatus(STATUS_DRAFT);
            entity.setIsHot(false);
        }

        entity.setTitle(dto.getTitle());
        entity.setThumbnail(dto.getThumbnail());
        entity.setVideoUrl(dto.getVideoUrl() != null && !dto.getVideoUrl().trim().isEmpty()
                ? dto.getVideoUrl().trim()
                : null);
        entity.setShortDescription(dto.getShortDescription());
        entity.setContent(dto.getContent());

        if (entity.getSlug() == null || entity.getSlug().trim().isEmpty()) {
            entity.setSlug(generateUniqueSlug(dto.getTitle(), dto.getId()));
        }

        if (isAdmin) {
            if (dto.getIsHot() != null) {
                entity.setIsHot(dto.getIsHot());
            }
            if (dto.getStatus() != null) {
                entity.setStatus(dto.getStatus());
                if (dto.getStatus() == STATUS_PUBLISHED && entity.getPublishedDate() == null) {
                    entity.setPublishedDate(new Date());
                }
            }
        } else {
            entity.setIsHot(false);
            if (entity.getStatus() == null) {
                entity.setStatus(STATUS_DRAFT);
            }
        }

        if (dto.getCategoryCode() != null) {
            CategoryEntity category = categoryRepository.findOneByCode(dto.getCategoryCode().trim());
            if (category == null) {
                throw new IllegalArgumentException("Thể loại bài viết không tồn tại!");
            }
            entity.setCategory(category);
        }
        return toDTO(newRepository.save(entity));
    }

    @Override
    @Transactional
    public NewDTO updateStatus(long id, int targetStatus, String username, boolean isAdmin) {
        NewEntity entity = newRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Bài viết không tồn tại!"));
        if (!isAdmin) {
            if (entity.getAuthor() == null || !entity.getAuthor().getUserName().equals(username)) {
                throw new AccessDeniedException("Bạn không có quyền thao tác trên bài viết này!");
            }
            if (targetStatus != STATUS_PENDING) {
                throw new AccessDeniedException("Biên tập viên chỉ được phép gửi duyệt bài viết!");
            }
            if (entity.getStatus() != null && entity.getStatus() == STATUS_PUBLISHED) {
                throw new AccessDeniedException("Bài viết đã xuất bản!");
            }
        } else {
            if (targetStatus == STATUS_PUBLISHED && entity.getPublishedDate() == null) {
                entity.setPublishedDate(new Date());
            }
        }
        entity.setStatus(targetStatus);
        return toDTO(newRepository.save(entity));
    }

    @Override
    @Transactional
    public void delete(long[] ids) {
        String currentUsername = getCurrentUsername();
        boolean isAdmin = isCurrentUserAdmin();
        for (long id : ids) {
            NewEntity entity = newRepository.findById(id).orElse(null);
            if (entity == null) {
                continue;
            }
            if (!isAdmin) {
                if (entity.getAuthor() == null || !entity.getAuthor().getUserName().equals(currentUsername)) {
                    throw new AccessDeniedException("Bạn chỉ được xóa bài viết của chính mình!");
                }
                if (entity.getStatus() != null && entity.getStatus() == STATUS_PUBLISHED) {
                    throw new AccessDeniedException("Bài viết đã xuất bản, không thể xóa!");
                }
            }
            newRepository.delete(entity);
        }
    }

    private String generateUniqueSlug(String title, Long currentId) {
        String baseSlug = SlugUtil.toSlug(title);
        String candidate = baseSlug;
        int counter = 1;
        while (currentId == null
                ? newRepository.existsBySlug(candidate)
                : newRepository.existsBySlugAndIdNot(candidate, currentId)) {
            candidate = baseSlug + "-" + counter++;
        }
        return candidate;
    }

    private String getCurrentUsername() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || !auth.isAuthenticated() || "anonymousUser".equals(auth.getPrincipal())) {
            return null;
        }
        return auth.getName();
    }

    private boolean isCurrentUserAdmin() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null) {
            return false;
        }
        return auth.getAuthorities().stream()
                .anyMatch(a -> "ROLE_ADMIN".equals(a.getAuthority()));
    }

    @Override
    @Transactional(readOnly = true)
    public NewDTO findPublishedNews(String categoryCode, String keyword, int page, int limit) {
        Pageable pageable = PageRequest.of(Math.max(page - 1, 0), limit);
        Page<NewEntity> pageData;
        if (keyword != null && !keyword.trim().isEmpty()) {
            pageData = newRepository.findByStatusAndTitleContainingIgnoreCaseOrderByPublishedDateDesc(
                    STATUS_PUBLISHED, keyword.trim(), pageable);
        } else if (categoryCode != null && !categoryCode.trim().isEmpty()) {
            pageData = newRepository.findByStatusAndCategoryCodeOrderByPublishedDateDesc(
                    STATUS_PUBLISHED, categoryCode.trim(), pageable);
        } else {
            pageData = newRepository.findByStatusOrderByPublishedDateDesc(STATUS_PUBLISHED, pageable);
        }
        NewDTO result = new NewDTO();
        result.setPage(page);
        result.setLimit(limit);
        result.setTotalItem((int) pageData.getTotalElements());
        result.setTotalPage(Math.max(pageData.getTotalPages(), 1));
        result.setListResult(toDTOList(pageData.getContent()));
        return result;
    }

    @Override
    @Transactional(readOnly = true)
    public NewDTO findHotNews() {
        List<NewEntity> hotList = newRepository.findTop1ByStatusAndIsHotTrueOrderByPublishedDateDesc(STATUS_PUBLISHED);
        if (!hotList.isEmpty()) {
            return toDTO(hotList.get(0));
        }
        Page<NewEntity> latest = newRepository.findByStatusOrderByPublishedDateDesc(
                STATUS_PUBLISHED, PageRequest.of(0, 1));
        return latest.hasContent() ? toDTO(latest.getContent().get(0)) : null;
    }

    @Override
    @Transactional(readOnly = true)
    public List<NewDTO> findMostViewedNews() {
        return toDTOList(newRepository.findTop5ByStatusOrderByViewCountDesc(STATUS_PUBLISHED));
    }

    @Override
    @Transactional
    public NewDTO findPublishedBySlugAndIncreaseView(String slug) {
        NewEntity entity = newRepository.findOneBySlugAndStatus(slug, STATUS_PUBLISHED);
        return increaseViewAndToDTO(entity);
    }

    @Override
    @Transactional
    public NewDTO findPublishedByIdAndIncreaseView(Long id) {
        NewEntity entity = newRepository.findOneByIdAndStatus(id, STATUS_PUBLISHED);
        return increaseViewAndToDTO(entity);
    }

    @Override
    @Transactional(readOnly = true)
    public List<NewDTO> findRelatedNews(String categoryCode, Long excludeId) {
        if (categoryCode == null || excludeId == null) {
            return new ArrayList<>();
        }
        return toDTOList(newRepository.findTop4ByStatusAndCategoryCodeAndIdNotOrderByPublishedDateDesc(
                STATUS_PUBLISHED, categoryCode, excludeId));
    }

    @Override
    @Transactional(readOnly = true)
    public List<NewDTO> findVideoNews(String categoryCode, String keyword) {
        boolean hasCat = categoryCode != null && !categoryCode.trim().isEmpty();
        boolean hasKey = keyword != null && !keyword.trim().isEmpty();
        if (hasCat && hasKey) {
            return toDTOList(newRepository
                    .findByStatusAndCategoryCodeAndVideoUrlIsNotNullAndVideoUrlNotAndTitleContainingIgnoreCaseOrderByPublishedDateDesc(
                            STATUS_PUBLISHED, categoryCode.trim(), "", keyword.trim()));
        }
        if (hasCat) {
            return toDTOList(newRepository.findByStatusAndCategoryCodeAndVideoUrlIsNotNullAndVideoUrlNotOrderByPublishedDateDesc(
                    STATUS_PUBLISHED, categoryCode.trim(), ""));
        }
        if (hasKey) {
            return toDTOList(newRepository
                    .findByStatusAndVideoUrlIsNotNullAndVideoUrlNotAndTitleContainingIgnoreCaseOrderByPublishedDateDesc(
                            STATUS_PUBLISHED, "", keyword.trim()));
        }
        return toDTOList(newRepository.findByStatusAndVideoUrlIsNotNullAndVideoUrlNotOrderByPublishedDateDesc(
                STATUS_PUBLISHED, ""));
    }

    private NewDTO increaseViewAndToDTO(NewEntity entity) {
        if (entity == null) {
            return null;
        }
        int currentViews = entity.getViewCount() != null ? entity.getViewCount() : 0;
        entity.setViewCount(currentViews + 1);
        return toDTO(newRepository.save(entity));
    }

    private List<NewDTO> toDTOList(List<NewEntity> entities) {
        List<NewDTO> results = new ArrayList<>();
        for (NewEntity entity : entities) {
            results.add(toDTO(entity));
        }
        return results;
    }

    private NewDTO toDTO(NewEntity entity) {
        NewDTO dto = new NewDTO();
        dto.setId(entity.getId());
        dto.setTitle(entity.getTitle());
        dto.setSlug(entity.getSlug());
        dto.setThumbnail(entity.getThumbnail());
        dto.setVideoUrl(entity.getVideoUrl());
        dto.setShortDescription(entity.getShortDescription());
        dto.setContent(entity.getContent());
        dto.setViewCount(entity.getViewCount());
        dto.setStatus(entity.getStatus());
        dto.setIsHot(entity.getIsHot());
        dto.setPublishedDate(entity.getPublishedDate());
        if (entity.getCategory() != null) {
            dto.setCategoryId(entity.getCategory().getId());
            dto.setCategoryCode(entity.getCategory().getCode());
            dto.setCategoryName(entity.getCategory().getName());
        }
        if (entity.getAuthor() != null) {
            dto.setAuthorId(entity.getAuthor().getId());
            dto.setAuthorName(entity.getAuthor().getFullName());
        }
        return dto;
    }
}
