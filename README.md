# TONTO - Local Wears Local

A Flutter e‑commerce application dedicated to local fashion products. It features comprehensive user authentication, product browsing, cart and favorites management, profile customization, and a robust admin panel for inventory and order management.

---

## 🚀 Features

### 👤 User Side
* **Product Discovery:** Browse products on a dynamic home page featuring an auto‑scrolling promo banner.
* **Smart Search:** Quickly find specific products using the built-in search functionality.
* **Favorites:** Save and manage a personalized wishlist.
* **Shopping Cart & Checkout:** Seamlessly add products to the cart and proceed through a streamlined checkout flow.
* **Order History:** Track purchases across various stages (Pending, Shipping, Delivered, Completed).
* **Profile Management:** Update personal details including name, phone number, email, password, and delivery addresses.
* **Persistent Authentication:** Stay logged in securely using Supabase Auth.

### 🛡️ Admin Panel
* **Dashboard Overview:** High-level metrics showing the current state of the store.
* **Inventory Management:** Complete CRUD operations (view, add, edit, delete) for products.
* **Visual Analytics:** View stock summary charts automatically grouped by product category.
* **Order Fullfillment:** Manage customer orders and update tracking statuses.
* **Admin Security:** Dedicated admin profile management and persistent session logout.

---

## 🛠️ Tech Stack

* **Framework:** [Flutter](https://flutter.dev/) (Dart)
* **Backend & Database:** [Supabase](https://supabase.com/) (PostgreSQL, Real-time streams, & Authentication)
* **Local Storage:** `SharedPreferences` (used specifically for admin session persistence)
* **State Management:** `setState` (lightweight, highly optimized for the current application scale)

---

## 🏁 Getting Started

### Prerequisites
* Flutter SDK (`>= 3.0`)
* Dart SDK (`>= 3.0`)
* A registered [Supabase](https://supabase.com/) account (the free tier works perfectly)

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/aether-voltix7/Tonto_App_Final_Project_26.git
   cd Tonto_App_Final_Project_26
   

```

2. **Install the dependencies:**
```bash
flutter pub get


```



```

3. **Configure Supabase:**
   * Open `lib/main.dart`.
   * Replace the placeholder `url` and `anonKey` with your unique Supabase project credentials.
   * Ensure your Supabase database schema matches the architecture below.

4. **Launch the application:**
   ```bash
   flutter run
   

```

---

## 📊 Database Schema (Supabase)

Your Supabase instance requires the following core tables and structures:

* **`products`**
`id`, `name`, `description`, `price` (numeric), `stock` (int), `category` (text[]), `image_url`, `rating`, `sales`
* **`profiles`** *(Linked to auth.users)*
`id` (uuid, references auth.users), `full_name`, `email`, `contact_number`
* **`favorites`**
`id`, `user_id` (uuid), `product_id` (int)
* **`orders`**
`id`, `user_id` (uuid), `status` (text), `created_at`
* **`order_items`**
`id`, `order_id`, `product_id`, `quantity`, `price`
* **`user_addresses`**
`id`, `user_id`, `address_string`, `is_default` (boolean)


## 📁 Folder Structure

```text
lib/
├── main.dart
├── models/
│   └── data_models.dart
├── pages/
│   ├── admin/
│   │   ├── admin_analytics_page.dart
│   │   ├── admin_dashboard_page.dart
│   │   ├── admin_inventory_page.dart
│   │   ├── admin_order_detail_page.dart
│   │   ├── admin_orders_page.dart
│   │   ├── admin_profile_page.dart
│   │   └── admin_shell_page.dart
│   ├── address_page.dart
│   ├── auth_landing_page.dart
│   ├── cart_page.dart
│   ├── checkout_page.dart
│   ├── custom_design_page.dart
│   ├── favorites_page.dart
│   ├── forgot_password_page.dart
│   ├── home_page.dart
│   ├── login_page.dart
│   ├── product_detail_page.dart
│   ├── profile_page.dart
│   ├── search_page.dart
│   ├── search_results_page.dart
│   ├── settings_page.dart
│   ├── signup_page.dart
│   └── splash_screen.dart

```

---

## 🔧 Common Issues & Fixes

### 🔄 Back button returns to login screen

* **Fix Applied:** Upon successful authentication, the navigation stack is completely cleared using `pushAndRemoveUntil`. Additionally, `MainScreen` and `AdminShellPage` implement a `WillPopScope` wrapper that prompts the user to exit the app rather than popping back into auth screens.

### 🛑 Admin logs out when app is killed

* **Fix Applied:** The login state is preserved by saving `isAdminLoggedIn` inside local `SharedPreferences`. The routing logic in `splash_screen.dart` evaluates this flag at boot time to route the admin directly to their dashboard.

---

## 🤝 Contributing

Contributions are what make the open-source community such an amazing place to learn, inspire, and create.

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

Distributed under the MIT License. This project is intended for demonstration and portfolio purposes. Feel free to modify and build upon it as needed.
