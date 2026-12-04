package com.laptrinhjavaweb.config;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.PropertySource;
import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.config.annotation.authentication.builders.AuthenticationManagerBuilder;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.oauth2.client.CommonOAuth2Provider;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.client.InMemoryOAuth2AuthorizedClientService;
import org.springframework.security.oauth2.client.OAuth2AuthorizedClientService;
import org.springframework.security.oauth2.client.registration.ClientRegistration;
import org.springframework.security.oauth2.client.registration.ClientRegistrationRepository;
import org.springframework.security.oauth2.client.registration.InMemoryClientRegistrationRepository;
import org.springframework.security.oauth2.client.userinfo.OAuth2UserRequest;
import org.springframework.security.oauth2.client.userinfo.OAuth2UserService;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.util.matcher.AntPathRequestMatcher;

import com.laptrinhjavaweb.security.CustomSuccessHandler;

@Configuration
@EnableWebSecurity
@PropertySource("classpath:oauth.properties")
public class SecurityConfig {

    @Value("${google.client.id}")
    private String googleClientId;

    @Value("${google.client.secret}")
    private String googleClientSecret;

    @Autowired
    private UserDetailsService customUserDetailsService;

    @Autowired
    private OAuth2UserService<OAuth2UserRequest, OAuth2User> customOAuth2UserService;

    @Autowired
    private CustomSuccessHandler customSuccessHandler;

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public ClientRegistrationRepository clientRegistrationRepository() {
        ClientRegistration google = CommonOAuth2Provider.GOOGLE.getBuilder("google")
                .clientId(googleClientId)
                .clientSecret(googleClientSecret)
                .scope("profile", "email")
                .build();
        return new InMemoryClientRegistrationRepository(google);
    }

    @Bean
    public OAuth2AuthorizedClientService authorizedClientService(ClientRegistrationRepository clientRegistrationRepository) {
        return new InMemoryOAuth2AuthorizedClientService(clientRegistrationRepository);
    }

    @Bean
    public AuthenticationManager authenticationManager(HttpSecurity http) throws Exception {
        AuthenticationManagerBuilder authBuilder = http.getSharedObject(AuthenticationManagerBuilder.class);
        authBuilder.userDetailsService(customUserDetailsService).passwordEncoder(passwordEncoder());
        return authBuilder.build();
    }

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            .csrf(csrf -> csrf.disable())
            .authorizeHttpRequests(auth -> auth
                .requestMatchers(
                    AntPathRequestMatcher.antMatcher("/quan-tri/trang-chu"),
                    AntPathRequestMatcher.antMatcher("/quan-tri/bai-viet/**"),
                    AntPathRequestMatcher.antMatcher("/quan-tri/vnews-go/**"),
                    AntPathRequestMatcher.antMatcher("/api/new/**"),
                    AntPathRequestMatcher.antMatcher("/api/short-video/**"),
                    AntPathRequestMatcher.antMatcher("/api/upload/**")
                ).hasAnyRole("ADMIN", "EDITOR")
                .requestMatchers(
                    AntPathRequestMatcher.antMatcher("/quan-tri/**"),
                    AntPathRequestMatcher.antMatcher("/api/category/**"),
                    AntPathRequestMatcher.antMatcher("/api/user/**"),
                    AntPathRequestMatcher.antMatcher("/api/comment/status")
                ).hasRole("ADMIN")
                .requestMatchers(
                    AntPathRequestMatcher.antMatcher("/tai-khoan/**"),
                    AntPathRequestMatcher.antMatcher("/api/profile/**"),
                    AntPathRequestMatcher.antMatcher(HttpMethod.POST, "/api/comment/**"),
                    AntPathRequestMatcher.antMatcher(HttpMethod.PUT, "/api/comment/**"),
                    AntPathRequestMatcher.antMatcher(HttpMethod.DELETE, "/api/comment/**"),
                    AntPathRequestMatcher.antMatcher(HttpMethod.POST, "/api/vnews-go/*/like"),
                    AntPathRequestMatcher.antMatcher(HttpMethod.POST, "/api/vnews-go/*/comments"),
                    AntPathRequestMatcher.antMatcher(HttpMethod.PUT, "/api/vnews-go/comments/*"),
                    AntPathRequestMatcher.antMatcher(HttpMethod.DELETE, "/api/vnews-go/comments/*")
                ).authenticated()
                .anyRequest().permitAll()
            )
            .formLogin(form -> form
                .loginPage("/dang-nhap")
                .loginProcessingUrl("/j_spring_security_check")
                .usernameParameter("j_username")
                .passwordParameter("j_password")
                .successHandler(customSuccessHandler)
                .failureUrl("/dang-nhap?incorrectAccount")
                .permitAll()
            )
            .oauth2Login(oauth2 -> oauth2
                .loginPage("/dang-nhap")
                .userInfoEndpoint(userInfo -> userInfo
                    .userService(customOAuth2UserService)
                )
                .successHandler(customSuccessHandler)
                .failureHandler((request, response, exception) -> {
                    System.err.println("OAuth2 Login failed: " + exception.getMessage());
                    exception.printStackTrace();
                    response.sendRedirect(request.getContextPath() + "/dang-nhap?oauthError");
                })
            )
            .logout(logout -> logout
                .logoutRequestMatcher(AntPathRequestMatcher.antMatcher("/thoat"))
                .logoutSuccessUrl("/trang-chu")
                .deleteCookies("JSESSIONID")
                .permitAll()
            )
            .exceptionHandling(ex -> ex
                .accessDeniedPage("/accessDenied")
            );

        return http.build();
    }
}
