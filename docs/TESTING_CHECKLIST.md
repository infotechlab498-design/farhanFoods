# Farhan Foods — QA & Integration Testing Checklist

Run this end-to-end verification after completing Firebase and Google Apps Script configuration in `docs/SETUP_GUIDE.md`.

## Customer Journey
1. [ ] Launch app → Splash screen transitions to Welcome screen when signed out, or Home/Admin when signed in.
2. [ ] Sign Up with Full Name, Email, Pakistani Phone (`03XXXXXXXXX`), Password, Confirm Password → verifies validation errors, duplicate email handling, and creates row in `Customers` sheet without storing password.
3. [ ] Sign In with valid credentials → loads customer role and lands on Home screen.
4. [ ] Home screen loads products & categories from Google Sheets (verify Paya `600/1000`, Anda Chany `180/280`, Kofta Chany `180/300`, Nehari `450/700`, Fry Chany `150/270`, Daal `150/250`, Daal Chawal `150/250`).
5. [ ] Open Product Details → toggle Half and Full portions and confirm price updates immediately.
6. [ ] Increment/decrement quantity and tap Add to Cart → cart badge updates.
7. [ ] Open Cart → update quantity, remove an item, verify Subtotal + Delivery Fee = Total.
8. [ ] Open Delivery Address → tap **Use Current Location** and verify permission is requested only here; also test denying permission and entering address manually.
9. [ ] Tap **Place Order** on Order Confirmation → verify `Orders` and `OrderItems` rows are written in Google Sheets with unique `FF-XXXXX` Order ID BEFORE WhatsApp opens.
10. [ ] Tap **Place Order** twice rapidly → verify idempotency key prevents duplicate orders.
11. [ ] On Order Success, tap **Open WhatsApp** → verify `wa.me/92...` opens with formatted items, portions, prices, address, and Google Maps link; also verify Copy Order Message fallback works if WhatsApp is unavailable.
12. [ ] Open **My Orders** → filter by Pending/Accepted/Preparing/Delivered/Cancelled and open Order Details timeline.

## Admin Journey & Security
13. [ ] Confirm a customer account cannot navigate to `/admin` (redirected to `/home`) and receives `403 Forbidden` if calling admin endpoints directly.
14. [ ] Sign in with Admin account (UID listed in `Admins` sheet) → lands on Admin Dashboard with 9 KPI cards, chart, recent orders, and notification bell badge.
15. [ ] Open Notification Bell → tap new order notification → marks read and opens Admin Order Details.
16. [ ] Open **View on Maps** on Admin Order Details → opens Google Maps coordinates.
17. [ ] Test **Reject Order** → confirm rejection reason is required and saved to `AdminNote`.
18. [ ] Test **Accept Order → Preparing → Ready → Out for Delivery → Delivered** → verify customer Order Details timeline updates and Delivered order counts toward Completed Sales.
19. [ ] Verify Cancelled orders are excluded from Completed Sales and Pending orders appear separately as Pending Revenue.
20. [ ] Add/Edit a product (e.g. set prices for Achaar, Raita, Salad, Shami), upload an image, toggle availability off → verify customer menu shows "Unavailable" and prevents adding to cart.
21. [ ] Soft-delete a product → verify hidden from menu while historical `OrderItems` keep `ProductNameSnapshot` and `UnitPrice`.
22. [ ] Manage Customers → search, inspect customer order history, disable/enable account.
23. [ ] Admin Settings → update WhatsApp number, delivery fee, and categories; verify Customer Cart and WhatsApp flow reflect updated values.
