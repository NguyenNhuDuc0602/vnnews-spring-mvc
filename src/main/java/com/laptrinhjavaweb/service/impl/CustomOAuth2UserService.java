package com.laptrinhjavaweb.service.impl;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.oauth2.client.userinfo.DefaultOAuth2UserService;
import org.springframework.security.oauth2.client.userinfo.OAuth2UserRequest;
import org.springframework.security.oauth2.core.OAuth2AuthenticationException;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.laptrinhjavaweb.dto.CustomOAuth2User;
import com.laptrinhjavaweb.entity.RoleEntity;
import com.laptrinhjavaweb.entity.UserEntity;
import com.laptrinhjavaweb.repository.RoleRepository;
import com.laptrinhjavaweb.repository.UserRepository;

@Service
public class CustomOAuth2UserService extends DefaultOAuth2UserService {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private RoleRepository roleRepository;

    @Override
    @Transactional
    public OAuth2User loadUser(OAuth2UserRequest userRequest) throws OAuth2AuthenticationException {
        OAuth2User oauth2User = super.loadUser(userRequest);
        String email = oauth2User.getAttribute("email");
        String name = oauth2User.getAttribute("name");
        String picture = oauth2User.getAttribute("picture");

        if (email == null || email.trim().isEmpty()) {
            throw new OAuth2AuthenticationException(new OAuth2Error("invalid_user_info"), "Không lấy được email từ Google!");
        }

        UserEntity user = userRepository.findOneByEmail(email);
        if (user == null) {
            user = userRepository.findOneByUserNameAndStatus(email, 1);
        }

        if (user == null) {
            RoleEntity userRole = roleRepository.findOneByCode("USER");
            user = new UserEntity();
            user.setUserName(email);
            user.setEmail(email);
            user.setFullName(name != null ? name : email);
            user.setAvatar(picture);
            user.setPassword(new BCryptPasswordEncoder().encode(UUID.randomUUID().toString()));
            user.setStatus(1);
            user.setRole(userRole);
            user = userRepository.save(user);
        } else if (user.getStatus() == null || user.getStatus() != 1) {
            throw new OAuth2AuthenticationException(new OAuth2Error("account_locked"), "Tài khoản đã bị khóa!");
        }

        List<GrantedAuthority> authorities = new ArrayList<>();
        if (user.getRole() != null) {
            authorities.add(new SimpleGrantedAuthority("ROLE_" + user.getRole().getCode()));
        }
        return new CustomOAuth2User(
                user.getUserName(),
                user.getPassword(),
                authorities,
                user.getFullName(),
                oauth2User.getAttributes()
        );
    }
}
