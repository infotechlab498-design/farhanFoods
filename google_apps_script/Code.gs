/**
 * FARHAN FOODS — Google Apps Script Backend (Google Sheets Database API)
 *
 * Security & Architecture:
 * 1. Never expose the Google Sheet publicly ("Restricted" sharing only).
 * 2. Deploy this script as a Web App ("Execute as: Me", "Who has access: Anyone").
 * 3. Configure Script Properties in Apps Script Project Settings:
 *    - SPREADSHEET_ID: The ID of your private Farhan Foods Google Sheet.
 *    - FIREBASE_WEB_API_KEY: Your Firebase project's Web API Key (used to verify Firebase ID tokens via identitytoolkit).
 *    - DRIVE_IMAGES_FOLDER_ID: (Optional) Google Drive folder ID for admin uploaded product images.
 *    - FCM_SERVER_KEY: (Optional) Legacy/Relay key if using push notifications, or configure FCM v1 trigger.
 * 4. Run `seedInitialData()` once from the Apps Script Editor to create all sheets and seed the initial Farhan Foods menu.
 * 5. Add your first admin Firebase UID to the `Admins` sheet manually (never allow self-registration as admin).
 */

var SHEETS = {
  PRODUCTS: 'Products',
  CUSTOMERS: 'Customers',
  ORDERS: 'Orders',
  ORDER_ITEMS: 'OrderItems',
  NOTIFICATIONS: 'Notifications',
  CATEGORIES: 'Categories',
  SETTINGS: 'Settings',
  ADMINS: 'Admins',
};

function doGet(e) {
  try {
    var params = (e && e.parameter) ? e.parameter : {};
    var action = (params.action || '').trim();
    return routeRequest_('GET', action, params, {});
  } catch (err) {
    return jsonResponse_(false, 500, 'Internal server error.', null, 'server-error');
  }
}

function doPost(e) {
  try {
    var rawBody = (e && e.postData && e.postData.contents) ? e.postData.contents : '{}';
    var body = JSON.parse(rawBody);
    var params = (e && e.parameter) ? e.parameter : {};
    var action = (body.action || params.action || '').trim();
    return routeRequest_('POST', action, params, body);
  } catch (err) {
    return jsonResponse_(false, 400, 'Invalid JSON request body.', null, 'bad-request');
  }
}

function routeRequest_(method, action, params, body) {
  // Public Read-Only Endpoints
  if (method === 'GET') {
    switch (action) {
      case 'getProducts':
        return handleGetProducts_(params);
      case 'getProductDetails':
        return handleGetProductDetails_(params);
      case 'getCategories':
        return handleGetCategories_(params);
      case 'getSettings':
        return handleGetSettings_();
    }
  }

  // All other actions require a verified Firebase ID Token
  var idToken = (body.idToken || params.idToken || '').trim();
  var authUser = verifyFirebaseIdToken_(idToken);
  if (!authUser) {
    return jsonResponse_(false, 401, 'Unauthorized. Please sign in again.', null, 'unauthorized');
  }

  if (method === 'GET') {
    switch (action) {
      case 'getUserProfile':
        return handleGetUserProfile_(authUser);
      case 'getMyOrders':
        return handleGetMyOrders_(authUser, params);
      case 'getOrderDetails':
        return handleGetOrderDetails_(authUser, params);
      case 'getAdminOrders':
        requireAdmin_(authUser.uid);
        return handleGetAdminOrders_(params);
      case 'getCustomers':
        requireAdmin_(authUser.uid);
        return handleGetCustomers_(params);
      case 'getCustomerOrders':
        requireAdmin_(authUser.uid);
        return handleGetCustomerOrders_(params);
      case 'getSalesReports':
        requireAdmin_(authUser.uid);
        return handleGetSalesReports_();
      case 'getNotifications':
        requireAdmin_(authUser.uid);
        return handleGetNotifications_();
      default:
        return jsonResponse_(false, 404, 'Unknown GET action: ' + action, null, 'not-found');
    }
  }

  if (method === 'POST') {
    switch (action) {
      case 'registerProfile':
        return handleRegisterProfile_(authUser, body);
      case 'updateProfile':
        return handleUpdateProfile_(authUser, body);
      case 'createOrder':
        return handleCreateOrder_(authUser, body);
      case 'markWhatsAppOpened':
        return handleMarkWhatsAppOpened_(authUser, body);

      // Admin-only POST endpoints (enforced server-side via Admins sheet)
      case 'updateOrderStatus':
        requireAdmin_(authUser.uid);
        return handleUpdateOrderStatus_(body);
      case 'createProduct':
        requireAdmin_(authUser.uid);
        return handleCreateProduct_(body);
      case 'updateProduct':
        requireAdmin_(authUser.uid);
        return handleUpdateProduct_(body);
      case 'updateProductAvailability':
        requireAdmin_(authUser.uid);
        return handleUpdateProductAvailability_(body);
      case 'softDeleteProduct':
        requireAdmin_(authUser.uid);
        return handleSoftDeleteProduct_(body);
      case 'uploadProductImage':
        requireAdmin_(authUser.uid);
        return handleUploadProductImage_(body);
      case 'setCustomerActive':
        requireAdmin_(authUser.uid);
        return handleSetCustomerActive_(body);
      case 'markNotificationRead':
        requireAdmin_(authUser.uid);
        return handleMarkNotificationRead_(body);
      case 'markAllNotificationsRead':
        requireAdmin_(authUser.uid);
        return handleMarkAllNotificationsRead_();
      case 'registerAdminFcmToken':
        requireAdmin_(authUser.uid);
        return handleRegisterAdminFcmToken_(authUser.uid, body);
      case 'updateSettings':
        requireAdmin_(authUser.uid);
        return handleUpdateSettings_(body);
      case 'saveCategory':
        requireAdmin_(authUser.uid);
        return handleSaveCategory_(body);
      case 'seedInitialData':
        requireAdmin_(authUser.uid);
        seedInitialData();
        return jsonResponse_(true, 200, 'Initial Farhan Foods menu seeded.', {});
      default:
        return jsonResponse_(false, 404, 'Unknown POST action: ' + action, null, 'not-found');
    }
  }

  return jsonResponse_(false, 405, 'Method not allowed.', null, 'method-not-allowed');
}

// ============================================================================
// AUTHENTICATION & AUTHORIZATION
// ============================================================================

function verifyFirebaseIdToken_(idToken) {
  if (!idToken) return null;
  var apiKey = PropertiesService.getScriptProperties().getProperty('FIREBASE_WEB_API_KEY');
  if (!apiKey) {
    throw new Error('FIREBASE_WEB_API_KEY Script Property is not configured.');
  }

  var url = 'https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=' + encodeURIComponent(apiKey);
  var res = UrlFetchApp.fetch(url, {
    method: 'post',
    contentType: 'application/json',
    payload: JSON.stringify({ idToken: idToken }),
    muteHttpExceptions: true,
  });

  if (res.getResponseCode() !== 200) {
    return null;
  }

  var data = JSON.parse(res.getContentText());
  if (!data.users || !data.users.length) {
    return null;
  }

  var user = data.users[0];
  if (user.disabled === true) {
    return null;
  }

  return {
    uid: user.localId,
    email: user.email || '',
    displayName: user.displayName || '',
  };
}

