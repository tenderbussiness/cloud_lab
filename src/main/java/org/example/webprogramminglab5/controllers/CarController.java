package org.example.webprogramminglab5.controllers;

import org.example.webprogramminglab5.model.Car;
import org.example.webprogramminglab5.repositories.CarRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@CrossOrigin(origins = "*")
@RestController
@RequestMapping("/api/cars")
public class CarController
{
private final CarRepository carRepository;

public CarController(CarRepository carRepository) {
        this.carRepository = carRepository;
    }
@GetMapping
    public List<Car> getAllCars()
{
    return carRepository.findTop100ByOrderByIdDesc();
}
    @GetMapping("/{id}")
    public ResponseEntity<Car> getCarById(@PathVariable Long id) {
        return carRepository.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }
@PostMapping
    public Car createCar(@RequestBody Car car)
{
    return carRepository.save(car);
}
@PutMapping("/{id}")
    public ResponseEntity<Car> updateCar(@PathVariable Long id, @RequestBody Car carDetails)
{
    return carRepository.findById(id)
            .map(car ->{
                car.setBrand(carDetails.getBrand());
                car.setModel(carDetails.getModel());
                car.setYear(carDetails.getYear());
                car.setPrice(carDetails.getPrice());
                car.setImageUrl(carDetails.getImageUrl());
                Car updatedCar = carRepository.save(car);
                return ResponseEntity.ok(updatedCar);
            })
            .orElse(ResponseEntity.notFound().build());
}

@DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteCar(@PathVariable Long id)
{
    if(carRepository.existsById(id))
    {
        carRepository.deleteById(id);
        return ResponseEntity.noContent().build();
    }
    return ResponseEntity.notFound().build();
}


}
