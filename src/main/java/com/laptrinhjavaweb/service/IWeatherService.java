package com.laptrinhjavaweb.service;

import com.laptrinhjavaweb.dto.WeatherDTO;

public interface IWeatherService {
    WeatherDTO getWeather(Double lat, Double lon, String city);
}