function isAdminUid_(uid) {
  if (!uid) return false;
  var rows = getRowsAsObjects_(SHEETS.ADMINS);
  for (var i = 0; i < rows.length; i++) {
    if (String(rows[i].AdminUID).trim() === String(uid).trim() && toBool_(rows[i].IsActive, true)) {
      return true;
    }
  }
  return false;
}

function requireAdmin_(uid) {
  if (!isAdminUid_(uid)) {
    throw { status: 403, message: 'Forbidden. Admin privileges required.', code: 'forbidden' };
  }
}

// ============================================================================
// USER PROFILE ENDPOINTS
// ============================================================================

function handleRegisterProfile_(authUser, body) {
  var lock = LockService.getScriptLock();
  lock.waitLock(15000);
  try {
    var sheet = getSheet_(SHEETS.CUSTOMERS);
    var rows = getRowsAsObjects_(SHEETS.CUSTOMERS);
    var now = new Date().toISOString();

    for (var i = 0; i < rows.length; i++) {
      if (String(rows[i].FirebaseUID).trim() === authUser.uid) {
        var existing = rows[i];
        existing.Role = isAdminUid_(authUser.uid) ? 'admin' : 'customer';
        return jsonResponse_(true, 200, 'Profile loaded.', existing);
      }
    }

    var customerId = 'CUST-' + String(rows.length + 1001);
    var name = String(body.name || authUser.displayName || 'Customer').trim();
    var email = String(authUser.email || body.email || '').trim();
    var phone = String(body.phone || '').trim();

    if (!name || !email) {
      return jsonResponse_(false, 400, 'Name and email are required.', null, 'validation-error');
    }

    sheet.appendRow([
      customerId,
      authUser.uid,
      name,
      email,
      phone,
      '',
      now,
      true,
    ]);

    return jsonResponse_(true, 201, 'Customer profile created.', {
      CustomerID: customerId,
      FirebaseUID: authUser.uid,
      Name: name,
      Email: email,
      Phone: phone,
      DefaultAddress: '',
      CreatedAt: now,
      IsActive: true,
      Role: isAdminUid_(authUser.uid) ? 'admin' : 'customer',
    });
  } finally {
    lock.releaseLock();
  }
}

function handleGetUserProfile_(authUser) {
  var rows = getRowsAsObjects_(SHEETS.CUSTOMERS);
  var isAdmin = isAdminUid_(authUser.uid);

  for (var i = 0; i < rows.length; i++) {
    if (String(rows[i].FirebaseUID).trim() === authUser.uid) {
      var profile = rows[i];
      profile.Role = isAdmin ? 'admin' : 'customer';
      return jsonResponse_(true, 200, 'Profile fetched.', profile);
    }
  }

  // If an admin signed in via Firebase Auth before a Customers row existed, auto-provision profile safely
  if (isAdmin) {
    return jsonResponse_(true, 200, 'Admin profile fetched.', {
      CustomerID: 'ADMIN-' + authUser.uid.substring(0, 6),
      FirebaseUID: authUser.uid,
      Name: authUser.displayName || 'Farhan Foods Admin',
      Email: authUser.email,
      Phone: '',
      DefaultAddress: '',
      CreatedAt: new Date().toISOString(),
      IsActive: true,
      Role: 'admin',
    });
  }

  return handleRegisterProfile_(authUser, { name: authUser.displayName, email: authUser.email });
}

function handleUpdateProfile_(authUser, body) {
  var sheet = getSheet_(SHEETS.CUSTOMERS);
  var data = sheet.getDataRange().getValues();
  var headers = data[0];
  var uidCol = headers.indexOf('FirebaseUID');
  var nameCol = headers.indexOf('Name');
  var phoneCol = headers.indexOf('Phone');
  var addrCol = headers.indexOf('DefaultAddress');

  for (var r = 1; r < data.length; r++) {
    if (String(data[r][uidCol]).trim() === authUser.uid) {
      if (body.name !== undefined) sheet.getRange(r + 1, nameCol + 1).setValue(String(body.name).trim());
      if (body.phone !== undefined) sheet.getRange(r + 1, phoneCol + 1).setValue(String(body.phone).trim());
      if (body.defaultAddress !== undefined) sheet.getRange(r + 1, addrCol + 1).setValue(String(body.defaultAddress).trim());
      return handleGetUserProfile_(authUser);
    }
  }

  return jsonResponse_(false, 404, 'Customer profile not found.', null, 'not-found');
}

// ============================================================================
// PRODUCTS, CATEGORIES & SETTINGS
// ============================================================================

function handleGetProducts_(params) {
  var includeInactive = String(params.includeInactive || '').toLowerCase() === 'true';
  if (includeInactive) {
    var authUser = verifyFirebaseIdToken_(params.idToken || '');
    if (!authUser || !isAdminUid_(authUser.uid)) {
      includeInactive = false;
    }
  }
  var rows = getRowsAsObjects_(SHEETS.PRODUCTS);
  var filtered = rows.filter(function (p) {
    return includeInactive ? true : toBool_(p.IsActive, true);
  });
  return jsonResponse_(true, 200, 'Products loaded.', filtered);
}

function handleGetProductDetails_(params) {
  var productId = String(params.productId || '').trim();
  if (!productId) {
    return jsonResponse_(false, 400, 'productId is required.', null, 'validation-error');
  }
  var rows = getRowsAsObjects_(SHEETS.PRODUCTS);
  for (var i = 0; i < rows.length; i++) {
    if (String(rows[i].ProductID).trim() === productId) {
      return jsonResponse_(true, 200, 'Product loaded.', rows[i]);
    }
  }
  return jsonResponse_(false, 404, 'Product not found.', null, 'not-found');
}

function handleGetCategories_(params) {
  var includeInactive = String(params.includeInactive || '').toLowerCase() === 'true';
  var rows = getRowsAsObjects_(SHEETS.CATEGORIES);
  var filtered = rows.filter(function (c) {
    return includeInactive ? true : toBool_(c.IsActive, true);
  });
  filtered.sort(function (a, b) {
    return Number(a.SortOrder || 0) - Number(b.SortOrder || 0);
  });
  return jsonResponse_(true, 200, 'Categories loaded.', filtered);
}

function handleGetSettings_() {
  var rows = getRowsAsObjects_(SHEETS.SETTINGS);
  var obj = {};
  for (var i = 0; i < rows.length; i++) {
    obj[rows[i].SettingKey] = rows[i].SettingValue;
  }
  return jsonResponse_(true, 200, 'Settings loaded.', obj);
}

