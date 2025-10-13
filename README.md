## Restaurant Menu API

This is a RESTful API built with Ruby on Rails to manage restaurants, their menus, and menu items.

---

### Tech Stack

* Ruby:3.x
* Rails: 8.x
* Database: PostgreSQL
* Testing: RSpec
* Containerization: Docker

---
### Architectural Decisions

During development, several key architectural decisions were made to ensure the quality, maintainability, and scalability of the application:

1. `has_many :through` **Relationship:** To accommodate the requirement that a `MenuItem` can exist on multiple `Menus` with different prices, a many-to-many relationship was implemented using a rich join model, `MenuEntry`. This model stores the price, effectively turning it into an "association class".
2. **Storing Prices as Integers:** To avoid floating-point precision issues, all monetary values are stored in the database as integers, representing the value in cents. The `MenuEntry` model encapsulates the conversion logic, allowing the API to continue accepting and returning values in dollars (e.g., 12.99).
3. **Service Object for Import:** All complex logic for parsing and persisting data from the JSON file was encapsulated in a `MenuImporter` Service Object. This keeps the `ImportsController` lean and the business logic isolated, cohesive, and easy to test.
4. **Per-Restaurant Transactions on Import:** The `MenuImporter` processes each restaurant from the JSON file within its own database transaction. This ensures that if a restaurant's data is invalid, only that restaurant's import is rolled back, while other valid restaurants in the same file are successfully imported.
5. **API Versioning:** The endpoints are versioned under the `/api/v1` namespace to ensure that future changes to the API do not break existing integrations.
---

### Setup and Running
The development environment is fully containerized with Docker.
1. **Build the Docker images:**
```bash
docker-compose build
```

2. **Create and set up the database:** 
```bash
docker-compose run --rm web rails db:create db:migrate
```

3. **Start the application:** 
```bash
docker-compose up
```
The API will be available at http://localhost:3000.

---
### Running Tests
To run the complete RSpec test suite:
```bash
docker-compose exec web rspec
```
OR, if the test suite fails to run in Docker, might be due to blocked hosts or something. I did not have enough time to handle this. However,
you can run it locally (assuming you have Ruby and the necessary gems installed):
```bash
rspec
```
---
### API Documentation
All endpoints are prefixed with `/api/v1`.

#### Restaurants `(/restaurants)`

| Verb   | Route              | Description                  |
|--------|--------------------|------------------------------|
| GET    | `/restaurants`     | Lists all restaurants.       |
| GET    | `/restaurants/:id` | Shows a specific restaurant. |
| POST   | `/restaurants`     | Creates a new restaurant.    |
| PUT    | `/restaurants/:id` | Updates a restaurant.        |
| DELETE | `/restaurants/:id` | Deletes a restaurant.        |


Payload for `POST` / `PUT`:
```json
{
  "restaurant": {
    "name": "Restaurant Name"
  }
}
```

#### Menus `(/menus)`

| Verb   | Route                               | Description                          |
|--------|-------------------------------------|--------------------------------------|
| GET    | `/restaurants/:restaurant_id/menus` | Lists all menus for a restaurant.    |
| GET    | `/menus/:id`                        | Shows a specific menu.               |
| POST   | `/restaurants/:restaurant_id/menus` | Creates a new menu for a restaurant. |
| PUT    | `/menus/:id`                        | Updates a menu.                      |
| DELETE | `/menus/:id`                        | Deletes a menu.                      |


Payload for `POST` / `PUT`:
```json
{
  "menu": {
    "name": "Lunch Menu"
  }
}
```

#### Menu Items & Associations `(/menu_items and /menu_entries)`
Menu item management is split: nested routes manage the association of an item to a menu, while top-level routes manage the master records.

| Verb   | Route                        | Description                                                                      |
|--------|------------------------------|----------------------------------------------------------------------------------|
| GET    | `/menus/:menu_id/menu_items` | Lists all items on a specific menu, including their prices.                      |
| POST   | `/menus/:menu_id/menu_items` | Adds an item to a menu. If the item doesn't exist, it is created globally.       |
| PUT    | `/menu_entries/:id`          | Updates the price of an item on a specific menu (targets the MenuEntry).         |
| DELETE | `/menu_entries/:id`          | Removes an item from a menu (deletes the MenuEntry, not the global MenuItem).    |

Payload for `POST` `/menus/:menu_id/menu_items:`
```json
{
  "menu_item": {
    "name": "Classic Burger",
    "price_in_dollars": 15.99
  }
}
```

Payload for `PUT` `/menu_entries/:id:`
```json
{
  "menu_item": {
    "price_in_dollars": 17.50
  }
}
```
#### Bulk Menu Import `(/import)`
To import data for multiple restaurants and menus at once, use the import endpoint.
* **Endpoint**: `POST /api/v1/import`
* **Header**: `Content-Type: application/json`
* **Body**: The raw JSON content of the file.

### Import JSON Format
The service is flexible and accepts a root-level array of restaurants. For the list of items, it recognizes both the "menu_items" and "dishes" keys, but it can be extended to support more variations if needed.
```json
{
  "restaurants": [
    {
      "name": "Poppo's Cafe",
      "menus": [
        {
          "name": "Lunch",
          "menu_items": [
            { "name": "Burger", "price": 9.00 },
            { "name": "Small Salad", "price": 5.00 }
          ]
        }
      ]
    },
    {
      "name": "Casa del Poppo",
      "menus": [
        {
          "name": "Lunch",
          "dishes": [
            { "name": "Chicken Wings", "price": 9.50 }
          ]
        }
      ]
    }
  ]
}

```

### Import Endpoint Responses
The endpoint returns a detailed log of operations and a list of any errors that occurred.
#### Full Success Response (`201 Created`):
```json
{
  "status": "Import completed",
  "logs": [
    "--- Processing Restaurant #1 ---",
    "Found or created restaurant: 'Poppo's Cafe'",
    "Processing menu: 'Lunch' for restaurant 'Poppo's Cafe'",
    "Associated 'Burger' with 'Lunch' at price $9.0"
  ],
  "errors": []
}
```

#### Partial Success Response (with errors) (`201 Created`):
Occurs when one restaurant is imported successfully, but another in the same file fails. The transaction for the failed restaurant is rolled back.
```json
{
  "status": "Import completed",
  "logs": [
    "--- Processing Restaurant #1 ---",
    "Found or created restaurant: 'Valid Restaurant'",
    "--- Processing Restaurant #2 ---",
    "Import for restaurant 'Invalid Restaurant' failed and was rolled back: Validation failed: Price in dollars can't be blank"
  ],
  "errors": [
    "Failed to import restaurant 'Invalid Restaurant': Validation failed: Price in dollars can't be blank"
  ]
}
```

#### Failure Response (`422 Unprocessable Entity`):
Occurs when the file format is invalid.
```json
{
  "status": "Import failed",
  "logs": [],
  "errors": [
    "Invalid format: Top-level 'restaurants' array not found."
  ]
}
```
