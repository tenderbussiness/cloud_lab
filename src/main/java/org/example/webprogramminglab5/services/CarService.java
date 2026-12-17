package org.example.webprogramminglab5.services;

import org.example.webprogramminglab5.model.Car;
import org.example.webprogramminglab5.repositories.CarRepository;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * Лаба 2, завдання 5: cache-aside.
 * Спершу шукаємо в Redis; якщо немає (miss) - читаємо з PostgreSQL і кладемо в Redis з TTL.
 * Кешування вмикається/вимикається змінною CACHE_TYPE (redis | none) без зміни коду.
 */
@Service
public class CarService {

    public static final String CACHE_LIST = "cars-list";
    public static final String CACHE_BY_ID = "car-by-id";

    private final CarRepository carRepository;
    private final CacheStats stats;

    public CarService(CarRepository carRepository, CacheStats stats) {
        this.carRepository = carRepository;
        this.stats = stats;
    }

    /** Найважче читання: 100 найновіших машин. Після POST список не інвалідуємо:
     *  клієнт може бачити застарілий список до TTL (свідомий компроміс, див. docs/CACHE.md). */
    @Cacheable(cacheNames = CACHE_LIST, key = "'latest100'")
    public List<Car> latest() {
        stats.dbRead(); // виконується лише при cache miss
        return carRepository.findTop100ByOrderByIdDesc();
    }

    /** Машина за id. 404 не кешуємо, щоб щойно створена машина не «зависла» як відсутня. */
    @Cacheable(cacheNames = CACHE_BY_ID, key = "#id", unless = "#result == null")
    public Car byId(Long id) {
        stats.dbRead(); // виконується лише при cache miss
        return carRepository.findById(id).orElse(null);
    }

    public Car create(Car car) {
        return carRepository.save(car);
    }

    /** Оновлення: прибираємо запис з кешу, щоб наступне читання взяло свіже з БД. */
    @CacheEvict(cacheNames = CACHE_BY_ID, key = "#car.id")
    public Car update(Car car) {
        return carRepository.save(car);
    }

    @CacheEvict(cacheNames = CACHE_BY_ID, key = "#id")
    public void delete(Long id) {
        carRepository.deleteById(id);
    }

    public boolean exists(Long id) {
        return carRepository.existsById(id);
    }
}
