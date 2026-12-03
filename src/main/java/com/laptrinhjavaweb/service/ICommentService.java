package com.laptrinhjavaweb.service;

import java.util.List;

import com.laptrinhjavaweb.dto.CommentDTO;

public interface ICommentService {
    List<CommentDTO> findByNewsId(Long newsId);
    List<CommentDTO> findAllForAdmin();
    List<CommentDTO> findByUserName(String userName);
    CommentDTO save(CommentDTO dto, String username);
    CommentDTO update(CommentDTO dto, String username);
    void updateStatus(Long id, Integer status);
    void delete(Long id, String username, boolean isAdmin);
}
