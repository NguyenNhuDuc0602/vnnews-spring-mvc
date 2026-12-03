package com.laptrinhjavaweb.dto;

import java.util.Collection;
import java.util.Map;

import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.oauth2.core.user.OAuth2User;

public class CustomOAuth2User extends MyUser implements OAuth2User {

    private final Map<String, Object> attributes;

    public CustomOAuth2User(String username, String password,
                            Collection<? extends GrantedAuthority> authorities,
                            String fullName,
                            Map<String, Object> attributes) {
        super(username, password, true, true, true, true, authorities);
        setFullName(fullName);
        this.attributes = attributes;
    }

    @Override
    public Map<String, Object> getAttributes() {
        return attributes;
    }

    @Override
    public String getName() {
        return getUsername();
    }
}
