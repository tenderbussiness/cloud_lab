package org.example.webprogramminglab5.controllers;

import org.example.webprogramminglab5.model.Car;
import org.example.webprogramminglab5.services.CacheStats;
import org.example.webprogramminglab5.services.CarService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@CrossOrigin(origins = "*")
@RestController
@RequestMapping("/api/cars")
public class CarController {

    private final CarService carService;
    private final CacheStats stats;

    public CarController(CarService carService, CacheStats stats) {
        this.carService = carService;
        this.stats = stats;
    }

    @GetMapping
    public List<Car> getAllCars() {
        stats.read();
        return carService.latest();
    }

    @GetMapping("/{id}")
    public ResponseEntity<Car> getCarById(@PathVariable Long id) {
        stats.read();
        Car car = carService.byId(id);
        return car == null ? ResponseEntity.notFound().build() : ResponseEntity.ok(car);
    }

    @PostMapping
    public Car createCar(@RequestBody Car car) {
        return carService.create(car);
    }

    @PutMapping("/{id}")
    public ResponseEntity<Car> updateCar(@PathVariable Long id, @RequestBody Car carDetails) {
        Car car = carService.byId(id);
        if (car == null) {
            return ResponseEntity.notFound().build();
        }
        car.setBrand(carDetails.getBrand());
        car.setModel(carDetails.getModel());
        car.setYear(carDetails.getYear());
        car.setPrice(carDetails.getPrice());
        car.setImageUrl(carDetails.getImageUrl());
        return ResponseEntity.ok(carService.update(car));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteCar(@PathVariable Long id) {
        if (carService.exists(id)) {
            carService.delete(id);
            return ResponseEntity.noContent().build();
        }
        return ResponseEntity.notFound().build();
    }
}