// ============================================================================
// ORDERS (CUSTOMER + ADMIN)
// ============================================================================

function handleCreateOrder_(authUser, body) {
  var lock = LockService.getScriptLock();
  lock.waitLock(20000);
  try {
    var customerName = String(body.customerName || '').trim();
    var customerPhone = String(body.customerPhone || '').trim();
    var deliveryAddress = String(body.deliveryAddress || '').trim();
    var idempotencyKey = String(body.idempotencyKey || '').trim();
    var itemsInput = body.items || [];

    if (!customerName || !customerPhone || !deliveryAddress) {
      return jsonResponse_(false, 400, 'Customer name, phone, and delivery address are required.', null, 'validation-error');
    }
    if (!itemsInput.length) {
      return jsonResponse_(false, 400, 'Order must contain at least one item.', null, 'validation-error');
    }

    // Lookup customer record
    var customers = getRowsAsObjects_(SHEETS.CUSTOMERS);
    var customer = null;
    for (var c = 0; c < customers.length; c++) {
      if (String(customers[c].FirebaseUID).trim() === authUser.uid) {
        customer = customers[c];
        break;
      }
    }
    if (!customer) {
      return jsonResponse_(false, 400, 'Customer profile not found. Please re-sign in.', null, 'profile-missing');
    }
    if (!toBool_(customer.IsActive, true)) {
      return jsonResponse_(false, 403, 'Your customer account is disabled.', null, 'account-disabled');
    }

    // Idempotency check to prevent duplicate submissions
    var existingOrders = getRowsAsObjects_(SHEETS.ORDERS);
    if (idempotencyKey) {
      for (var o = 0; o < existingOrders.length; o++) {
        if (
          String(existingOrders[o].IdempotencyKey || '').trim() === idempotencyKey &&
          String(existingOrders[o].CustomerID).trim() === String(customer.CustomerID).trim()
        ) {
          var existingOrder = existingOrders[o];
          existingOrder.Items = getOrderItemsForOrder_(existingOrder.OrderID);
          return jsonResponse_(true, 200, 'Existing order returned.', existingOrder);
        }
      }
    }

    // Load products map for server-side price recalculation
    var products = getRowsAsObjects_(SHEETS.PRODUCTS);
    var productMap = {};
    for (var p = 0; p < products.length; p++) {
      productMap[String(products[p].ProductID).trim()] = products[p];
    }

    var subtotal = 0;
    var resolvedItems = [];

    for (var i = 0; i < itemsInput.length; i++) {
      var reqItem = itemsInput[i];
      var pid = String(reqItem.productId || '').trim();
      var portion = String(reqItem.portion || 'Half').trim();
      var qty = parseInt(reqItem.quantity, 10);

      if (!pid || isNaN(qty) || qty <= 0) {
        return jsonResponse_(false, 400, 'Invalid item or quantity in order.', null, 'validation-error');
      }

      var prod = productMap[pid];
      if (!prod || !toBool_(prod.IsActive, false) || !toBool_(prod.IsAvailable, false)) {
        return jsonResponse_(false, 400, 'A selected product is currently unavailable.', null, 'product-unavailable');
      }

      var unitPrice = portion.toLowerCase() === 'half' ? Number(prod.HalfPrice || 0) : Number(prod.FullPrice || 0);
      if (isNaN(unitPrice) || unitPrice <= 0) {
        return jsonResponse_(false, 400, 'Selected portion price is not configured for ' + prod.Name + '.', null, 'invalid-price');
      }

      var lineTotal = unitPrice * qty;
      subtotal += lineTotal;
      resolvedItems.push({
        ProductID: pid,
        ProductNameSnapshot: prod.Name,
        Portion: portion.toLowerCase() === 'half' ? 'Half' : 'Full',
        Quantity: qty,
        UnitPrice: unitPrice,
        ItemTotal: lineTotal,
      });
    }

    // Delivery Fee from Settings sheet
    var settingsRows = getRowsAsObjects_(SHEETS.SETTINGS);
    var deliveryFee = 50;
    for (var s = 0; s < settingsRows.length; s++) {
      if (settingsRows[s].SettingKey === 'DeliveryFee') {
        deliveryFee = Number(settingsRows[s].SettingValue || 0);
        break;
      }
    }
    var grandTotal = subtotal + deliveryFee;

    // Generate unique OrderID (FF-10001+)
    var nextNumber = 10001 + existingOrders.length;
    var orderId = 'FF-' + String(nextNumber);
    var now = new Date().toISOString();
    var lat = body.latitude !== undefined && body.latitude !== null ? body.latitude : '';
    var lng = body.longitude !== undefined && body.longitude !== null ? body.longitude : '';

    var ordersSheet = getSheet_(SHEETS.ORDERS);
    ordersSheet.appendRow([
      orderId,
      customer.CustomerID,
      customerName,
      customerPhone,
      now,
      deliveryAddress,
      lat,
      lng,
      subtotal,
      deliveryFee,
      grandTotal,
      'Pending',
      'Not Sent',
      '',
      idempotencyKey,
      now,
      now,
    ]);

    var orderItemsSheet = getSheet_(SHEETS.ORDER_ITEMS);
    var savedItems = [];
    for (var k = 0; k < resolvedItems.length; k++) {
      var item = resolvedItems[k];
      var orderItemId = orderId + '-ITEM-' + (k + 1);
      orderItemsSheet.appendRow([
        orderItemId,
        orderId,
        item.ProductID,
        item.ProductNameSnapshot,
        item.Portion,
        item.Quantity,
        item.UnitPrice,
        item.ItemTotal,
      ]);
      savedItems.push({
        OrderItemID: orderItemId,
        OrderID: orderId,
        ProductID: item.ProductID,
        ProductNameSnapshot: item.ProductNameSnapshot,
        Portion: item.Portion,
        Quantity: item.Quantity,
        UnitPrice: item.UnitPrice,
        ItemTotal: item.ItemTotal,
      });
    }

    // Create Admin Notification record
    var notifSheet = getSheet_(SHEETS.NOTIFICATIONS);
    var notifId = 'NOTIF-' + Date.now();
    var notifTitle = 'New Order Received!';
    var notifMsg = 'Order ID: ' + orderId + ' · ' + customerName + ' · Rs. ' + grandTotal;
    notifSheet.appendRow([
      notifId,
      orderId,
      notifTitle,
      notifMsg,
      now,
      false,
      '',
    ]);

    // Optional FCM push notification (does not expose address/phone on lock screen)
    sendAdminPushNotification_(orderId, grandTotal);

    return jsonResponse_(true, 201, 'Order created successfully.', {
      OrderID: orderId,
      CustomerID: customer.CustomerID,
      CustomerName: customerName,
      CustomerPhone: customerPhone,
      OrderDate: now,
      DeliveryAddress: deliveryAddress,
      Latitude: lat === '' ? null : Number(lat),
      Longitude: lng === '' ? null : Number(lng),
      Subtotal: subtotal,
      DeliveryFee: deliveryFee,
      Total: grandTotal,
      Status: 'Pending',
      WhatsAppConfirmationStatus: 'Not Sent',
      AdminNote: '',
      Items: savedItems,
      CreatedAt: now,
      UpdatedAt: now,
    });
  } finally {
    lock.releaseLock();
  }
}

