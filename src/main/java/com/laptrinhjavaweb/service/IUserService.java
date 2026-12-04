package com.laptrinhjavaweb.service;

import java.util.List;

import com.laptrinhjavaweb.dto.UserDTO;

public interface IUserService {
    void register(UserDTO userDTO);
    String createByAdmin(UserDTO userDTO, String baseUrl);
    boolean isValidResetToken(String token);
    void resetPasswordByToken(String token, String newPassword, String confirmPassword);
    List<UserDTO> findAll();
    void updateStatusAndRole(Long id, Integer status, String roleCode, String currentUsername);
    UserDTO findByUserName(String userName);
    UserDTO updateProfile(String userName, UserDTO dto);
    void changePassword(String userName, String oldPassword, String newPassword, String confirmPassword);
    void updateAvatar(String userName, String avatarUrl);
}
