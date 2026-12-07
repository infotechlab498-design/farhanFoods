# Farhan Foods — Google Apps Script API Endpoints

Base URL: `https://script.google.com/macros/s/<DEPLOYMENT_ID>/exec`

All responses return JSON in the structure:
```json
{
  "success": true,
  "status": 200,
  "message": "...",
  "data": {},
  "code": null
}
```

---

## Public Endpoints (`doGet`)

| Action | Query Params | Description |
|---|---|---|
| `getProducts` | `includeInactive` (optional, admin-verified only) | Lists active menu products |
| `getProductDetails` | `productId` | Returns a single product |
| `getCategories` | `includeInactive` (optional) | Lists sorted food categories |
| `getSettings` | — | Returns restaurant name, WhatsApp number, delivery fee, currency, hours, and policies |

---

## Authenticated Customer Endpoints

Requires `idToken` (Firebase Auth ID Token) verified server-side via Firebase `identitytoolkit`.

| Method | Action | Payload / Params | Description |
|---|---|---|---|
| `GET` | `getUserProfile` | `idToken` | Loads customer profile and server-verified `Role` (`customer` or `admin`) |
| `POST` | `registerProfile` | `name`, `email`, `phone` | Creates a row in `Customers` (no passwords stored) |
| `POST` | `updateProfile` | `name`, `phone`, `defaultAddress` | Updates customer profile fields |
| `POST` | `createOrder` | `idempotencyKey`, `customerName`, `customerPhone`, `deliveryAddress`, `latitude`, `longitude`, `items[]` | Uses `LockService`, validates availability & prices server-side, generates `FF-XXXXX`, inserts `Orders`, `OrderItems`, and `Notifications` |
| `GET` | `getMyOrders` | `status` (optional), `page`, `limit` | Returns paginated customer order history with itemized snapshots |
| `GET` | `getOrderDetails` | `orderId` | Returns full order details (owner or admin only) |
| `POST` | `markWhatsAppOpened` | `orderId` | Sets `WhatsAppConfirmationStatus` to `Opened by Customer` (never marks Confirmed) |

---

## Admin-Protected Endpoints

Server verifies `idToken` AND confirms `AdminUID` exists with `IsActive = true` in the `Admins` sheet. Returns `403 Forbidden` for non-admin accounts.

| Method | Action | Payload / Params | Description |
|---|---|---|---|
| `GET` | `getAdminOrders` | `status`, `page`, `limit` | Lists orders for admin management |
| `POST` | `updateOrderStatus` | `orderId`, `status`, `adminNote`, `whatsappConfirmationStatus` | Updates order status and optional rejection reason / manual WhatsApp confirmation |
| `POST` | `createProduct` | `name`, `description`, `category`, `imageUrl`, `halfPrice`, `fullPrice`, `isAvailable`, `isFeatured`, `isActive` | Adds a new product |
| `POST` | `updateProduct` | `productId` + product fields | Updates existing product |
| `POST` | `updateProductAvailability` | `productId`, `isAvailable`, `isActive` | Toggles availability or visibility |
| `POST` | `softDeleteProduct` | `productId` | Sets `IsActive = false` (preserves order history integrity) |
| `POST` | `uploadProductImage` | `fileName`, `base64Data`, `mimeType` | Uploads dish photo to Google Drive and returns shareable URL |
| `GET` | `getCustomers` | `search` | Lists customers with total orders and total spending |
| `GET` | `getCustomerOrders` | `customerId` | Lists order history for a specific customer |
| `POST` | `setCustomerActive` | `customerId`, `isActive` | Enables or disables a customer account |
| `GET` | `getSalesReports` | — | Computes Daily/Weekly/Monthly/Total sales (Delivered only), Pending revenue, Cancelled count, AOV, 7-day chart, and Popular products |
| `GET` | `getNotifications` | — | Lists latest 50 admin order notifications |
| `POST` | `markNotificationRead` | `notificationId` | Marks one notification as read |
| `POST` | `markAllNotificationsRead` | — | Marks all notifications as read |
| `POST` | `registerAdminFcmToken` | `fcmToken` | Stores admin device FCM token |
| `POST` | `updateSettings` | `RestaurantName`, `WhatsAppNumber`, `DeliveryFee`, `RestaurantAddress`, `BusinessHours`, `Currency`, `PrivacyPolicy`, `TermsAndConditions` | Updates `Settings` sheet |
| `POST` | `saveCategory` | `categoryId` (optional), `categoryName`, `imageUrl`, `isActive`, `sortOrder` | Creates or updates a menu category |
| `POST` | `seedInitialData` | — | Runs initial database schema and menu seeding |