function handleGetMyOrders_(authUser, params) {
  var customer = findCustomerByUid_(authUser.uid);
  if (!customer) {
    return jsonResponse_(true, 200, 'No orders yet.', []);
  }
  var statusFilter = String(params.status || '').trim().toLowerCase();
  var orders = getRowsAsObjects_(SHEETS.ORDERS).filter(function (o) {
    var own = String(o.CustomerID).trim() === String(customer.CustomerID).trim();
    if (!own) return false;
    if (statusFilter && statusFilter !== 'all') {
      return String(o.Status).toLowerCase() === statusFilter;
    }
    return true;
  });

  orders.sort(function (a, b) {
    return new Date(b.CreatedAt).getTime() - new Date(a.CreatedAt).getTime();
  });

  var page = Math.max(1, parseInt(params.page || '1', 10));
  var limit = Math.min(100, Math.max(1, parseInt(params.limit || '25', 10)));
  var paged = orders.slice((page - 1) * limit, page * limit);
  attachItemsToOrders_(paged);

  return jsonResponse_(true, 200, 'Customer orders loaded.', paged);
}

function handleGetOrderDetails_(authUser, params) {
  var orderId = String(params.orderId || '').trim();
  if (!orderId) {
    return jsonResponse_(false, 400, 'orderId is required.', null, 'validation-error');
  }
  var orders = getRowsAsObjects_(SHEETS.ORDERS);
  var found = null;
  for (var i = 0; i < orders.length; i++) {
    if (String(orders[i].OrderID).trim() === orderId) {
      found = orders[i];
      break;
    }
  }
  if (!found) {
    return jsonResponse_(false, 404, 'Order not found.', null, 'not-found');
  }

  // Only owner or admin may view order details
  if (!isAdminUid_(authUser.uid)) {
    var customer = findCustomerByUid_(authUser.uid);
    if (!customer || String(found.CustomerID).trim() !== String(customer.CustomerID).trim()) {
      return jsonResponse_(false, 403, 'Forbidden.', null, 'forbidden');
    }
  }

  found.Items = getOrderItemsForOrder_(orderId);
  return jsonResponse_(true, 200, 'Order details loaded.', found);
}

function handleMarkWhatsAppOpened_(authUser, body) {
  var orderId = String(body.orderId || '').trim();
  if (!orderId) return jsonResponse_(false, 400, 'orderId is required.', null, 'validation-error');

  var customer = findCustomerByUid_(authUser.uid);
  var sheet = getSheet_(SHEETS.ORDERS);
  var data = sheet.getDataRange().getValues();
  var headers = data[0];
  var idCol = headers.indexOf('OrderID');
  var custCol = headers.indexOf('CustomerID');
  var waCol = headers.indexOf('WhatsAppConfirmationStatus');
  var updCol = headers.indexOf('UpdatedAt');

  for (var r = 1; r < data.length; r++) {
    if (String(data[r][idCol]).trim() === orderId) {
      if (!isAdminUid_(authUser.uid) && (!customer || String(data[r][custCol]).trim() !== String(customer.CustomerID).trim())) {
        return jsonResponse_(false, 403, 'Forbidden.', null, 'forbidden');
      }
      var currentWa = String(data[r][waCol] || '');
      // Never downgrade an already Confirmed order
      if (currentWa !== 'Confirmed') {
        sheet.getRange(r + 1, waCol + 1).setValue('Opened by Customer');
        sheet.getRange(r + 1, updCol + 1).setValue(new Date().toISOString());
      }
      return jsonResponse_(true, 200, 'WhatsApp launch recorded.', {});
    }
  }
  return jsonResponse_(false, 404, 'Order not found.', null, 'not-found');
}

function handleGetAdminOrders_(params) {
  var statusFilter = String(params.status || '').trim().toLowerCase();
  var orders = getRowsAsObjects_(SHEETS.ORDERS);
  if (statusFilter && statusFilter !== 'all') {
    orders = orders.filter(function (o) {
      return String(o.Status).toLowerCase() === statusFilter;
    });
  }
  orders.sort(function (a, b) {
    return new Date(b.CreatedAt).getTime() - new Date(a.CreatedAt).getTime();
  });

  var page = Math.max(1, parseInt(params.page || '1', 10));
  var limit = Math.min(200, Math.max(1, parseInt(params.limit || '50', 10)));
  var paged = orders.slice((page - 1) * limit, page * limit);
  attachItemsToOrders_(paged);
  return jsonResponse_(true, 200, 'Admin orders loaded.', paged);
}

function handleUpdateOrderStatus_(body) {
  var orderId = String(body.orderId || '').trim();
  var newStatus = String(body.status || '').trim();
  if (!orderId || !newStatus) {
    return jsonResponse_(false, 400, 'orderId and status are required.', null, 'validation-error');
  }

  var sheet = getSheet_(SHEETS.ORDERS);
  var data = sheet.getDataRange().getValues();
  var headers = data[0];
  var idCol = headers.indexOf('OrderID');
  var statusCol = headers.indexOf('Status');
  var noteCol = headers.indexOf('AdminNote');
  var waCol = headers.indexOf('WhatsAppConfirmationStatus');
  var updCol = headers.indexOf('UpdatedAt');

  for (var r = 1; r < data.length; r++) {
    if (String(data[r][idCol]).trim() === orderId) {
      sheet.getRange(r + 1, statusCol + 1).setValue(newStatus);
      if (body.adminNote !== undefined) {
        sheet.getRange(r + 1, noteCol + 1).setValue(String(body.adminNote).trim());
      }
      if (body.whatsappConfirmationStatus !== undefined) {
        sheet.getRange(r + 1, waCol + 1).setValue(String(body.whatsappConfirmationStatus).trim());
      }
      sheet.getRange(r + 1, updCol + 1).setValue(new Date().toISOString());

      var updatedRows = getRowsAsObjects_(SHEETS.ORDERS).filter(function (o) {
        return String(o.OrderID).trim() === orderId;
      });
      var orderObj = updatedRows[0];
      orderObj.Items = getOrderItemsForOrder_(orderId);
      return jsonResponse_(true, 200, 'Order updated.', orderObj);
    }
  }
  return jsonResponse_(false, 404, 'Order not found.', null, 'not-found');
}

// ============================================================================
// ADMIN PRODUCT CRUD
// ============================================================================

