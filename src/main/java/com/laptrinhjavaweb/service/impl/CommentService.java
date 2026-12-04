package com.laptrinhjavaweb.service.impl;

import java.util.ArrayList;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.laptrinhjavaweb.dto.CommentDTO;
import com.laptrinhjavaweb.entity.CommentEntity;
import com.laptrinhjavaweb.entity.NewEntity;
import com.laptrinhjavaweb.entity.UserEntity;
import com.laptrinhjavaweb.repository.CommentRepository;
import com.laptrinhjavaweb.repository.NewRepository;
import com.laptrinhjavaweb.repository.UserRepository;
import com.laptrinhjavaweb.service.ICommentService;

@Service
public class CommentService implements ICommentService {

    private static final int ACTIVE_STATUS = 1;

    @Autowired
    private CommentRepository commentRepository;

    @Autowired
    private NewRepository newRepository;

    @Autowired
    private UserRepository userRepository;

    @Override
    @Transactional(readOnly = true)
    public List<CommentDTO> findByNewsId(Long newsId) {
        List<CommentEntity> roots = commentRepository
                .findByNewsIdAndStatusAndParentIsNullOrderByCreatedDateDesc(newsId, ACTIVE_STATUS);
        List<CommentDTO> results = new ArrayList<>();
        for (CommentEntity root : roots) {
            CommentDTO dto = toDTO(root);
            List<CommentEntity> replyEntities = commentRepository
                    .findByParentIdAndStatusOrderByCreatedDateAsc(root.getId(), ACTIVE_STATUS);
            List<CommentDTO> replyDTOs = new ArrayList<>();
            for (CommentEntity reply : replyEntities) {
                replyDTOs.add(toDTO(reply));
            }
            dto.setReplies(replyDTOs);
            results.add(dto);
        }
        return results;
    }

    @Override
    @Transactional(readOnly = true)
    public List<CommentDTO> findAllForAdmin() {
        List<CommentDTO> results = new ArrayList<>();
        for (CommentEntity entity : commentRepository.findAllByOrderByIdDesc()) {
            results.add(toDTO(entity));
        }
        return results;
    }

    @Override
    @Transactional(readOnly = true)
    public List<CommentDTO> findByUserName(String userName) {
        List<CommentDTO> results = new ArrayList<>();
        for (CommentEntity entity : commentRepository.findByUserUserNameOrderByCreatedDateDesc(userName)) {
            results.add(toDTO(entity));
        }
        return results;
    }

    @Override
    @Transactional
    public void updateStatus(Long id, Integer status) {
        if (status == null || (status != 0 && status != 1)) {
            throw new IllegalArgumentException("Trạng thái bình luận không hợp lệ!");
        }
        CommentEntity entity = commentRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Bình luận không tồn tại!"));
        entity.setStatus(status);
        commentRepository.save(entity);
    }

    @Override
    @Transactional
    public CommentDTO save(CommentDTO dto, String username) {
        if (dto.getNewsId() == null) {
            throw new IllegalArgumentException("Thiếu mã bài viết!");
        }
        if (dto.getContent() == null || dto.getContent().trim().isEmpty()) {
            throw new IllegalArgumentException("Nội dung bình luận không được để trống!");
        }
        if (dto.getContent().trim().length() > 1000) {
            throw new IllegalArgumentException("Bình luận tối đa 1000 ký tự!");
        }
        UserEntity user = userRepository.findOneByUserNameAndStatus(username, ACTIVE_STATUS);
        if (user == null) {
            throw new IllegalStateException("Tài khoản không hợp lệ!");
        }
        NewEntity news = newRepository.findById(dto.getNewsId())
                .orElseThrow(() -> new IllegalArgumentException("Bài viết không tồn tại!"));

        CommentEntity entity = new CommentEntity();
        entity.setContent(dto.getContent().trim());
        entity.setStatus(ACTIVE_STATUS);
        entity.setUser(user);
        entity.setNews(news);

        if (dto.getParentId() != null) {
            CommentEntity parent = commentRepository.findById(dto.getParentId()).orElse(null);
            entity.setParent(parent);
        }

        return toDTO(commentRepository.save(entity));
    }

    @Override
    @Transactional
    public CommentDTO update(CommentDTO dto, String username) {
        if (dto.getId() == null || dto.getContent() == null || dto.getContent().trim().isEmpty()) {
            throw new IllegalArgumentException("Dữ liệu cập nhật không hợp lệ!");
        }
        CommentEntity entity = commentRepository.findById(dto.getId())
                .orElseThrow(() -> new IllegalArgumentException("Bình luận không tồn tại!"));
        if (entity.getUser() == null || !entity.getUser().getUserName().equals(username)) {
            throw new AccessDeniedException("Bạn không có quyền sửa bình luận này!");
        }
        entity.setContent(dto.getContent().trim());
        return toDTO(commentRepository.save(entity));
    }

    @Override
    @Transactional
    public void delete(Long id, String username, boolean isAdmin) {
        CommentEntity entity = commentRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Bình luận không tồn tại!"));
        boolean isOwner = entity.getUser() != null && entity.getUser().getUserName().equals(username);
        if (!isAdmin && !isOwner) {
            throw new AccessDeniedException("Bạn không có quyền xóa bình luận này!");
        }
        if (entity.getReplies() != null && !entity.getReplies().isEmpty()) {
            commentRepository.deleteAll(entity.getReplies());
        }
        commentRepository.delete(entity);
    }

    private CommentDTO toDTO(CommentEntity entity) {
        CommentDTO dto = new CommentDTO();
        dto.setId(entity.getId());
        dto.setContent(entity.getContent());
        dto.setStatus(entity.getStatus());
        dto.setCreatedDate(entity.getCreatedDate());
        dto.setModifiedDate(entity.getModifiedDate());
        if (entity.getCreatedDate() != null && entity.getModifiedDate() != null) {
            dto.setEdited(entity.getModifiedDate().getTime() - entity.getCreatedDate().getTime() > 1000);
        }
        if (entity.getNews() != null) {
            dto.setNewsId(entity.getNews().getId());
            dto.setNewsTitle(entity.getNews().getTitle());
            dto.setNewsSlug(entity.getNews().getSlug());
        }
        if (entity.getParent() != null) {
            dto.setParentId(entity.getParent().getId());
        }
        if (entity.getUser() != null) {
            dto.setUserId(entity.getUser().getId());
            dto.setUserName(entity.getUser().getUserName());
            dto.setFullName(entity.getUser().getFullName());
        }
        return dto;
    }
}
