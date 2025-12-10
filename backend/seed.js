require('dotenv').config();
const mongoose = require('mongoose');
const Employee = require('./models/Employee');
const MenuItem = require('./models/MenuItem');
const Location = require('./models/Location');

const connectDB = async () => {
  try {
    await mongoose.connect(process.env.MONGODB_URI);
    console.log('MongoDB Connected');
  } catch (error) {
    console.error('Error:', error.message);
    process.exit(1);
  }
};

const seedDatabase = async () => {
  try {
    await connectDB();

    // Clear existing data (optional - comment out to keep existing data)
    console.log('Clearing existing data...');
    await Employee.deleteMany({});
    await MenuItem.deleteMany({});
    await Location.deleteMany({});

    // Seed Employees
    console.log('Seeding employees...');
    const employees = [
      {
        name: 'Admin',
        pin: '0000',
        role: 'admin',
        isActive: true,
        isClockedIn: false,
        totalHours: 0,
        locationId: 'main',
      },
      {
        name: 'Manager',
        pin: '1234',
        role: 'manager',
        isActive: true,
        isClockedIn: false,
        totalHours: 0,
        locationId: 'main',
      },
      {
        name: 'Sarah',
        pin: '2222',
        role: 'manager',
        isActive: true,
        isClockedIn: false,
        totalHours: 0,
        locationId: 'main',
      },
      {
        name: 'Staff',
        pin: '5678',
        role: 'staff',
        isActive: true,
        isClockedIn: false,
        totalHours: 0,
        locationId: 'main',
      },
      {
        name: 'John',
        pin: '1111',
        role: 'staff',
        isActive: true,
        isClockedIn: false,
        totalHours: 0,
        locationId: 'main',
      },
    ];

    await Employee.insertMany(employees);
    console.log(`✅ ${employees.length} employees seeded`);

    // Seed Menu Items
    console.log('Seeding menu items...');
    const menuItems = [
      // Entrees
      { name: 'Grilled Chicken', category: 'Entrees', price: 15.99, description: 'Juicy grilled chicken breast', isAvailable: true, locationId: 'main', sortOrder: 1 },
      { name: 'Beef Burger', category: 'Entrees', price: 12.99, description: 'Classic beef burger with fries', isAvailable: true, locationId: 'main', sortOrder: 2 },
      { name: 'Salmon Fillet', category: 'Entrees', price: 18.99, description: 'Fresh Atlantic salmon', isAvailable: true, locationId: 'main', sortOrder: 3 },
      { name: 'Vegetable Stir Fry', category: 'Entrees', price: 11.99, description: 'Mixed vegetables in sauce', isAvailable: true, locationId: 'main', sortOrder: 4 },
      
      // Appetizers
      { name: 'French Fries', category: 'Appetizers', price: 4.99, description: 'Crispy golden fries', isAvailable: true, locationId: 'main', sortOrder: 1 },
      { name: 'Mozzarella Sticks', category: 'Appetizers', price: 6.99, description: 'Breaded mozzarella with marinara', isAvailable: true, locationId: 'main', sortOrder: 2 },
      { name: 'Chicken Wings', category: 'Appetizers', price: 9.99, description: 'Buffalo or BBQ wings', isAvailable: true, locationId: 'main', sortOrder: 3 },
      { name: 'Onion Rings', category: 'Appetizers', price: 5.99, description: 'Beer-battered onion rings', isAvailable: true, locationId: 'main', sortOrder: 4 },
      
      // Beverages
      { name: 'Coca Cola', category: 'Beverages', price: 2.99, description: 'Classic Coke', isAvailable: true, locationId: 'main', sortOrder: 1 },
      { name: 'Sprite', category: 'Beverages', price: 2.99, description: 'Lemon-lime soda', isAvailable: true, locationId: 'main', sortOrder: 2 },
      { name: 'Orange Juice', category: 'Beverages', price: 3.99, description: 'Fresh squeezed', isAvailable: true, locationId: 'main', sortOrder: 3 },
      { name: 'Coffee', category: 'Beverages', price: 2.49, description: 'Hot brewed coffee', isAvailable: true, locationId: 'main', sortOrder: 4 },
      { name: 'Iced Tea', category: 'Beverages', price: 2.99, description: 'Sweetened or unsweetened', isAvailable: true, locationId: 'main', sortOrder: 5 },
      
      // Desserts
      { name: 'Chocolate Cake', category: 'Desserts', price: 6.99, description: 'Rich chocolate layer cake', isAvailable: true, locationId: 'main', sortOrder: 1 },
      { name: 'Ice Cream', category: 'Desserts', price: 4.99, description: 'Vanilla, chocolate, or strawberry', isAvailable: true, locationId: 'main', sortOrder: 2 },
      { name: 'Apple Pie', category: 'Desserts', price: 5.99, description: 'Homemade apple pie', isAvailable: true, locationId: 'main', sortOrder: 3 },
    ];

    await MenuItem.insertMany(menuItems);
    console.log(`✅ ${menuItems.length} menu items seeded`);

    // Seed Location
    console.log('Seeding locations...');
    const location = {
      locationId: 'main',
      name: 'Main Location',
      address: {
        street: '123 Main Street',
        city: 'New York',
        state: 'NY',
        zipCode: '10001',
        country: 'US',
      },
      phone: '(555) 123-4567',
      email: 'contact@ancora.com',
      isActive: true,
      timezone: 'America/New_York',
      settings: {
        taxRate: 0.08,
        currency: 'USD',
      },
    };

    await Location.create(location);
    console.log('✅ Location seeded');

    console.log('\n🎉 Database seeded successfully!');
    console.log('\nDemo Accounts:');
    console.log('  Admin: Name="Admin", PIN="0000"');
    console.log('  Manager: Name="Manager", PIN="1234"');
    console.log('  Manager: Name="Sarah", PIN="2222"');
    console.log('  Staff: Name="Staff", PIN="5678"');
    console.log('  Staff: Name="John", PIN="1111"');

    process.exit(0);
  } catch (error) {
    console.error('Error seeding database:', error);
    process.exit(1);
  }
};

seedDatabase();
