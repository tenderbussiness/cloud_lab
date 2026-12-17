package org.example.webprogramminglab5.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.cache.RedisCacheManagerBuilderCustomizer;
import org.springframework.cache.annotation.CachingConfigurer;
import org.springframework.cache.annotation.EnableCaching;
import org.springframework.cache.interceptor.CacheErrorHandler;
import org.springframework.cache.interceptor.LoggingCacheErrorHandler;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.redis.cache.RedisCacheConfiguration;
import org.springframework.data.redis.serializer.GenericJackson2JsonRedisSerializer;
import org.springframework.data.redis.serializer.RedisSerializationContext;

import java.time.Duration;

/** Налаштування Redis-кешу: JSON-серіалізація і TTL з змінної середовища CACHE_TTL_SECONDS. */
@Configuration
@EnableCaching
@EnableScheduling
public class CacheConfig implements CachingConfigurer {

    /** Якщо Redis недоступний - не падаємо з 500, а логуємо і йдемо прямо в БД. */
    @Override
    public CacheErrorHandler errorHandler() {
        return new LoggingCacheErrorHandler();
    }

    @Bean
    public RedisCacheConfiguration redisCacheConfiguration(@Value("${CACHE_TTL_SECONDS:30}") long ttlSeconds) {
        return RedisCacheConfiguration.defaultCacheConfig()
                .entryTtl(Duration.ofSeconds(ttlSeconds))
                .disableCachingNullValues()
                .serializeValuesWith(RedisSerializationContext.SerializationPair
                        .fromSerializer(new GenericJackson2JsonRedisSerializer()));
    }

    @Bean
    public RedisCacheManagerBuilderCustomizer statsCustomizer() {
        // вмикає лічильники hit/miss у RedisCacheManager
        return builder -> builder.enableStatistics();
    }
}
