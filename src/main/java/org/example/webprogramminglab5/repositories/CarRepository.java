package org.example.webprogramminglab5.repositories;

import org.example.webprogramminglab5.model.Car;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.repository.CrudRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CarRepository extends JpaRepository<Car, Long> {

    // Список повертає 100 найновіших машин, щоб відповідь не росла безмежно під навантаженням
    List<Car> findTop100ByOrderByIdDesc();


}