function handleCreateProduct_(body) {
  var name = String(body.name || '').trim();
  var halfPrice = Number(body.halfPrice || 0);
  var fullPrice = Number(body.fullPrice || 0);
  if (!name || (halfPrice <= 0 && fullPrice <= 0)) {
    return jsonResponse_(false, 400, 'Product name and valid price are required.', null, 'validation-error');
  }

  var sheet = getSheet_(SHEETS.PRODUCTS);
  var existing = getRowsAsObjects_(SHEETS.PRODUCTS);
  var productId = 'PROD-' + String(1001 + existing.length);
  var now = new Date().toISOString();

  sheet.appendRow([
    productId,
    name,
    String(body.description || '').trim(),
    String(body.category || 'Desi Food').trim(),
    String(body.imageUrl || '').trim(),
    halfPrice,
    fullPrice,
    body.isActive !== false,
    body.isAvailable !== false,
    body.isFeatured === true,
    now,
    now,
  ]);

  return jsonResponse_(true, 201, 'Product created.', {
    ProductID: productId,
    Name: name,
    Description: String(body.description || '').trim(),
    Category: String(body.category || 'Desi Food').trim(),
    ImageURL: String(body.imageUrl || '').trim(),
    HalfPrice: halfPrice,
    FullPrice: fullPrice,
    IsActive: body.isActive !== false,
    IsAvailable: body.isAvailable !== false,
    IsFeatured: body.isFeatured === true,
    CreatedAt: now,
    UpdatedAt: now,
  });
}

function handleUpdateProduct_(body) {
  var productId = String(body.productId || '').trim();
  if (!productId) return jsonResponse_(false, 400, 'productId is required.', null, 'validation-error');

  var sheet = getSheet_(SHEETS.PRODUCTS);
  var data = sheet.getDataRange().getValues();
  var h = data[0];
  var idCol = h.indexOf('ProductID');

  for (var r = 1; r < data.length; r++) {
    if (String(data[r][idCol]).trim() === productId) {
      var now = new Date().toISOString();
      sheet.getRange(r + 1, h.indexOf('Name') + 1).setValue(String(body.name || '').trim());
      sheet.getRange(r + 1, h.indexOf('Description') + 1).setValue(String(body.description || '').trim());
      sheet.getRange(r + 1, h.indexOf('Category') + 1).setValue(String(body.category || 'Desi Food').trim());
      sheet.getRange(r + 1, h.indexOf('ImageURL') + 1).setValue(String(body.imageUrl || '').trim());
      sheet.getRange(r + 1, h.indexOf('HalfPrice') + 1).setValue(Number(body.halfPrice || 0));
      sheet.getRange(r + 1, h.indexOf('FullPrice') + 1).setValue(Number(body.fullPrice || 0));
      sheet.getRange(r + 1, h.indexOf('IsActive') + 1).setValue(body.isActive !== false);
      sheet.getRange(r + 1, h.indexOf('IsAvailable') + 1).setValue(body.isAvailable !== false);
      sheet.getRange(r + 1, h.indexOf('IsFeatured') + 1).setValue(body.isFeatured === true);
      sheet.getRange(r + 1, h.indexOf('UpdatedAt') + 1).setValue(now);

      var updated = getRowsAsObjects_(SHEETS.PRODUCTS).filter(function (p) {
        return String(p.ProductID).trim() === productId;
      })[0];
      return jsonResponse_(true, 200, 'Product updated.', updated);
    }
  }
  return jsonResponse_(false, 404, 'Product not found.', null, 'not-found');
}

function handleUpdateProductAvailability_(body) {
  var productId = String(body.productId || '').trim();
  var sheet = getSheet_(SHEETS.PRODUCTS);
  var data = sheet.getDataRange().getValues();
  var h = data[0];
  var idCol = h.indexOf('ProductID');

  for (var r = 1; r < data.length; r++) {
    if (String(data[r][idCol]).trim() === productId) {
      if (body.isAvailable !== undefined) {
        sheet.getRange(r + 1, h.indexOf('IsAvailable') + 1).setValue(Boolean(body.isAvailable));
      }
      if (body.isActive !== undefined) {
        sheet.getRange(r + 1, h.indexOf('IsActive') + 1).setValue(Boolean(body.isActive));
      }
      sheet.getRange(r + 1, h.indexOf('UpdatedAt') + 1).setValue(new Date().toISOString());
      return jsonResponse_(true, 200, 'Product availability updated.', {});
    }
  }
  return jsonResponse_(false, 404, 'Product not found.', null, 'not-found');
}

function handleSoftDeleteProduct_(body) {
  // Always soft delete so historical order snapshots remain intact
  return handleUpdateProductAvailability_({
    productId: body.productId,
    isActive: false,
    isAvailable: false,
  });
}

function handleUploadProductImage_(body) {
  var base64Data = String(body.base64Data || '').trim();
  var fileName = String(body.fileName || ('dish_' + Date.now() + '.jpg')).trim();
  var mimeType = String(body.mimeType || 'image/jpeg').trim();
  if (!base64Data) {
    return jsonResponse_(false, 400, 'Image data is required.', null, 'validation-error');
  }

  var decoded = Utilities.base64Decode(base64Data);
  var blob = Utilities.newBlob(decoded, mimeType, fileName);

  var folderId = PropertiesService.getScriptProperties().getProperty('DRIVE_IMAGES_FOLDER_ID');
  var folder;
  if (folderId) {
    folder = DriveApp.getFolderById(folderId);
  } else {
    var iter = DriveApp.getFoldersByName('FarhanFoods_ProductImages');
    folder = iter.hasNext() ? iter.next() : DriveApp.createFolder('FarhanFoods_ProductImages');
  }

  var file = folder.createFile(blob);
  file.setSharing(DriveApp.Access.ANYONE_WITH_LINK, DriveApp.Permission.VIEW);
  var imageUrl = 'https://drive.google.com/uc?export=view&id=' + file.getId();

  return jsonResponse_(true, 201, 'Image uploaded.', { imageUrl: imageUrl });
}

// ============================================================================
// CUSTOMERS, NOTIFICATIONS, REPORTS & SETTINGS
// ============================================================================

function handleGetCustomers_(params) {
  var search = String(params.search || '').trim().toLowerCase();
  var customers = getRowsAsObjects_(SHEETS.CUSTOMERS);
  var orders = getRowsAsObjects_(SHEETS.ORDERS);

  var statsByCust = {};
  for (var i = 0; i < orders.length; i++) {
    var o = orders[i];
    var cid = String(o.CustomerID).trim();
    if (!statsByCust[cid]) statsByCust[cid] = { count: 0, spent: 0 };
    statsByCust[cid].count += 1;
    if (String(o.Status).toLowerCase() === 'delivered') {
      statsByCust[cid].spent += Number(o.Total || 0);
    }
  }

  var enriched = customers.map(function (c) {
    var st = statsByCust[String(c.CustomerID).trim()] || { count: 0, spent: 0 };
    c.TotalOrders = st.count;
    c.TotalSpending = st.spent;
    return c;
  }).filter(function (c) {
    if (!search) return true;
    return (
      String(c.Name).toLowerCase().indexOf(search) !== -1 ||
      String(c.Email).toLowerCase().indexOf(search) !== -1 ||
      String(c.Phone).toLowerCase().indexOf(search) !== -1
    );
  });

  return jsonResponse_(true, 200, 'Customers loaded.', enriched);
}

