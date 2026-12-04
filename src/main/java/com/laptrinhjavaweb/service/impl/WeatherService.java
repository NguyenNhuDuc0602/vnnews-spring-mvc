package com.laptrinhjavaweb.service.impl;

import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import org.springframework.stereotype.Service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.laptrinhjavaweb.dto.WeatherDTO;
import com.laptrinhjavaweb.service.IWeatherService;

@Service
public class WeatherService implements IWeatherService {

    private static final long CACHE_TTL_MS = 10 * 60 * 1000L; // 10 phút
    private static final CityLocation DEFAULT_LOCATION = new CityLocation("Hà Nội", 21.0285, 105.8542);

    private static final Map<String, CityLocation> PRESET_CITIES = Map.of(
        "hanoi", new CityLocation("Hà Nội", 21.0285, 105.8542),
        "hcm", new CityLocation("TP. Hồ Chí Minh", 10.8231, 106.6297),
        "danang", new CityLocation("Đà Nẵng", 16.0544, 108.2022),
        "haiphong", new CityLocation("Hải Phòng", 20.8449, 106.6881),
        "cantho", new CityLocation("Cần Thơ", 10.0452, 105.7469),
        "hue", new CityLocation("Huế", 16.4637, 107.5909),
        "nhatrang", new CityLocation("Nha Trang", 12.2388, 109.1967),
        "dalat", new CityLocation("Đà Lạt", 11.9404, 108.4583)
    );

    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(5))
            .build();
    private final ObjectMapper objectMapper = new ObjectMapper();
    private final Map<String, CachedWeather> cache = new ConcurrentHashMap<>();

    @Override
    public WeatherDTO getWeather(Double lat, Double lon, String city) {
        CityLocation target = resolveLocation(lat, lon, city);
        String cacheKey = String.format(Locale.US, "%.2f_%.2f_%s", target.lat, target.lon, target.name);

        CachedWeather cached = cache.get(cacheKey);
        long now = System.currentTimeMillis();
        if (cached != null && (now - cached.timestamp) < CACHE_TTL_MS) {
            return cached.data;
        }

        WeatherDTO weather = fetchFromOpenMeteo(target);
        cache.put(cacheKey, new CachedWeather(weather, now));
        return weather;
    }

    private CityLocation resolveLocation(Double lat, Double lon, String city) {
        if (lat != null && lon != null) {
            String label = (city != null && !city.trim().isEmpty()) ? city.trim() : "Vị trí của bạn";
            return new CityLocation(label, lat, lon);
        }
        if (city != null && !city.trim().isEmpty()) {
            String key = city.trim().toLowerCase(Locale.ROOT).replaceAll("\\s+", "");
            CityLocation preset = PRESET_CITIES.get(key);
            if (preset != null) {
                return preset;
            }
            CityLocation geocoded = geocodeCity(city.trim());
            if (geocoded != null) {
                return geocoded;
            }
        }
        return DEFAULT_LOCATION;
    }

    private CityLocation geocodeCity(String cityName) {
        try {
            String encoded = URLEncoder.encode(cityName, StandardCharsets.UTF_8);
            String url = "https://geocoding-api.open-meteo.com/v1/search?name=" + encoded + "&count=1&language=vi&format=json";
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(url))
                    .timeout(Duration.ofSeconds(5))
                    .GET()
                    .build();
            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() == 200) {
                JsonNode root = objectMapper.readTree(response.body());
                JsonNode results = root.path("results");
                if (results.isArray() && !results.isEmpty()) {
                    JsonNode first = results.get(0);
                    return new CityLocation(
                        first.path("name").asText(cityName),
                        first.path("latitude").asDouble(),
                        first.path("longitude").asDouble()
                    );
                }
            }
        } catch (Exception ignored) {
            // Fallback về khu vực mặc định nếu geocoding lỗi
        }
        return null;
    }

    private WeatherDTO fetchFromOpenMeteo(CityLocation location) {
        try {
            String url = String.format(
                Locale.US,
                "https://api.open-meteo.com/v1/forecast?latitude=%.4f&longitude=%.4f&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m&timezone=auto",
                location.lat,
                location.lon
            );
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(url))
                    .timeout(Duration.ofSeconds(5))
                    .GET()
                    .build();
            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() != 200) {
                throw new IllegalStateException("Không thể lấy dữ liệu thời tiết (HTTP " + response.statusCode() + ")");
            }

            JsonNode current = objectMapper.readTree(response.body()).path("current");
            int code = current.path("weather_code").asInt(0);
            WeatherCondition condition = mapWeatherCode(code);

            WeatherDTO dto = new WeatherDTO();
            dto.setCity(location.name);
            dto.setTemperature(current.path("temperature_2m").asDouble());
            dto.setHumidity(current.path("relative_humidity_2m").asInt());
            dto.setWindSpeed(current.path("wind_speed_10m").asDouble());
            dto.setWeatherCode(code);
            dto.setDescription(condition.description);
            dto.setIcon(condition.icon);
            return dto;
        } catch (Exception e) {
            throw new IllegalStateException("Dịch vụ thời tiết tạm thời không khả dụng!", e);
        }
    }

    private WeatherCondition mapWeatherCode(int code) {
        if (code == 0) return new WeatherCondition("Trời quang", "☀️");
        if (code == 1 || code == 2) return new WeatherCondition("Ít mây", "🌤️");
        if (code == 3) return new WeatherCondition("Nhiều mây", "☁️");
        if (code == 45 || code == 48) return new WeatherCondition("Sương mù", "🌫️");
        if (code >= 51 && code <= 57) return new WeatherCondition("Mưa phùn", "🌦️");
        if (code >= 61 && code <= 67) return new WeatherCondition("Mưa", "🌧️");
        if (code >= 71 && code <= 77) return new WeatherCondition("Tuyết", "❄️");
        if (code >= 80 && code <= 82) return new WeatherCondition("Mưa rào", "🌧️");
        if (code >= 95) return new WeatherCondition("Dông", "⛈️");
        return new WeatherCondition("Ổn định", "⛅");
    }

    private record CityLocation(String name, double lat, double lon) {}
    private record WeatherCondition(String description, String icon) {}
    private record CachedWeather(WeatherDTO data, long timestamp) {}
}
