package com.laptrinhjavaweb.service.impl;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.laptrinhjavaweb.dto.ShortVideoCommentDTO;
import com.laptrinhjavaweb.dto.ShortVideoDTO;
import com.laptrinhjavaweb.entity.CategoryEntity;
import com.laptrinhjavaweb.entity.ShortVideoCommentEntity;
import com.laptrinhjavaweb.entity.ShortVideoEntity;
import com.laptrinhjavaweb.entity.ShortVideoLikeEntity;
import com.laptrinhjavaweb.entity.UserEntity;
import com.laptrinhjavaweb.repository.CategoryRepository;
import com.laptrinhjavaweb.repository.ShortVideoCommentRepository;
import com.laptrinhjavaweb.repository.ShortVideoLikeRepository;
import com.laptrinhjavaweb.repository.ShortVideoRepository;
import com.laptrinhjavaweb.repository.UserRepository;
import com.laptrinhjavaweb.service.IShortVideoService;

@Service
public class ShortVideoService implements IShortVideoService {

    @Autowired
    private ShortVideoRepository shortVideoRepository;

    @Autowired
    private ShortVideoLikeRepository shortVideoLikeRepository;

    @Autowired
    private ShortVideoCommentRepository shortVideoCommentRepository;

    @Autowired
    private CategoryRepository categoryRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ShortVideoRealtimeService realtimeService;

    @Override
    @Transactional(readOnly = true)
    public List<ShortVideoDTO> findPublished(String categoryCode, String keyword, String currentUsername) {
        boolean hasCat = categoryCode != null && !categoryCode.trim().isEmpty();
        boolean hasKey = keyword != null && !keyword.trim().isEmpty();
        List<ShortVideoEntity> entities;
        if (hasCat && hasKey) {
            entities = shortVideoRepository
                    .findByStatusAndCategoryCodeAndTitleContainingIgnoreCaseOrderByIdDesc(
                            STATUS_PUBLISHED, categoryCode.trim(), keyword.trim());
        } else if (hasCat) {
            entities = shortVideoRepository.findByStatusAndCategoryCodeOrderByIdDesc(
                    STATUS_PUBLISHED, categoryCode.trim());
        } else if (hasKey) {
            entities = shortVideoRepository.findByStatusAndTitleContainingIgnoreCaseOrderByIdDesc(
                    STATUS_PUBLISHED, keyword.trim());
        } else {
            entities = shortVideoRepository.findByStatusOrderByIdDesc(STATUS_PUBLISHED);
        }
        List<ShortVideoDTO> list = new ArrayList<>();
        for (ShortVideoEntity e : entities) {
            ShortVideoDTO dto = toDTO(e);
            dto.setCommentCount(shortVideoCommentRepository.countByShortVideoId(e.getId()));
            if (currentUsername != null) {
                dto.setLiked(shortVideoLikeRepository.existsByShortVideoIdAndUserUserName(e.getId(), currentUsername));
            }
            list.add(dto);
        }
        return list;
    }

    @Override
    @Transactional(readOnly = true)
    public List<ShortVideoDTO> findAllForAdmin(String username, boolean isAdmin) {
        List<ShortVideoEntity> entities = isAdmin
                ? shortVideoRepository.findAllByOrderByIdDesc()
                : shortVideoRepository.findByAuthorUserNameOrderByIdDesc(username);
        return toDTOList(entities);
    }

    @Override
    @Transactional(readOnly = true)
    public ShortVideoDTO findByIdForAdmin(long id, String username, boolean isAdmin) {
        ShortVideoEntity entity = shortVideoRepository.findById(id).orElse(null);
        if (entity == null) {
            return null;
        }
        if (!isAdmin && (entity.getAuthor() == null || !entity.getAuthor().getUserName().equals(username))) {
            throw new AccessDeniedException("Bạn không có quyền truy cập video này!");
        }
        return toDTO(entity);
    }