function handleGetCustomerOrders_(params) {
  var customerId = String(params.customerId || '').trim();
  var orders = getRowsAsObjects_(SHEETS.ORDERS).filter(function (o) {
    return String(o.CustomerID).trim() === customerId;
  });
  orders.sort(function (a, b) {
    return new Date(b.CreatedAt).getTime() - new Date(a.CreatedAt).getTime();
  });
  attachItemsToOrders_(orders);
  return jsonResponse_(true, 200, 'Customer order history loaded.', orders);
}

function handleSetCustomerActive_(body) {
  var customerId = String(body.customerId || '').trim();
  var isActive = Boolean(body.isActive);
  var sheet = getSheet_(SHEETS.CUSTOMERS);
  var data = sheet.getDataRange().getValues();
  var h = data[0];
  var idCol = h.indexOf('CustomerID');
  var actCol = h.indexOf('IsActive');

  for (var r = 1; r < data.length; r++) {
    if (String(data[r][idCol]).trim() === customerId) {
      sheet.getRange(r + 1, actCol + 1).setValue(isActive);
      return jsonResponse_(true, 200, 'Customer status updated.', {});
    }
  }
  return jsonResponse_(false, 404, 'Customer not found.', null, 'not-found');
}

function handleGetNotifications_() {
  var rows = getRowsAsObjects_(SHEETS.NOTIFICATIONS);
  rows.sort(function (a, b) {
    return new Date(b.CreatedAt).getTime() - new Date(a.CreatedAt).getTime();
  });
  return jsonResponse_(true, 200, 'Notifications loaded.', rows.slice(0, 50));
}

function handleMarkNotificationRead_(body) {
  var notifId = String(body.notificationId || '').trim();
  var sheet = getSheet_(SHEETS.NOTIFICATIONS);
  var data = sheet.getDataRange().getValues();
  var h = data[0];
  var idCol = h.indexOf('NotificationID');
  var readCol = h.indexOf('IsRead');

  for (var r = 1; r < data.length; r++) {
    if (String(data[r][idCol]).trim() === notifId) {
      sheet.getRange(r + 1, readCol + 1).setValue(true);
      return jsonResponse_(true, 200, 'Notification marked read.', {});
    }
  }
  return jsonResponse_(false, 404, 'Notification not found.', null, 'not-found');
}

function handleMarkAllNotificationsRead_() {
  var sheet = getSheet_(SHEETS.NOTIFICATIONS);
  var data = sheet.getDataRange().getValues();
  var readCol = data[0].indexOf('IsRead');
  for (var r = 1; r < data.length; r++) {
    sheet.getRange(r + 1, readCol + 1).setValue(true);
  }
  return jsonResponse_(true, 200, 'All notifications marked read.', {});
}

function handleRegisterAdminFcmToken_(adminUid, body) {
  var token = String(body.fcmToken || '').trim();
  if (!token) return jsonResponse_(false, 400, 'fcmToken is required.', null, 'validation-error');
  var sheet = getSheet_(SHEETS.ADMINS);
  var data = sheet.getDataRange().getValues();
  var h = data[0];
  var uidCol = h.indexOf('AdminUID');
  var fcmCol = h.indexOf('FcmToken');

  for (var r = 1; r < data.length; r++) {
    if (String(data[r][uidCol]).trim() === adminUid) {
      sheet.getRange(r + 1, fcmCol + 1).setValue(token);
      return jsonResponse_(true, 200, 'FCM token registered.', {});
    }
  }
  return jsonResponse_(false, 404, 'Admin record not found.', null, 'not-found');
}

function handleGetSalesReports_() {
  var orders = getRowsAsObjects_(SHEETS.ORDERS);
  var orderItems = getRowsAsObjects_(SHEETS.ORDER_ITEMS);
  var customers = getRowsAsObjects_(SHEETS.CUSTOMERS);

  var now = new Date();
  var todayStart = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
  var weekStart = todayStart - (6 * 24 * 60 * 60 * 1000);
  var monthStart = new Date(now.getFullYear(), now.getMonth(), 1).getTime();

  var totalOrders = orders.length;
  var todaysOrders = 0;
  var pendingOrders = 0;
  var acceptedOrders = 0;
  var completedOrders = 0;
  var cancelledOrders = 0;

  var todaysSales = 0;
  var weeklySales = 0;
  var monthlySales = 0;
  var totalSales = 0;
  var pendingRevenue = 0;

  var deliveredOrderIds = {};
  var dayBuckets = {};
  var dayLabels = [];
  for (var d = 6; d >= 0; d--) {
    var dt = new Date(todayStart - d * 24 * 60 * 60 * 1000);
    var key = Utilities.formatDate(dt, Session.getScriptTimeZone(), 'yyyy-MM-dd');
    var label = Utilities.formatDate(dt, Session.getScriptTimeZone(), 'EEE');
    dayBuckets[key] = { label: label, amount: 0, orderCount: 0 };
    dayLabels.push(key);
  }

  for (var i = 0; i < orders.length; i++) {
    var o = orders[i];
    var status = String(o.Status || '').toLowerCase();
    var total = Number(o.Total || 0);
    var createdMs = new Date(o.CreatedAt).getTime();

    if (createdMs >= todayStart) todaysOrders += 1;
    if (status === 'pending') pendingOrders += 1;
    if (status === 'accepted') acceptedOrders += 1;
    if (status === 'cancelled') cancelledOrders += 1;

    if (status === 'delivered') {
      completedOrders += 1;
      totalSales += total;
      deliveredOrderIds[String(o.OrderID).trim()] = true;

      if (createdMs >= todayStart) todaysSales += total;
      if (createdMs >= weekStart) weeklySales += total;
      if (createdMs >= monthStart) monthlySales += total;

      var dayKey = Utilities.formatDate(new Date(createdMs), Session.getScriptTimeZone(), 'yyyy-MM-dd');
      if (dayBuckets[dayKey]) {
        dayBuckets[dayKey].amount += total;
        dayBuckets[dayKey].orderCount += 1;
      }
    } else if (status !== 'cancelled') {
      pendingRevenue += total;
    }
  }

  // Popular products computed from Delivered orders only
  var productStatsMap = {};
  for (var j = 0; j < orderItems.length; j++) {
    var it = orderItems[j];
    if (!deliveredOrderIds[String(it.OrderID).trim()]) continue;
    var pid = String(it.ProductID).trim();
    if (!productStatsMap[pid]) {
      productStatsMap[pid] = {
        productId: pid,
        productName: it.ProductNameSnapshot,
        quantitySold: 0,
        revenue: 0,
      };
    }
    productStatsMap[pid].quantitySold += Number(it.Quantity || 0);
    productStatsMap[pid].revenue += Number(it.ItemTotal || 0);
  }

  var popularProducts = Object.keys(productStatsMap).map(function (k) {
    return productStatsMap[k];
  });
  popularProducts.sort(function (a, b) {
    return b.quantitySold - a.quantitySold;
  });

  var salesOverview = dayLabels.map(function (k) {
    return dayBuckets[k];
  });

  var avgOrderValue = completedOrders > 0 ? (totalSales / completedOrders) : 0;

  return jsonResponse_(true, 200, 'Sales reports computed.', {
    totalOrders: totalOrders,
    todaysOrders: todaysOrders,
    pendingOrders: pendingOrders,
    acceptedOrders: acceptedOrders,
    completedOrders: completedOrders,
    cancelledOrders: cancelledOrders,
    totalCustomers: customers.length,
    todaysSales: todaysSales,
    weeklySales: weeklySales,
    monthlySales: monthlySales,
    totalSales: totalSales,
    pendingRevenue: pendingRevenue,
    averageOrderValue: avgOrderValue,
    salesOverview: salesOverview,
    popularProducts: popularProducts,
  });
}

