package com.laptrinhjavaweb.service;

import java.util.List;
import java.util.Map;

import com.laptrinhjavaweb.dto.ShortVideoCommentDTO;
import com.laptrinhjavaweb.dto.ShortVideoDTO;

public interface IShortVideoService {
    int STATUS_DRAFT = 0;
    int STATUS_PENDING = 1;
    int STATUS_PUBLISHED = 2;
    int STATUS_HIDDEN = 3;

    List<ShortVideoDTO> findPublished(String categoryCode, String keyword, String currentUsername);
    List<ShortVideoDTO> findAllForAdmin(String username, boolean isAdmin);
    ShortVideoDTO findByIdForAdmin(long id, String username, boolean isAdmin);
    ShortVideoDTO save(ShortVideoDTO dto, String username, boolean isAdmin);
    ShortVideoDTO updateStatus(long id, int targetStatus, String username, boolean isAdmin);
    void delete(long[] ids, String username, boolean isAdmin);

    Map<String, Object> toggleLike(long videoId, String username);
    Map<String, Object> incrementShare(long videoId);
    List<ShortVideoCommentDTO> getComments(long videoId);
    Map<String, Object> addComment(long videoId, String username, String content, Long parentId);
    Map<String, Object> editComment(long commentId, String username, boolean isAdmin, String content);
    Map<String, Object> deleteComment(long commentId, String username, boolean isAdmin);
}
