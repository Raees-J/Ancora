# Testing Guide - Payment Methods & Reports

## 🎯 New Features Testing

### 1. Payment Method Selection

**How to Test:**
1. Add items to the cart from the product grid
2. Click the **CHECKOUT** button
3. A payment dialog will appear with two options:
   - 💵 **CASH** (Green button)
   - 💳 **CARD** (Blue button)
4. Select your payment method
5. Transaction is saved with the selected payment method
6. Success message shows: "Transaction saved - Payment: Cash/Card"

**Expected Behavior:**
- Dialog appears centered on screen
- Both buttons are large and easy to tap
- Cancel button allows you to go back
- Transaction only saves after payment method is selected
- Cart clears after successful checkout

---

### 2. Sales Reports Dashboard

**How to Access:**
1. Click the **📊 Analytics icon** in the app bar (top-right)
2. You'll see the Reports Screen with two panels

**Left Panel - Quick Stats:**
- **Today's Sales**: Total $ with growth percentage vs yesterday
  - Green arrow ↗ = growing
  - Red arrow ↘ = declining
- **Transactions**: Count of sales today
- **Average Order**: Average transaction value

**Right Panel - Detailed Reports:**
- **Period Selector**: Dropdown to choose time range
  - Today
  - Yesterday
  - Week
  - Month
- **Summary Cards**: Total Sales, Transaction Count, Average
- **Sales by Category**: Visual bars showing category breakdown
  - Entrees (Red)
  - Sides (Orange)
  - Drinks (Blue)
  - Desserts (Purple)
- **Top Selling Items**: Data table with:
  - Item name
  - Quantity sold
  - Revenue
  - Category

**Expected Behavior:**
- Reports show **REAL DATA** from your transactions
- Empty state shows "No sales data available" if no transactions
- Period selector updates report immediately
- Growth percentage compares today vs yesterday
- Category bars are proportional to sales
- Top items sorted by quantity sold

---

### 3. Complete Testing Flow

**Test Scenario:**
1. **Make 3-4 transactions** with different items and payment methods:
   - Transaction 1: Burger, Fries, Soda → Pay with **Cash**
   - Transaction 2: Pizza, Salad → Pay with **Card**
   - Transaction 3: Ice Cream, Soda → Pay with **Cash**
   - Transaction 4: Burger, Fries, Cake → Pay with **Card**

2. **Navigate to Reports**:
   - Click analytics icon
   - Verify "Today" shows all 4 transactions
   - Check total sales adds up correctly
   - Verify transaction count = 4

3. **Check Category Breakdown**:
   - Entrees should show highest (burgers, pizza)
   - Each category shows $ amount and percentage
   - Progress bars reflect proportions

4. **Check Top Items**:
   - Items sold multiple times appear at top
   - Quantity and revenue shown correctly
   - Category labels match product type

5. **Test Period Selector**:
   - Select "Yesterday" → Should show 0 (fresh database)
   - Select "Week" → Should show today's 4 transactions
   - Select "Month" → Should show today's 4 transactions

---

## 🔍 What to Look For

### Payment Dialog
✅ Dialog centered and sized appropriately  
✅ Icons visible (dollar sign, credit card)  
✅ Button text bold and readable  
✅ Cancel returns without saving  
✅ Selecting payment method completes checkout  

### Reports Accuracy
✅ Transaction count matches actual checkouts  
✅ Total sales = sum of all transaction amounts  
✅ Average = total sales ÷ transaction count  
✅ Category totals add up to total sales  
✅ Top items sorted correctly by quantity  

### UI/UX
✅ Smooth navigation between screens  
✅ No error messages in console  
✅ Reports load quickly (< 1 second)  
✅ Period selector changes report immediately  
✅ Back button returns to register  

---

## 🐛 Known Limitations

1. **Category Inference**: Categories are inferred from product names (burger→Entrees, soda→Drinks, etc.). In production, this would query the MenuItem table.

2. **Empty State**: If no transactions exist, reports show zeros. This is expected behavior.

3. **Real-time Updates**: Reports don't auto-refresh. Navigate away and back to see updated data.

4. **Cloud Sync**: Currently using mock sync. Backend integration pending.

---

## 📊 Sample Data

The app comes pre-loaded with sample menu items:
- **Entrees**: Classic Burger, Cheese Pizza
- **Sides**: French Fries, Garden Salad
- **Drinks**: Cola Soda, Orange Juice
- **Desserts**: Ice Cream, Chocolate Cake

All items are priced and ready to add to cart!

---

## 🚀 Next Features (Phase 3)

Coming soon:
- 🖨️ Receipt printing (Bluetooth/USB thermal printers)
- ⚙️ Settings screen (sync interval, business info)
- 📱 Toast notifications for sync status
- 📈 Visual charts (line graphs for hourly sales)
- 📄 PDF/CSV export for reports
- 🔐 User authentication

---

**Happy Testing!** 🎉

If you encounter any issues, check:
1. Terminal for error messages
2. Isar Inspector: https://inspect.isar.dev/3.1.0+1/#/57997/A5piTX2Jt1k
3. Flutter DevTools for debugging