function handleUpdateSettings_(body) {
  var sheet = getSheet_(SHEETS.SETTINGS);
  var data = sheet.getDataRange().getValues();
  var now = new Date().toISOString();

  var keys = [
    'RestaurantName',
    'WhatsAppNumber',
    'DeliveryFee',
    'RestaurantAddress',
    'BusinessHours',
    'Currency',
    'PrivacyPolicy',
    'TermsAndConditions',
  ];

  for (var k = 0; k < keys.length; k++) {
    var key = keys[k];
    if (body[key] === undefined) continue;
    var updated = false;
    for (var r = 1; r < data.length; r++) {
      if (String(data[r][0]).trim() === key) {
        sheet.getRange(r + 1, 2).setValue(body[key]);
        sheet.getRange(r + 1, 3).setValue(now);
        updated = true;
        break;
      }
    }
    if (!updated) {
      sheet.appendRow([key, body[key], now]);
    }
  }
  return handleGetSettings_();
}

function handleSaveCategory_(body) {
  var name = String(body.categoryName || '').trim();
  if (!name) return jsonResponse_(false, 400, 'Category name is required.', null, 'validation-error');

  var sheet = getSheet_(SHEETS.CATEGORIES);
  var data = sheet.getDataRange().getValues();
  var categoryId = String(body.categoryId || '').trim();

  if (categoryId) {
    for (var r = 1; r < data.length; r++) {
      if (String(data[r][0]).trim() === categoryId) {
        sheet.getRange(r + 1, 2).setValue(name);
        sheet.getRange(r + 1, 3).setValue(String(body.imageUrl || '').trim());
        sheet.getRange(r + 1, 4).setValue(body.isActive !== false);
        sheet.getRange(r + 1, 5).setValue(Number(body.sortOrder || 0));
        return jsonResponse_(true, 200, 'Category updated.', {
          CategoryID: categoryId,
          CategoryName: name,
          ImageURL: String(body.imageUrl || '').trim(),
          IsActive: body.isActive !== false,
          SortOrder: Number(body.sortOrder || 0),
        });
      }
    }
  }

  var newId = 'CAT-' + String(data.length + 100);
  sheet.appendRow([
    newId,
    name,
    String(body.imageUrl || '').trim(),
    body.isActive !== false,
    Number(body.sortOrder || data.length),
  ]);
  return jsonResponse_(true, 201, 'Category created.', {
    CategoryID: newId,
    CategoryName: name,
    ImageURL: String(body.imageUrl || '').trim(),
    IsActive: body.isActive !== false,
    SortOrder: Number(body.sortOrder || data.length),
  });
}

// ============================================================================
// INITIAL DATABASE SCHEMA & MENU SEEDING
// ============================================================================

