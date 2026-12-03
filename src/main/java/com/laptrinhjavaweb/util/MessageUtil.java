package com.laptrinhjavaweb.util;

import java.util.HashMap;
import java.util.Map;

import org.springframework.stereotype.Component;

@Component
public class MessageUtil {

    public Map<String, String> getMessage(String message) {
        Map<String, String> result = new HashMap<>();
        if ("update_success".equals(message)) {
            result.put("message", "Update success");
            result.put("alert", "success");
        } else if ("insert_success".equals(message)) {
            result.put("message", "Insert success");
            result.put("alert", "success");
        } else if ("delete_success".equals(message)) {
            result.put("message", "Delete success");
            result.put("alert", "success");
        } else if ("error_system".equals(message)) {
            result.put("message", "Error system");
            result.put("alert", "danger");
        }
        return result;
    }
}
