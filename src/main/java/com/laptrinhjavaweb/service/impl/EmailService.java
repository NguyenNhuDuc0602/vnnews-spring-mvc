package com.laptrinhjavaweb.service.impl;

import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;

import org.springframework.mail.javamail.JavaMailSenderImpl;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

import jakarta.annotation.PostConstruct;
import jakarta.mail.internet.MimeMessage;

@Service
public class EmailService {

    private String host;
    private int port = 587;
    private String username;
    private String password;

    @PostConstruct
    public void init() {
        try (InputStream is = getClass().getClassLoader().getResourceAsStream("mail.properties")) {
            if (is != null) {
                Properties props = new Properties();
                props.load(is);
                this.host = trimOrEmpty(props.getProperty("mail.host"));
                String portStr = trimOrEmpty(props.getProperty("mail.port"));
                if (!portStr.isEmpty()) {
                    this.port = Integer.parseInt(portStr);
                }
                this.username = trimOrEmpty(props.getProperty("mail.username"));
                this.password = trimOrEmpty(props.getProperty("mail.password"));
            }
        } catch (IOException | NumberFormatException ignored) {
        }
    }

    public boolean isConfigured() {
        return !host.isEmpty()
                && !username.isEmpty()
                && !password.isEmpty()
                && !"YOUR_GMAIL@gmail.com".equals(username)
                && !"YOUR_GMAIL_APP_PASSWORD".equals(password);
    }

    public boolean sendSetPasswordEmail(String toEmail, String fullName, String userName, String setPasswordUrl) {
        if (!isConfigured()) {
            return false;
        }
        try {
            JavaMailSenderImpl mailSender = new JavaMailSenderImpl();
            mailSender.setHost(host);
            mailSender.setPort(port);
            mailSender.setUsername(username);
            mailSender.setPassword(password);
            mailSender.setDefaultEncoding("UTF-8");

            Properties props = mailSender.getJavaMailProperties();
            props.put("mail.transport.protocol", "smtp");
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.starttls.enable", "true");

            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");
            helper.setFrom(username);
            helper.setTo(toEmail);
            helper.setSubject("[VNNews] Kích hoạt tài khoản và đặt mật khẩu");

            String html = "<div style='font-family:Arial,sans-serif;max-width:560px;margin:auto;padding:20px;border:1px solid #eee;border-radius:8px;'>"
                    + "<h2 style='color:#9f224e;margin-top:0;'>Xin chào " + escapeHtml(fullName) + ",</h2>"
                    + "<p>Quản trị viên đã tạo tài khoản cho bạn trên hệ thống <strong>VNNews</strong>.</p>"
                    + "<p>Tên đăng nhập: <strong>" + escapeHtml(userName) + "</strong></p>"
                    + "<p>Vì lý do bảo mật, vui lòng bấm vào nút bên dưới để tự thiết lập mật khẩu của bạn (link có hiệu lực trong 24 giờ):</p>"
                    + "<p style='margin:24px 0;text-align:center;'>"
                    + "<a href='" + setPasswordUrl + "' style='background:#9f224e;color:#fff;padding:12px 24px;text-decoration:none;border-radius:6px;font-weight:bold;'>Đặt mật khẩu ngay</a>"
                    + "</p>"
                    + "<p style='font-size:12px;color:#666;'>Nếu nút không hoạt động, copy link sau vào trình duyệt:<br/>" + setPasswordUrl + "</p>"
                    + "</div>";
            helper.setText(html, true);
            mailSender.send(message);
            return true;
        } catch (Exception e) {
            throw new IllegalStateException("Không thể gửi email đến " + toEmail + ": " + e.getMessage(), e);
        }
    }

    private String escapeHtml(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }

    private String trimOrEmpty(String s) {
        return s != null ? s.trim() : "";
    }
}
