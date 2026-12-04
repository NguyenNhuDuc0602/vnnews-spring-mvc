package com.laptrinhjavaweb.api.web;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.laptrinhjavaweb.dto.WeatherDTO;
import com.laptrinhjavaweb.service.IWeatherService;

@RestController
public class WeatherAPI {

    @Autowired
    private IWeatherService weatherService;

    @GetMapping("/api/weather")
    public ResponseEntity<?> getWeather(
            @RequestParam(value = "lat", required = false) Double lat,
            @RequestParam(value = "lon", required = false) Double lon,
            @RequestParam(value = "city", required = false) String city) {
        try {
            WeatherDTO weather = weatherService.getWeather(lat, lon, city);
            return ResponseEntity.ok(weather);
        } catch (IllegalStateException e) {
            return ResponseEntity.status(HttpStatus.SERVICE_UNAVAILABLE).body(e.getMessage());
        }
    }
}