    @Override
    @Transactional
    public ShortVideoDTO save(ShortVideoDTO dto, String username, boolean isAdmin) {
        if (dto.getTitle() == null || dto.getTitle().trim().isEmpty()) {
            throw new IllegalArgumentException("Tiêu đề video không được để trống!");
        }
        if (dto.getTitle().trim().length() > 255) {
            throw new IllegalArgumentException("Tiêu đề video tối đa 255 ký tự!");
        }
        if (dto.getVideoUrl() == null || dto.getVideoUrl().trim().isEmpty()) {
            throw new IllegalArgumentException("Vui lòng upload hoặc nhập URL video!");
        }
        String videoUrl = dto.getVideoUrl().trim();
        if (videoUrl.length() > 500 || (!videoUrl.startsWith("http://") && !videoUrl.startsWith("https://") && !videoUrl.startsWith("/"))) {
            throw new IllegalArgumentException("URL video không hợp lệ!");
        }

        ShortVideoEntity entity;
        if (dto.getId() != null) {
            entity = shortVideoRepository.findById(dto.getId())
                    .orElseThrow(() -> new IllegalArgumentException("Video không tồn tại!"));
            if (!isAdmin) {
                if (entity.getAuthor() == null || !entity.getAuthor().getUserName().equals(username)) {
                    throw new AccessDeniedException("Bạn chỉ được sửa video của chính mình!");
                }
                if (entity.getStatus() != null && entity.getStatus() == STATUS_PUBLISHED) {
                    throw new AccessDeniedException("Video đã xuất bản, chỉ ADMIN mới có quyền sửa!");
                }
            }
        } else {
            entity = new ShortVideoEntity();
            entity.setViewCount(0);
            entity.setLikeCount(0);
            entity.setShareCount(0);
            if (username != null) {
                UserEntity author = userRepository.findOneByUserNameAndStatus(username, 1);
                entity.setAuthor(author);
            }
            entity.setStatus(isAdmin && dto.getStatus() != null ? dto.getStatus() : STATUS_DRAFT);
        }

        entity.setTitle(dto.getTitle().trim());
        entity.setVideoUrl(dto.getVideoUrl().trim());
        entity.setDescription(dto.getDescription() != null ? dto.getDescription().trim() : null);

        if (isAdmin && dto.getStatus() != null) {
            entity.setStatus(dto.getStatus());
        } else if (!isAdmin && entity.getStatus() == null) {
            entity.setStatus(STATUS_DRAFT);
        }

        if (dto.getCategoryCode() != null && !dto.getCategoryCode().trim().isEmpty()) {
            CategoryEntity cat = categoryRepository.findOneByCode(dto.getCategoryCode().trim());
            if (cat == null) {
                throw new IllegalArgumentException("Chuyên mục không tồn tại!");
            }
            entity.setCategory(cat);
        } else {
            entity.setCategory(null);
        }

        return toDTO(shortVideoRepository.save(entity));
    }

    @Override
    @Transactional
    public ShortVideoDTO updateStatus(long id, int targetStatus, String username, boolean isAdmin) {
        ShortVideoEntity entity = shortVideoRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Video không tồn tại!"));
        if (!isAdmin) {
            if (entity.getAuthor() == null || !entity.getAuthor().getUserName().equals(username)) {
                throw new AccessDeniedException("Bạn không có quyền thao tác trên video này!");
            }
            if (targetStatus != STATUS_PENDING) {
                throw new AccessDeniedException("Biên tập viên chỉ được phép gửi duyệt video!");
            }
            if (entity.getStatus() != null && entity.getStatus() == STATUS_PUBLISHED) {
                throw new AccessDeniedException("Video đã xuất bản!");
            }
        }
        entity.setStatus(targetStatus);
        return toDTO(shortVideoRepository.save(entity));
    }

    @Override
    @Transactional
    public void delete(long[] ids, String username, boolean isAdmin) {
        if (ids == null) return;
        for (long id : ids) {
            ShortVideoEntity entity = shortVideoRepository.findById(id).orElse(null);
            if (entity == null) continue;
            if (!isAdmin) {
                if (entity.getAuthor() == null || !entity.getAuthor().getUserName().equals(username)) {
                    throw new AccessDeniedException("Bạn chỉ được xóa video của chính mình!");
                }
                if (entity.getStatus() != null && entity.getStatus() == STATUS_PUBLISHED) {
                    throw new AccessDeniedException("Video đã xuất bản, không thể xóa!");
                }
            }
            shortVideoRepository.delete(entity);
        }
    }

