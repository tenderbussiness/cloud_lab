package org.example.webprogramminglab5.controllers;

import org.example.webprogramminglab5.services.CacheStats;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/** Статистика кешу поточної задачі ECS (з моменту останнього запису в лог). */
@RestController
public class CacheStatsController {

    private final CacheStats stats;

    public CacheStatsController(CacheStats stats) {
        this.stats = stats;
    }

    @GetMapping("/api/cache/stats")
    public Map<String, Object> stats() {
        return stats.snapshot();
    }
}
