# 🍔 Campus Bites (Smart Canteen Management System)

A high-performance, real-time, touch-optimized **Campus Bites canteen management system** built with a **100% free and open-source tech stack**:
- **Backend:** Java 17+, Spring Boot 3.3.4, Hibernate / Spring Data JPA, Spring WebSocket (STOMP + SockJS).
- **Database:** MySQL Community Edition (with instant zero-config embedded H2 fallback for plug-and-play development).
- **Frontend:** HTML5, Tailwind CSS, Vanilla JavaScript, Chart.js (Analytics), and Web Audio API (Chime Alerts).

---

## 🌟 Key Features & Architectural Highlights

### 1. 📱 Student Guest Portal (`/` or `/index.html`)
- **Visual Food Catalog:** High-contrast item cards with food photography, veg/non-veg dietary tags, prep time badges, and search filter pills.
- **Quick 2-Click Checkout:**
  - Pickup time selector: `ASAP (~10-15m)`, `In 25m (Post Lecture)`, `In 45m (Lunch Break)`.
  - Guest checkout asks for the customer's name and optionally a phone number. Payment options are **Cash at Counter** or **UPI QR**.
- **Live Order Tracker:** Real-time animated progress steps (`Placed` ➔ `Preparing` ➔ `Ready for Pickup` ➔ `Collected`) connected via WebSocket.
- **No RFID Required:** Customers can place orders without a student account or RFID card.

### 2. 👨‍🍳 Kitchen Display System (KDS) & Staff View (`/kds.html`)
- **Real-Time Kanban Board:** Large, color-coded status columns (`📥 NEW ORDERS` ➔ `🔥 PREPARING` ➔ `✅ READY FOR PICKUP`).
- **Web Audio API Chime:** Plays a crisp harmonic chime whenever a new order arrives (no external audio files required).
- **One-Tap Status Transitions:** Single-tap buttons to start cooking, mark ready, and complete orders.
- **Automated Student Notification:** Moving an order to **"Ready"** triggers an automated SMS and Push notification alert to the student with their pickup token and counter details.
- **Interactive Ticket Checklist:** Kitchen staff can tap individual order items to strike them out as they are plated.
- **Elapsed Time Tracking:** Dynamic color warnings (amber at 10m, pulse red at 15m) for overdue orders.

### 3. ⚙️ Non-Technical Owner & Admin Dashboard (`/admin.html`)
- **⚡ One-Tap Availability Toggle:** Large tactile toggle switches to flip items between `"🟢 IN STOCK"` and `"🔴 SOLD OUT"`. Broadcasts instantly via WebSocket to all connected student phones without page refresh!
- **📦 Raw Ingredient Inventory & Alerts:** Each menu item has a per-serving recipe. Placing an order deducts the required ingredient quantities, multiplied by the ordered amounts. Orders are rejected if any required ingredient is out of stock. Low-stock alerts are sent when an ingredient crosses its configured minimum threshold; inventory can be restocked or adjusted from the admin dashboard. Expiry tracking is not enabled.
- **📊 Visual Analytics (Chart.js):**
  - **Peak Rush Times:** Hourly order curve visualizing breakfast, lunch, and evening spikes.
  - **Top-Selling Dishes:** Horizontal bar chart comparing sales volume.
  - **Revenue by Category:** Doughnut breakdown across Snacks, Meals, Breakfast, and Drinks.
- **📲 SMS Dispatch Logs:** Real-time audit log of all automated notification triggers sent to students.

---

## 🗄️ Database Architecture (MySQL Community Edition)

The full DDL schema is located in [`src/main/resources/schema.sql`](src/main/resources/schema.sql) and sample seed data in [`src/main/resources/data.sql`](src/main/resources/data.sql).

### Relational Tables:
1. **`users`**: Campus students, staff, and canteen administrators.
2. **`wallet`**: Legacy balances retained for existing database records; new checkout does not use RFID wallets.
3. **`menu_items`**: Dish catalog with categories, price, veg status, prep time, and availability flags.
4. **`orders`**: Order tickets with token numbers (`#ORD-XXX`), pickup times, total amounts, and payment methods.
5. **`order_items`**: Line items for each order ticket.
6. **`inventory`**: Raw ingredients with current stock, units (kg, L, pcs), and minimum alert thresholds.
7. **`menu_item_ingredients`**: Ingredient quantities consumed for one serving of each menu item, in the corresponding inventory item's unit.
8. **`notification_logs`**: Audit trail of automated SMS/Push alerts dispatched to students.
9. **`app_data_migrations`**: Records one-time seed-data adjustments so startup does not reset live inventory.