    @Override
    @Transactional
    public Map<String, Object> toggleLike(long videoId, String username) {
        ShortVideoEntity video = shortVideoRepository.findById(videoId)
                .orElseThrow(() -> new IllegalArgumentException("Video không tồn tại!"));
        UserEntity user = userRepository.findOneByUserNameAndStatus(username, 1);
        if (user == null) {
            throw new IllegalArgumentException("Tài khoản không hợp lệ!");
        }

        ShortVideoLikeEntity existing = shortVideoLikeRepository.findOneByShortVideoIdAndUserUserName(videoId, username);
        boolean liked;
        if (existing != null) {
            shortVideoLikeRepository.delete(existing);
            liked = false;
        } else {
            ShortVideoLikeEntity like = new ShortVideoLikeEntity();
            like.setShortVideo(video);
            like.setUser(user);
            shortVideoLikeRepository.save(like);
            liked = true;
        }

        int likeCount = (int) shortVideoLikeRepository.countByShortVideoId(videoId);
        video.setLikeCount(likeCount);
        shortVideoRepository.save(video);

        Map<String, Object> stats = buildStatsPayload(video);
        realtimeService.broadcast("stats", stats);

        Map<String, Object> result = new HashMap<>(stats);
        result.put("liked", liked);
        return result;
    }

    @Override
    @Transactional
    public Map<String, Object> incrementShare(long videoId) {
        ShortVideoEntity video = shortVideoRepository.findById(videoId)
                .orElseThrow(() -> new IllegalArgumentException("Video không tồn tại!"));
        int nextShare = (video.getShareCount() != null ? video.getShareCount() : 0) + 1;
        video.setShareCount(nextShare);
        shortVideoRepository.save(video);

        Map<String, Object> stats = buildStatsPayload(video);
        realtimeService.broadcast("stats", stats);
        return stats;
    }

    @Override
    @Transactional(readOnly = true)
    public List<ShortVideoCommentDTO> getComments(long videoId) {
        List<ShortVideoCommentEntity> entities = shortVideoCommentRepository
                .findByShortVideoIdAndParentIsNullOrderByCreatedDateAsc(videoId);
        List<ShortVideoCommentDTO> list = new ArrayList<>();
        for (ShortVideoCommentEntity e : entities) {
            list.add(toCommentDTO(e, true));
        }
        return list;
    }

    @Override
    @Transactional
    public Map<String, Object> addComment(long videoId, String username, String content, Long parentId) {
        if (content == null || content.trim().isEmpty()) {
            throw new IllegalArgumentException("Nội dung bình luận không được để trống!");
        }
        if (content.trim().length() > 1000) {
            throw new IllegalArgumentException("Bình luận tối đa 1000 ký tự!");
        }
        ShortVideoEntity video = shortVideoRepository.findById(videoId)
                .orElseThrow(() -> new IllegalArgumentException("Video không tồn tại!"));
        UserEntity user = userRepository.findOneByUserNameAndStatus(username, 1);
        if (user == null) {
            throw new IllegalArgumentException("Tài khoản không hợp lệ!");
        }

        ShortVideoCommentEntity entity = new ShortVideoCommentEntity();
        entity.setShortVideo(video);
        entity.setUser(user);
        entity.setContent(content.trim());
        entity.setEdited(false);

        if (parentId != null) {
            ShortVideoCommentEntity parent = shortVideoCommentRepository.findById(parentId)
                    .orElseThrow(() -> new IllegalArgumentException("Bình luận gốc không tồn tại!"));
            // Giới hạn lồng tối đa 1 cấp trả lời như Facebook/Reels
            if (parent.getParent() != null) {
                parent = parent.getParent();
            }
            entity.setParent(parent);
        }

        ShortVideoCommentEntity saved = shortVideoCommentRepository.save(entity);
        ShortVideoCommentDTO dto = toCommentDTO(saved, false);
        long commentCount = shortVideoCommentRepository.countByShortVideoId(videoId);

        Map<String, Object> payload = new HashMap<>();
        payload.put("videoId", videoId);
        payload.put("commentCount", commentCount);
        payload.put("comment", dto);
        realtimeService.broadcast("comment", payload);
        return payload;
    }

    @Override
    @Transactional
    public Map<String, Object> editComment(long commentId, String username, boolean isAdmin, String content) {
        if (content == null || content.trim().isEmpty()) {
            throw new IllegalArgumentException("Nội dung bình luận không được để trống!");
        }
        if (content.trim().length() > 1000) {
            throw new IllegalArgumentException("Bình luận tối đa 1000 ký tự!");
        }
        ShortVideoCommentEntity entity = shortVideoCommentRepository.findById(commentId)
                .orElseThrow(() -> new IllegalArgumentException("Bình luận không tồn tại!"));
        if (!isAdmin && (entity.getUser() == null || !entity.getUser().getUserName().equals(username))) {
            throw new AccessDeniedException("Bạn chỉ được sửa bình luận của chính mình!");
        }
        entity.setContent(content.trim());
        entity.setEdited(true);
        ShortVideoCommentEntity saved = shortVideoCommentRepository.save(entity);

        ShortVideoCommentDTO dto = toCommentDTO(saved, false);
        Map<String, Object> payload = new HashMap<>();
        payload.put("videoId", saved.getShortVideo().getId());
        payload.put("comment", dto);
        realtimeService.broadcast("comment_updated", payload);
        return payload;
    }

