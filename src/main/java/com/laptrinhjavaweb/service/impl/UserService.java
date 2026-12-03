package com.laptrinhjavaweb.service.impl;

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.laptrinhjavaweb.dto.MyUser;
import com.laptrinhjavaweb.dto.UserDTO;
import com.laptrinhjavaweb.entity.RoleEntity;
import com.laptrinhjavaweb.entity.UserEntity;
import com.laptrinhjavaweb.repository.RoleRepository;
import com.laptrinhjavaweb.repository.UserRepository;
import com.laptrinhjavaweb.service.IUserService;

@Service
public class UserService implements IUserService {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private RoleRepository roleRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Override
    @Transactional
    public void register(UserDTO dto) {
        if (dto.getUserName() == null || dto.getUserName().trim().length() < 3) {
            throw new IllegalArgumentException("Tên đăng nhập phải có ít nhất 3 ký tự!");
        }
        String username = dto.getUserName().trim();
        if (username.contains(" ")) {
            throw new IllegalArgumentException("Tên đăng nhập không được chứa khoảng trắng!");
        }
        if (dto.getFullName() == null || dto.getFullName().trim().isEmpty()) {
            throw new IllegalArgumentException("Họ và tên không được để trống!");
        }
        if (userRepository.existsByUserName(username)) {
            throw new IllegalArgumentException("Tên đăng nhập đã tồn tại!");
        }
        if (dto.getEmail() != null && !dto.getEmail().trim().isEmpty()
                && userRepository.existsByEmail(dto.getEmail().trim())) {
            throw new IllegalArgumentException("Email đã được sử dụng!");
        }
        if (dto.getPassword() == null || dto.getPassword().length() < 6) {
            throw new IllegalArgumentException("Mật khẩu phải có ít nhất 6 ký tự!");
        }
        if (!dto.getPassword().equals(dto.getConfirmPassword())) {
            throw new IllegalArgumentException("Mật khẩu xác nhận không khớp!");
        }

        RoleEntity userRole = roleRepository.findOneByCode("USER");
        if (userRole == null) {
            throw new IllegalStateException("Chưa có role USER trong hệ thống!");
        }

        UserEntity entity = new UserEntity();
        entity.setUserName(username);
        entity.setPassword(passwordEncoder.encode(dto.getPassword()));
        entity.setFullName(dto.getFullName() != null && !dto.getFullName().trim().isEmpty()
                ? dto.getFullName().trim() : username);
        entity.setEmail(dto.getEmail() != null ? dto.getEmail().trim() : null);
        entity.setStatus(1);
        entity.setRole(userRole);
        userRepository.save(entity);
    }

    @Override
    @Transactional(readOnly = true)
    public List<UserDTO> findAll() {
        List<UserDTO> results = new ArrayList<>();
        for (UserEntity entity : userRepository.findAll()) {
            UserDTO dto = new UserDTO();
            dto.setId(entity.getId());
            dto.setUserName(entity.getUserName());
            dto.setFullName(entity.getFullName());
            dto.setEmail(entity.getEmail());
            dto.setStatus(entity.getStatus());
            if (entity.getRole() != null) {
                dto.setRoleCode(entity.getRole().getCode());
            }
            results.add(dto);
        }
        return results;
    }

    @Override
    @Transactional
    public void updateStatusAndRole(Long id, Integer status, String roleCode, String currentUsername) {
        UserEntity entity = userRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Tài khoản không tồn tại!"));
        if (entity.getUserName().equals(currentUsername) && status != null && status == 0) {
            throw new IllegalArgumentException("Không thể tự khóa tài khoản đang đăng nhập!");
        }
        if (status != null) {
            entity.setStatus(status);
        }
        if (roleCode != null && !roleCode.trim().isEmpty()) {
            RoleEntity role = roleRepository.findOneByCode(roleCode.trim());
            if (role != null) {
                entity.setRole(role);
            }
        }
        userRepository.save(entity);
    }

    @Override
    @Transactional(readOnly = true)
    public UserDTO findByUserName(String userName) {
        UserEntity entity = userRepository.findOneByUserNameAndStatus(userName, 1);
        if (entity == null) {
            return null;
        }
        UserDTO dto = new UserDTO();
        dto.setId(entity.getId());
        dto.setUserName(entity.getUserName());
        dto.setFullName(entity.getFullName());
        dto.setEmail(entity.getEmail());
        dto.setAvatar(entity.getAvatar());
        dto.setStatus(entity.getStatus());
        if (entity.getCreatedDate() != null) {
            dto.setCreatedDate(new Timestamp(entity.getCreatedDate().getTime()));
        }
        if (entity.getRole() != null) {
            dto.setRoleCode(entity.getRole().getCode());
        }
        return dto;
    }

    @Override
    @Transactional
    public UserDTO updateProfile(String userName, UserDTO dto) {
        UserEntity entity = userRepository.findOneByUserNameAndStatus(userName, 1);
        if (entity == null) {
            throw new IllegalArgumentException("Tài khoản không tồn tại!");
        }
        if (dto.getFullName() != null && !dto.getFullName().trim().isEmpty()) {
            entity.setFullName(dto.getFullName().trim());
        }
        if (dto.getEmail() != null) {
            String newEmail = dto.getEmail().trim();
            if (!newEmail.isEmpty() && !newEmail.equalsIgnoreCase(entity.getEmail())
                    && userRepository.existsByEmail(newEmail)) {
                throw new IllegalArgumentException("Email này đã được tài khoản khác sử dụng!");
            }
            entity.setEmail(newEmail.isEmpty() ? null : newEmail);
        }
        UserEntity saved = userRepository.save(entity);

        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof MyUser myUser) {
            myUser.setFullName(saved.getFullName());
        }
        return findByUserName(userName);
    }

    @Override
    @Transactional
    public void changePassword(String userName, String oldPassword, String newPassword, String confirmPassword) {
        UserEntity entity = userRepository.findOneByUserNameAndStatus(userName, 1);
        if (entity == null) {
            throw new IllegalArgumentException("Tài khoản không tồn tại!");
        }
        if (oldPassword == null || !passwordEncoder.matches(oldPassword, entity.getPassword())) {
            throw new IllegalArgumentException("Mật khẩu hiện tại không đúng!");
        }
        if (newPassword == null || newPassword.length() < 6) {
            throw new IllegalArgumentException("Mật khẩu mới phải có ít nhất 6 ký tự!");
        }
        if (!newPassword.equals(confirmPassword)) {
            throw new IllegalArgumentException("Mật khẩu xác nhận không khớp!");
        }
        entity.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(entity);
    }

    @Override
    @Transactional
    public void updateAvatar(String userName, String avatarUrl) {
        UserEntity entity = userRepository.findOneByUserNameAndStatus(userName, 1);
        if (entity == null) {
            throw new IllegalArgumentException("Tài khoản không tồn tại!");
        }
        entity.setAvatar(avatarUrl);
        userRepository.save(entity);
    }
}