---

## 🚀 Getting Started & Execution

### Prerequisites:
- **Java 17 or higher** (`java -version`)
- **Maven 3.8+** (or use your IDE's built-in Maven support: IntelliJ IDEA, VS Code, Eclipse)

### Running the Application:
```bash
# Navigate to the repository root, then run with the Maven wrapper:

# Windows:
mvnw.cmd spring-boot:run

# macOS / Linux:
./mvnw spring-boot:run
```

### Accessing the Portals:
| Portal | URL | Description |
|---|---|---|
| **Student Guest Portal** | `http://localhost:8080/` | Menu catalog, named checkout & live order tracker |
| **Kitchen KDS** | `http://localhost:8080/kds.html` | Staff-session-protected order board |
| **Owner / Admin Panel** | `http://localhost:8080/admin.html` | Owner-session-protected inventory & sales dashboard |
| **Database Console** | `http://localhost:8080/h2-console` | JDBC URL: `jdbc:h2:file:./data/canteen_db`, User: `sa`, Pwd: *(blank)* |

### Deploying to Vercel:
- Set the Vercel project root to the directory containing `pom.xml` and `Dockerfile.vercel` (`java-canteen-project-` in this repository).
- `Dockerfile.vercel` selects Vercel's Container runtime. Do not configure a separate build command or output directory.
- The app reads Vercel's `PORT` environment variable automatically.
- The default H2 file database is local to the container and is not durable across Vercel instances or restarts. Use an externally hosted database before relying on orders or inventory data.

---

## 🔌 Real-Time WebSocket Channels (STOMP / SockJS)

- **Endpoint:** `/ws-canteen`
- **Application Destination Prefix:** `/app`
- **Broker Prefix:** `/topic`

| Topic | Event Types | Consumers |
|---|---|---|
| `/topic/orders` | `ORDER_CREATED`, `ORDER_STATUS_CHANGED` | Authenticated Kitchen KDS and Admin Dashboard |
| `/topic/order/{orderNumber}` | Single order status stream | Student Live Tracker Modal |
| `/topic/menu-updates` | `MENU_TOGGLED` | Student Catalog (Auto Sold-Out Disable) |
| `/topic/inventory-alerts` | `LOW_STOCK_WARNING` when stock crosses its minimum threshold | Admin Dashboard |
| `/topic/notifications` | `SMS_SENT` | Admin Audit Log & Student SMS Simulator |

---

## 📡 REST API Summary

- `GET /api/menu` - Fetch menu items (supports `?category=` and `?availableOnly=`)
- `PATCH /api/menu/{id}/toggle` - Toggle item availability (payload: `{"available": true/false}`)
- `POST /api/orders` - Place a new order with 2-click checkout payload
- `GET /api/orders/kds/active` - Fetch active orders for Kitchen Display (`NEW`, `PREPARING`, `READY`)
- `PATCH /api/orders/{id}/status` - Update ticket status (`NEW` -> `PREPARING` -> `READY` -> `COMPLETED`)
- RFID wallet records and endpoints are legacy and are not used by guest checkout.
- `GET /api/inventory` - List ingredients, current stock, and threshold indicators
- `GET /api/inventory?lowStockOnly=true` - List ingredients at or below their minimum threshold
- `POST /api/inventory` - Add an ingredient (name, starting stock, unit, minimum threshold, and optional unit cost)
- `POST /api/inventory/{id}/adjust` - Adjust stock amount (`+` to add, `-` to deduct)
- `GET /api/dashboard/stats` - Aggregate KPI metrics & chart data
- `GET /api/notifications/logs` - Retrieve automated notification audit logs

Kitchen and owner access is verified on the server through authenticated sessions. Staff APIs and staff-only WebSocket streams reject unauthenticated or wrong-role requests; browser storage alone cannot unlock either portal.
