package com.laptrinhjavaweb.service.impl;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Duration;
import java.util.Properties;
import java.util.UUID;

import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import jakarta.annotation.PostConstruct;

@Service
public class CloudinaryService {

    private String cloudName;
    private String apiKey;
    private String apiSecret;

    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(15))
            .build();
    private final ObjectMapper objectMapper = new ObjectMapper();

    @PostConstruct
    public void init() {
        try (InputStream is = getClass().getClassLoader().getResourceAsStream("cloudinary.properties")) {
            if (is != null) {
                Properties props = new Properties();
                props.load(is);
                this.cloudName = trimOrEmpty(props.getProperty("cloudinary.cloud_name"));
                this.apiKey = trimOrEmpty(props.getProperty("cloudinary.api_key"));
                this.apiSecret = trimOrEmpty(props.getProperty("cloudinary.api_secret"));
            }
        } catch (IOException ignored) {
        }
    }

    public boolean isConfigured() {
        return !cloudName.isEmpty()
                && !apiKey.isEmpty()
                && !apiSecret.isEmpty()
                && !"YOUR_API_SECRET".equals(apiSecret);
    }

    public String upload(MultipartFile file, String resourceType, String folder) throws IOException {
        if (!isConfigured()) {
            throw new IllegalStateException("Chưa cấu hình cloudinary.api_secret trong cloudinary.properties!");
        }

        long timestamp = System.currentTimeMillis() / 1000L;
        String stringToSign = "folder=" + folder + "&timestamp=" + timestamp + apiSecret;
        String signature = sha1Hex(stringToSign);

        String boundary = "----VNNewsBoundary" + UUID.randomUUID().toString().replace("-", "");
        byte[] body = buildMultipartBody(boundary, file, folder, timestamp, signature);

        String url = "https://api.cloudinary.com/v1_1/" + cloudName + "/" + resourceType + "/upload";
        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create(url))
                .timeout(Duration.ofMinutes(2))
                .header("Content-Type", "multipart/form-data; boundary=" + boundary)
                .POST(HttpRequest.BodyPublishers.ofByteArray(body))
                .build();

        try {
            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            JsonNode json = objectMapper.readTree(response.body());
            if (response.statusCode() >= 200 && response.statusCode() < 300 && json.has("secure_url")) {
                return json.get("secure_url").asText();
            }
            String errMsg = json.path("error").path("message").asText("HTTP " + response.statusCode());
            throw new IOException("Cloudinary upload failed: " + errMsg);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new IOException("Upload bị gián đoạn!", e);
        }
    }

    private byte[] buildMultipartBody(String boundary, MultipartFile file, String folder,
                                      long timestamp, String signature) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        writeFormField(out, boundary, "api_key", apiKey);
        writeFormField(out, boundary, "timestamp", String.valueOf(timestamp));
        writeFormField(out, boundary, "folder", folder);
        writeFormField(out, boundary, "signature", signature);

        String filename = file.getOriginalFilename() != null ? file.getOriginalFilename() : "upload.bin";
        String contentType = file.getContentType() != null ? file.getContentType() : "application/octet-stream";
        String header = "--" + boundary + "\r\n"
                + "Content-Disposition: form-data; name=\"file\"; filename=\"" + filename + "\"\r\n"
                + "Content-Type: " + contentType + "\r\n\r\n";
        out.write(header.getBytes(StandardCharsets.UTF_8));
        out.write(file.getBytes());
        out.write(("\r\n--" + boundary + "--\r\n").getBytes(StandardCharsets.UTF_8));
        return out.toByteArray();
    }

    private void writeFormField(ByteArrayOutputStream out, String boundary, String name, String value) throws IOException {
        String part = "--" + boundary + "\r\n"
                + "Content-Disposition: form-data; name=\"" + name + "\"\r\n\r\n"
                + value + "\r\n";
        out.write(part.getBytes(StandardCharsets.UTF_8));
    }

    private String sha1Hex(String input) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-1");
            byte[] digest = md.digest(input.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : digest) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
    }

    private String trimOrEmpty(String value) {
        return value != null ? value.trim() : "";
    }
}
