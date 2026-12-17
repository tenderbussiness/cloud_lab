package org.example.webprogramminglab5.services;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.util.Map;
import java.util.concurrent.atomic.AtomicLong;

/**
 * Лічильники для оцінки кешу: скільки читань прийшло і скільки з них дійшло до БД.
 * hit = reads - dbReads. Кожні 30 с пишемо приріст у лог (рядок CACHE_STATS),
 * а потім сумуємо по всіх задачах через CloudWatch Logs Insights.
 */
@Component
public class CacheStats {

    private static final Logger log = LoggerFactory.getLogger(CacheStats.class);

    private final AtomicLong reads = new AtomicLong();
    private final AtomicLong dbReads = new AtomicLong();
    private final String cacheType;

    public CacheStats(@Value("${spring.cache.type:redis}") String cacheType) {
        this.cacheType = cacheType;
    }

    public void read() { reads.incrementAndGet(); }

    public void dbRead() { dbReads.incrementAndGet(); }

    public Map<String, Object> snapshot() {
        long r = reads.get();
        long d = dbReads.get();
        return Map.of(
                "cacheType", cacheType,
                "reads", r,
                "dbReads", d,
                "hitRatePct", r == 0 ? 0 : Math.round((r - d) * 1000.0 / r) / 10.0);
    }

    @Scheduled(fixedRate = 30_000)
    public void logDelta() {
        long r = reads.getAndSet(0);
        long d = dbReads.getAndSet(0);
        if (r > 0) {
            log.info("CACHE_STATS cacheType={} reads={} dbReads={} hits={}", cacheType, r, d, r - d);
        }
    }
}