    @Override
    @Transactional
    public Map<String, Object> deleteComment(long commentId, String username, boolean isAdmin) {
        ShortVideoCommentEntity entity = shortVideoCommentRepository.findById(commentId)
                .orElseThrow(() -> new IllegalArgumentException("Bình luận không tồn tại!"));
        if (!isAdmin && (entity.getUser() == null || !entity.getUser().getUserName().equals(username))) {
            throw new AccessDeniedException("Bạn chỉ được xóa bình luận của chính mình!");
        }
        Long videoId = entity.getShortVideo().getId();
        shortVideoCommentRepository.delete(entity);
        shortVideoCommentRepository.flush();

        long commentCount = shortVideoCommentRepository.countByShortVideoId(videoId);
        Map<String, Object> payload = new HashMap<>();
        payload.put("videoId", videoId);
        payload.put("commentId", commentId);
        payload.put("commentCount", commentCount);
        realtimeService.broadcast("comment_deleted", payload);
        return payload;
    }

    private Map<String, Object> buildStatsPayload(ShortVideoEntity video) {
        Map<String, Object> stats = new HashMap<>();
        stats.put("videoId", video.getId());
        stats.put("likeCount", video.getLikeCount() != null ? video.getLikeCount() : 0);
        stats.put("shareCount", video.getShareCount() != null ? video.getShareCount() : 0);
        stats.put("commentCount", shortVideoCommentRepository.countByShortVideoId(video.getId()));
        return stats;
    }

    private ShortVideoCommentDTO toCommentDTO(ShortVideoCommentEntity e, boolean includeReplies) {
        ShortVideoCommentDTO dto = new ShortVideoCommentDTO();
        dto.setId(e.getId());
        dto.setShortVideoId(e.getShortVideo().getId());
        dto.setParentId(e.getParent() != null ? e.getParent().getId() : null);
        dto.setContent(e.getContent());
        dto.setEdited(Boolean.TRUE.equals(e.getEdited()));
        if (e.getUser() != null) {
            dto.setUserName(e.getUser().getUserName());
            dto.setFullName(e.getUser().getFullName());
        }
        Date dt = e.getCreatedDate() != null ? e.getCreatedDate() : new Date();
        dto.setCreatedAt(new SimpleDateFormat("dd/MM/yyyy HH:mm").format(dt));
        if (includeReplies && e.getReplies() != null) {
            List<ShortVideoCommentDTO> replyList = new ArrayList<>();
            for (ShortVideoCommentEntity r : e.getReplies()) {
                replyList.add(toCommentDTO(r, false));
            }
            dto.setReplies(replyList);
        }
        return dto;
    }

    private List<ShortVideoDTO> toDTOList(List<ShortVideoEntity> entities) {
        List<ShortVideoDTO> list = new ArrayList<>();
        for (ShortVideoEntity e : entities) {
            list.add(toDTO(e));
        }
        return list;
    }

    private ShortVideoDTO toDTO(ShortVideoEntity entity) {
        ShortVideoDTO dto = new ShortVideoDTO();
        dto.setId(entity.getId());
        dto.setTitle(entity.getTitle());
        dto.setVideoUrl(entity.getVideoUrl());
        dto.setDescription(entity.getDescription());
        dto.setViewCount(entity.getViewCount());
        dto.setLikeCount(entity.getLikeCount() != null ? entity.getLikeCount() : 0);
        dto.setShareCount(entity.getShareCount() != null ? entity.getShareCount() : 0);
        dto.setStatus(entity.getStatus());
        if (entity.getCategory() != null) {
            dto.setCategoryCode(entity.getCategory().getCode());
            dto.setCategoryName(entity.getCategory().getName());
        }
        if (entity.getAuthor() != null) {
            dto.setAuthorName(entity.getAuthor().getFullName());
        }
        return dto;
    }
}
