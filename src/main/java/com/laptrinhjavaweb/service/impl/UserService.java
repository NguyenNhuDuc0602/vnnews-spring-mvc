package com.laptrinhjavaweb.service.impl;

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.UUID;
import java.util.regex.Pattern;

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

    private static final Pattern EMAIL_PATTERN =
            Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private RoleRepository roleRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private EmailService emailService;

    @Override
    @Transactional
    public void register(UserDTO dto) {
        if (dto.getPassword() == null || dto.getPassword().length() < 6) {
            throw new IllegalArgumentException("Mật khẩu phải có ít nhất 6 ký tự!");
        }
        if (!dto.getPassword().equals(dto.getConfirmPassword())) {
            throw new IllegalArgumentException("Mật khẩu xác nhận không khớp!");
        }
        validateAndSaveUser(dto, "USER", 1, dto.getPassword(), false);
    }

    @Override
    @Transactional
    public String createByAdmin(UserDTO dto, String baseUrl) {
        if (dto.getEmail() == null || dto.getEmail().trim().isEmpty()) {
            throw new IllegalArgumentException("Email là bắt buộc để gửi link đặt mật khẩu!");
        }
        String roleCode = (dto.getRoleCode() != null && !dto.getRoleCode().trim().isEmpty())
                ? dto.getRoleCode().trim()
                : "USER";
        int status = (dto.getStatus() != null && (dto.getStatus() == 0 || dto.getStatus() == 1))
                ? dto.getStatus()
                : 1;
        String randomPassword = UUID.randomUUID().toString();
        UserEntity saved = validateAndSaveUser(dto, roleCode, status, randomPassword, true);

        String setPasswordUrl = baseUrl + "/dat-mat-khau?token=" + saved.getResetToken();
        boolean sent = emailService.sendSetPasswordEmail(
                saved.getEmail(), saved.getFullName(), saved.getUserName(), setPasswordUrl);
        if (sent) {
            return "Đã tạo tài khoản và gửi email đặt mật khẩu tới " + saved.getEmail() + "!";
        }
        return "Đã tạo tài khoản! (Chưa cấu hình mail.properties) Link đặt mật khẩu: " + setPasswordUrl;
    }

    @Override
    @Transactional(readOnly = true)
    public boolean isValidResetToken(String token) {
        if (token == null || token.trim().isEmpty()) {
            return false;
        }
        UserEntity entity = userRepository.findOneByResetToken(token.trim());
        return entity != null
                && entity.getResetTokenExpiry() != null
                && entity.getResetTokenExpiry().after(new Date());
    }

    @Override
    @Transactional
    public void resetPasswordByToken(String token, String newPassword, String confirmPassword) {
        if (token == null || token.trim().isEmpty()) {
            throw new IllegalArgumentException("Link đặt mật khẩu không hợp lệ!");
        }
        UserEntity entity = userRepository.findOneByResetToken(token.trim());
        if (entity == null || entity.getResetTokenExpiry() == null
                || !entity.getResetTokenExpiry().after(new Date())) {
            throw new IllegalArgumentException("Link đặt mật khẩu không hợp lệ hoặc đã hết hạn!");
        }
        if (newPassword == null || newPassword.length() < 6) {
            throw new IllegalArgumentException("Mật khẩu mới phải có ít nhất 6 ký tự!");
        }
        if (!newPassword.equals(confirmPassword)) {
            throw new IllegalArgumentException("Mật khẩu xác nhận không khớp!");
        }
        entity.setPassword(passwordEncoder.encode(newPassword));
        entity.setResetToken(null);
        entity.setResetTokenExpiry(null);
        userRepository.save(entity);
    }

    private UserEntity validateAndSaveUser(UserDTO dto, String roleCode, int status,
                                           String rawPassword, boolean generateResetToken) {
        if (dto.getUserName() == null || dto.getUserName().trim().length() < 3) {
            throw new IllegalArgumentException("Tên đăng nhập phải có ít nhất 3 ký tự!");
        }
        String username = dto.getUserName().trim();
        if (username.length() > 50) {
            throw new IllegalArgumentException("Tên đăng nhập tối đa 50 ký tự!");
        }
        if (username.contains(" ")) {
            throw new IllegalArgumentException("Tên đăng nhập không được chứa khoảng trắng!");
        }
        if (dto.getFullName() == null || dto.getFullName().trim().isEmpty()) {
            throw new IllegalArgumentException("Họ và tên không được để trống!");
        }
        if (dto.getFullName().trim().length() > 100) {
            throw new IllegalArgumentException("Họ và tên tối đa 100 ký tự!");
        }
        if (userRepository.existsByUserName(username)) {
            throw new IllegalArgumentException("Tên đăng nhập đã tồn tại!");
        }
        if (dto.getEmail() != null && !dto.getEmail().trim().isEmpty()) {
            String email = dto.getEmail().trim();
            if (email.length() > 150 || !EMAIL_PATTERN.matcher(email).matches()) {
                throw new IllegalArgumentException("Email không đúng định dạng!");
            }
            if (userRepository.existsByEmail(email)) {
                throw new IllegalArgumentException("Email đã được sử dụng!");
            }
        }

        RoleEntity role = roleRepository.findOneByCode(roleCode);
        if (role == null) {
            throw new IllegalStateException("Chưa có role " + roleCode + " trong hệ thống!");
        }

        UserEntity entity = new UserEntity();
        entity.setUserName(username);
        entity.setPassword(passwordEncoder.encode(rawPassword));
        entity.setFullName(dto.getFullName().trim());
        entity.setEmail(dto.getEmail() != null && !dto.getEmail().trim().isEmpty() ? dto.getEmail().trim() : null);
        entity.setStatus(status);
        entity.setRole(role);
        if (generateResetToken) {
            entity.setResetToken(UUID.randomUUID().toString());
            entity.setResetTokenExpiry(new Date(System.currentTimeMillis() + 24L * 60 * 60 * 1000));
        }
        return userRepository.save(entity);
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
            if (status != 0 && status != 1) {
                throw new IllegalArgumentException("Trạng thái tài khoản không hợp lệ!");
            }
            entity.setStatus(status);
        }
        if (roleCode != null && !roleCode.trim().isEmpty()) {
            RoleEntity role = roleRepository.findOneByCode(roleCode.trim());
            if (role == null) {
                throw new IllegalArgumentException("Quyền không tồn tại!");
            }
            entity.setRole(role);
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
        if (dto.getFullName() != null) {
            String fullName = dto.getFullName().trim();
            if (fullName.isEmpty()) {
                throw new IllegalArgumentException("Họ và tên không được để trống!");
            }
            if (fullName.length() > 100) {
                throw new IllegalArgumentException("Họ và tên tối đa 100 ký tự!");
            }
            entity.setFullName(fullName);
        }
        if (dto.getEmail() != null) {
            String newEmail = dto.getEmail().trim();
            if (!newEmail.isEmpty()) {
                if (newEmail.length() > 150 || !EMAIL_PATTERN.matcher(newEmail).matches()) {
                    throw new IllegalArgumentException("Email không đúng định dạng!");
                }
                if (!newEmail.equalsIgnoreCase(entity.getEmail()) && userRepository.existsByEmail(newEmail)) {
                    throw new IllegalArgumentException("Email này đã được tài khoản khác sử dụng!");
                }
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
