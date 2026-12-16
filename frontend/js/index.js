const API_URL = 'http://localhost:8080/api/cars';

let cars = [

];
const carListContainer = document.getElementById("car-list");
const carForm = document.getElementById("car-form");
const inputSearch = document.getElementById("search-input");
const sortSelect = document.getElementById('sort-select');
const totalPriceDisplay = document.getElementById('total-price-display');
const modalOverlay = document.getElementById('edit-modal-overlay');
const editForm = document.getElementById("edit-form");
const editCarIdInput = document.getElementById("edit-car-id");
const editCarBrandInput = document.getElementById("edit-car-brand");
const editCarPriceInput = document.getElementById("edit-car-price");
const editCarModelInput = document.getElementById("edit-car-model");
const editCarYearInput = document.getElementById("edit-car-year");
const cancelEditButton = document.getElementById("cancel-changes-btn");

window.onload = () => {


    function renderCars(carsToRender) {
        carListContainer.innerHTML = "";
        if (carsToRender.length === 0) {
            carListContainer.innerHTML = '<p>No cars found </p>';
            return;
        }
        const carsHTML = carsToRender.map(car => {
            return `<div class="car-card" data-id="${car.id}">
     <img class="car-image" src="${car.image}" alt="${car.brand}"></img>
     <div class="car-card-content">
     <h3 class="car-card-title">${car.brand} ${car.model}</h3>
     <p> Year: ${car.year}</p>
     <p> Price: ${car.price}</p>
     <button type="button"  class="btn-delete-car" data-id="${car.id}">Delete</button>
     <button type="button" class="btn-edit-car" data-id="${car.id}"> Edit</button>
</div>

</div>`
        }).join('');
        carListContainer.innerHTML = carsHTML;
    }

    renderCars(cars);

    function openModal() {
        modalOverlay.classList.remove("hidden");

    }

    function closeModal() {
        modalOverlay.classList.add("hidden");
    }


    async function fetchCarsFromAPI() {
        try {
            if (!API_URL.startsWith('http')) {
                throw new Error("Константа API_URL не визначена або некоректна.");
            }
            const response = await fetch(API_URL);
            if (!response.ok) {
                throw new Error(`Помилка сервера: ${response.status}`);
            }

            const data = await response.json();
            cars = data; // Оновлюємо глобальний масив
            return data;
        } catch (error) {
            console.error("Помилка завантаження даних:", error);
            carListContainer.innerHTML = `<p class="error-message">Помилка завантаження авто: ${error.message}. Перевірте, чи працює сервер Java на порті 8080.</p>`;
            return [];
        }
    }

    async function createCarInAPI(newCar) {
        const response = await fetch(API_URL, {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify(newCar),
        });
        if (!response.ok) {
            throw new Error(`Помилка створення: ${response.status}`);
        }
        return response.json();
    }

    async function updateCarInAPI(car) {
        // ID тепер Long, тому ми відправляємо його в URL
        const response = await fetch(`${API_URL}/${car.id}`, {
            method: 'PUT',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify(car),
        });
        if (!response.ok) {
            throw new Error(`Помилка оновлення: ${response.status}`);
        }
        return response.json();
    }

    async function deleteCarInAPI(id) {
        const response = await fetch(`${API_URL}/${id}`, {
            method: 'DELETE',
        });
        // Spring повертає 204 No Content
        if (response.status !== 204 && response.status !== 200) {
            throw new Error(`Помилка видалення: ${response.status}`);
        }
    }

    async function updateCarList(event) {
        await fetchCarsFromAPI()
        const searchValue = inputSearch.value.toLowerCase();
        const filteredCars = cars.filter(car => {
            const brand = car.brand.toLowerCase();
            const model = car.model.toLowerCase();
            return brand.includes(searchValue) || model.includes(searchValue);
        });
        const sortValue = sortSelect.value;
        let sortedCars = [...filteredCars];
        if (sortValue === 'price-asc') {
            sortedCars = sortedCars.sort((a, b) => a.price - b.price);
        } else if (sortValue === 'price-desc') {
            sortedCars = sortedCars.sort((a, b) => b.price - a.price);
        } else if (sortValue === 'year-desc') {
            sortedCars = sortedCars.sort((a, b) => b.year - a.year)
        } else if (sortValue === 'year-asc') {
            sortedCars = sortedCars.sort((a, b) => a.year - b.year);
        }
        const totalPrice = sortedCars.reduce((total, car) => {
            return total + car.price;
        }, 0);
        totalPriceDisplay.textContent = `$${totalPrice}`;
        renderCars(sortedCars);

    }


    async function handleSubmit(event) {
        event.preventDefault();

        console.log("Form submitted!");
        const brand = document.getElementById("car-brand").value;
        const model = document.getElementById("car-model").value;
        const year = document.getElementById("car-year").value;
        const price = document.getElementById("car-price").value;

        const newCar = {

            brand: brand,
            model: model,
            year: parseFloat(year),
            price: parseFloat(price),

        };


        try {
            await createCarInAPI(newCar);
            carForm.reset();
            await updateCarList();
        } catch (error) {
            console.error(error);
            alert(`Помилка додавання авто: ${error.message}`);
        }
    }

    async function handleEditSubmit(event) {
        event.preventDefault();

        const idString = editCarIdInput.value;


        if (!idString) {
            alert("Помилка: Неможливо зберегти. Ідентифікатор автомобіля відсутній.");
            return;
        }
        const id = editCarIdInput.value;
        const brand = editCarBrandInput.value;
        const model = editCarModelInput.value;
        const year = editCarYearInput.value;
        const price = editCarPriceInput.value;
        const carIdNumber = Number(idString);
        const originalCar = cars.find(car => car.id === Number(id)) || {};

        const newCar = {

            id: carIdNumber,
            brand: brand,
            model: model,
            year: parseFloat(year),
            price: parseFloat(price),
            image: originalCar.image || ' ',
        };
        try {
            await updateCarInAPI(newCar);
            closeModal();
            await updateCarList();
        } catch (error) {
            console.error(error);
            alert(`Помилка оновлення авто: ${error.message}`);
        }
    }


    async function handleCarListClick(event) {
        const clickedElement = event.target;
        const carIdToDelete = clickedElement.dataset.id;
        if (!carIdToDelete) return;

        if (clickedElement.classList.contains('btn-delete-car')) {
            try {
                await deleteCarInAPI(carIdToDelete);
                await updateCarList();
            } catch (error) {
                console.error(error);
                alert(`Помилка видалення авто: ${error.message}`);
            }
        } else if (clickedElement.classList.contains('btn-edit-car')) {
            const carIdToEdit = clickedElement.dataset.id;
            const carToEdit = cars.find(car => car.id === Number(carIdToEdit));

            if (!carToEdit) return;

            // Заповнення полів модального вікна
            editCarIdInput.value = String(carToEdit.id);
            editCarBrandInput.value = carToEdit.brand;
            editCarModelInput.value = carToEdit.model;
            editCarYearInput.value = carToEdit.year;
            editCarPriceInput.value = carToEdit.price;

            openModal();
        }cd


    }

    carListContainer.addEventListener("click", handleCarListClick);
    inputSearch.addEventListener("input", updateCarList);
    sortSelect.addEventListener("change", updateCarList);
    cancelEditButton.addEventListener("click", closeModal);
    editForm.addEventListener("submit", handleEditSubmit);
    carForm.addEventListener("submit", handleSubmit);
    updateCarList();
}