function seedInitialData() {
  var ss = getSpreadsheet_();
  ensureSheet_(ss, SHEETS.PRODUCTS, [
    'ProductID', 'Name', 'Description', 'Category', 'ImageURL',
    'HalfPrice', 'FullPrice', 'IsActive', 'IsAvailable', 'IsFeatured',
    'CreatedAt', 'UpdatedAt',
  ]);
  ensureSheet_(ss, SHEETS.CUSTOMERS, [
    'CustomerID', 'FirebaseUID', 'Name', 'Email', 'Phone',
    'DefaultAddress', 'CreatedAt', 'IsActive',
  ]);
  ensureSheet_(ss, SHEETS.ORDERS, [
    'OrderID', 'CustomerID', 'CustomerName', 'CustomerPhone', 'OrderDate',
    'DeliveryAddress', 'Latitude', 'Longitude', 'Subtotal', 'DeliveryFee',
    'Total', 'Status', 'WhatsAppConfirmationStatus', 'AdminNote',
    'IdempotencyKey', 'CreatedAt', 'UpdatedAt',
  ]);
  ensureSheet_(ss, SHEETS.ORDER_ITEMS, [
    'OrderItemID', 'OrderID', 'ProductID', 'ProductNameSnapshot',
    'Portion', 'Quantity', 'UnitPrice', 'ItemTotal',
  ]);
  ensureSheet_(ss, SHEETS.NOTIFICATIONS, [
    'NotificationID', 'OrderID', 'Title', 'Message', 'CreatedAt', 'IsRead', 'AdminUID',
  ]);
  ensureSheet_(ss, SHEETS.CATEGORIES, [
    'CategoryID', 'CategoryName', 'ImageURL', 'IsActive', 'SortOrder',
  ]);
  ensureSheet_(ss, SHEETS.SETTINGS, [
    'SettingKey', 'SettingValue', 'UpdatedAt',
  ]);
  ensureSheet_(ss, SHEETS.ADMINS, [
    'AdminUID', 'Email', 'Name', 'FcmToken', 'IsActive', 'CreatedAt',
  ]);

  var catSheet = getSheet_(SHEETS.CATEGORIES);
  if (catSheet.getLastRow() <= 1) {
    var categories = [
      ['CAT-1', 'Breakfast', '', true, 1],
      ['CAT-2', 'Desi Food', '', true, 2],
      ['CAT-3', 'Curry', '', true, 3],
      ['CAT-4', 'Rice', '', true, 4],
      ['CAT-5', 'Sides', '', true, 5],
      ['CAT-6', 'Extras', '', true, 6],
    ];
    categories.forEach(function (row) { catSheet.appendRow(row); });
  }

  var prodSheet = getSheet_(SHEETS.PRODUCTS);
  if (prodSheet.getLastRow() <= 1) {
    var now = new Date().toISOString();
    var initialProducts = [
      ['PROD-1001', 'Paya', 'Slow-cooked traditional Pakistani paya with rich aromatic gravy.', 'Breakfast', '', 600, 1000, true, true, true, now, now],
      ['PROD-1002', 'Anda Chany', 'Classic Lahore-style spiced chickpeas served with boiled egg.', 'Breakfast', '', 180, 280, true, true, true, now, now],
      ['PROD-1003', 'Kofta Chany', 'Tender spiced meatballs simmered in flavorful chany masala.', 'Curry', '', 180, 300, true, true, true, now, now],
      ['PROD-1004', 'Nehari', 'Rich slow-braised beef nehari finished with ginger and traditional spices.', 'Desi Food', '', 450, 700, true, true, true, now, now],
      ['PROD-1005', 'Fry Chany', 'Sauteed spiced chickpeas cooked in rich desi ghee.', 'Breakfast', '', 150, 270, true, true, false, now, now],
      ['PROD-1006', 'Daal', 'Comforting home-style tempered lentils with roasted garlic tarka.', 'Curry', '', 150, 250, true, true, false, now, now],
      ['PROD-1007', 'Daal Chawal', 'Steamed basmati rice served with flavorful Pakistani daal.', 'Rice', '', 150, 250, true, true, true, now, now],
      // Additional menu items (prices configurable in Admin Dashboard; unavailable until priced by admin)
      ['PROD-1008', 'Achaar', 'Traditional tangy Pakistani mixed pickle.', 'Sides', '', 0, 0, true, false, false, now, now],
      ['PROD-1009', 'Raita', 'Fresh chilled mint and cumin yogurt raita.', 'Sides', '', 0, 0, true, false, false, now, now],
      ['PROD-1010', 'Salad', 'Freshly sliced cucumber, tomato, and onion kachumber salad.', 'Sides', '', 0, 0, true, false, false, now, now],
      ['PROD-1011', 'Shami', 'Crispy pan-seared spiced minced meat and lentil shami kabab.', 'Extras', '', 0, 0, true, false, false, now, now],
    ];
    initialProducts.forEach(function (row) { prodSheet.appendRow(row); });
  }

  var settingsSheet = getSheet_(SHEETS.SETTINGS);
  if (settingsSheet.getLastRow() <= 1) {
    var nowS = new Date().toISOString();
    var defaultSettings = [
      ['RestaurantName', 'Farhan Foods', nowS],
      ['WhatsAppNumber', '', nowS],
      ['DeliveryFee', 50, nowS],
      ['RestaurantAddress', 'Farhan Foods Main Kitchen', nowS],
      ['BusinessHours', '07:00 AM - 11:30 PM', nowS],
      ['Currency', 'Rs.', nowS],
      ['PrivacyPolicy', 'Farhan Foods uses your contact and delivery information solely to fulfill food orders.', nowS],
      ['TermsAndConditions', 'All prices are in Pakistani Rupees (Rs.). Restaurant confirmation finalizes delivery timelines.', nowS],
    ];
    defaultSettings.forEach(function (row) { settingsSheet.appendRow(row); });
  }
}

// ============================================================================
// HELPERS
// ============================================================================

function getSpreadsheet_() {
  var id = PropertiesService.getScriptProperties().getProperty('SPREADSHEET_ID');
  if (id) {
    return SpreadsheetApp.openById(id);
  }
  return SpreadsheetApp.getActiveSpreadsheet();
}

function getSheet_(name) {
  var ss = getSpreadsheet_();
  var sheet = ss.getSheetByName(name);
  if (!sheet) {
    throw new Error('Sheet not found: ' + name + '. Run seedInitialData() first.');
  }
  return sheet;
}

function ensureSheet_(ss, name, headers) {
  var sheet = ss.getSheetByName(name);
  if (!sheet) {
    sheet = ss.insertSheet(name);
    sheet.appendRow(headers);
    sheet.setFrozenRows(1);
  }
  return sheet;
}

function getRowsAsObjects_(sheetName) {
  var sheet = getSheet_(sheetName);
  var values = sheet.getDataRange().getValues();
  if (values.length <= 1) return [];
  var headers = values[0];
  var list = [];
  for (var r = 1; r < values.length; r++) {
    var obj = {};
    for (var c = 0; c < headers.length; c++) {
      obj[headers[c]] = values[r][c];
    }
    list.push(obj);
  }
  return list;
}

function findCustomerByUid_(uid) {
  var rows = getRowsAsObjects_(SHEETS.CUSTOMERS);
  for (var i = 0; i < rows.length; i++) {
    if (String(rows[i].FirebaseUID).trim() === String(uid).trim()) {
      return rows[i];
    }
  }
  return null;
}

function getOrderItemsForOrder_(orderId) {
  return getRowsAsObjects_(SHEETS.ORDER_ITEMS).filter(function (it) {
    return String(it.OrderID).trim() === String(orderId).trim();
  });
}

function attachItemsToOrders_(orders) {
  var allItems = getRowsAsObjects_(SHEETS.ORDER_ITEMS);
  var byOrder = {};
  for (var i = 0; i < allItems.length; i++) {
    var oid = String(allItems[i].OrderID).trim();
    if (!byOrder[oid]) byOrder[oid] = [];
    byOrder[oid].push(allItems[i]);
  }
  for (var j = 0; j < orders.length; j++) {
    var id = String(orders[j].OrderID).trim();
    orders[j].Items = byOrder[id] || [];
  }
}

function sendAdminPushNotification_(orderId, total) {
  var serverKey = PropertiesService.getScriptProperties().getProperty('FCM_SERVER_KEY');
  if (!serverKey) return;

  try {
    // Sends topic push without exposing customer phone/address on lock screen
    UrlFetchApp.fetch('https://fcm.googleapis.com/fcm/send', {
      method: 'post',
      contentType: 'application/json',
      headers: { Authorization: 'key=' + serverKey },
      payload: JSON.stringify({
        to: '/topics/farhan_admin_orders',
        notification: {
          title: 'New Order Received!',
          body: 'Order ID: ' + orderId + ' · Total: Rs. ' + total + '. Tap to view details.',
        },
        data: {
          orderId: orderId,
        },
      }),
      muteHttpExceptions: true,
    });
  } catch (e) {
    // Non-blocking notification failure
  }
}

function toBool_(val, defaultVal) {
  if (val === true || val === false) return val;
  var s = String(val || '').toLowerCase().trim();
  if (s === 'true' || s === '1' || s === 'yes') return true;
  if (s === 'false' || s === '0' || s === 'no') return false;
  return defaultVal;
}

function jsonResponse_(success, status, message, data, code) {
  var payload = {
    success: success,
    status: status,
    message: message,
    data: data,
    code: code || null,
  };
  return ContentService
    .createTextOutput(JSON.stringify(payload))
    .setMimeType(ContentService.MimeType.JSON);
}
