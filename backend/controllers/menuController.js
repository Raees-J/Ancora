const MenuItem = require('../models/MenuItem');

// @desc    Get all menu items
// @route   GET /api/menu
// @access  Private
const getMenuItems = async (req, res) => {
  try {
    const { category, locationId, isAvailable } = req.query;
    
    const filter = {};
    if (category) filter.category = category;
    if (locationId) filter.locationId = locationId;
    if (isAvailable !== undefined) filter.isAvailable = isAvailable === 'true';

    const menuItems = await MenuItem.find(filter).sort({ category: 1, sortOrder: 1, name: 1 });
    
    res.json(menuItems);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Get single menu item
// @route   GET /api/menu/:id
// @access  Private
const getMenuItem = async (req, res) => {
  try {
    const menuItem = await MenuItem.findById(req.params.id);
    
    if (!menuItem) {
      return res.status(404).json({ message: 'Menu item not found' });
    }
    
    res.json(menuItem);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Create menu item
// @route   POST /api/menu
// @access  Private (Admin only)
const createMenuItem = async (req, res) => {
  try {
    const { name, category, price, description, imageUrl, locationId, sortOrder } = req.body;

    if (!name || !category || price === undefined) {
      return res.status(400).json({ message: 'Name, category, and price are required' });
    }

    const menuItem = await MenuItem.create({
      name,
      category,
      price,
      description,
      imageUrl,
      locationId: locationId || 'main',
      sortOrder: sortOrder || 0,
      lastModified: new Date()
    });

    res.status(201).json(menuItem);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Update menu item
// @route   PUT /api/menu/:id
// @access  Private (Admin only)
const updateMenuItem = async (req, res) => {
  try {
    const menuItem = await MenuItem.findById(req.params.id);
    
    if (!menuItem) {
      return res.status(404).json({ message: 'Menu item not found' });
    }

    const { name, category, price, description, imageUrl, isAvailable, sortOrder } = req.body;

    if (name) menuItem.name = name;
    if (category) menuItem.category = category;
    if (price !== undefined) menuItem.price = price;
    if (description !== undefined) menuItem.description = description;
    if (imageUrl !== undefined) menuItem.imageUrl = imageUrl;
    if (isAvailable !== undefined) menuItem.isAvailable = isAvailable;
    if (sortOrder !== undefined) menuItem.sortOrder = sortOrder;
    
    menuItem.lastModified = new Date();
    await menuItem.save();

    res.json(menuItem);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Delete menu item
// @route   DELETE /api/menu/:id
// @access  Private (Admin only)
const deleteMenuItem = async (req, res) => {
  try {
    const menuItem = await MenuItem.findById(req.params.id);
    
    if (!menuItem) {
      return res.status(404).json({ message: 'Menu item not found' });
    }

    // Soft delete - mark as unavailable
    menuItem.isAvailable = false;
    menuItem.lastModified = new Date();
    await menuItem.save();

    res.json({ message: 'Menu item marked as unavailable' });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// @desc    Sync menu items from POS
// @route   POST /api/menu/sync
// @access  Private
const syncMenuItems = async (req, res) => {
  try {
    const { items } = req.body;

    if (!Array.isArray(items)) {
      return res.status(400).json({ message: 'Items must be an array' });
    }

    const results = {
      synced: 0,
      updated: 0,
      failed: 0,
      errors: []
    };

    for (const item of items) {
      try {
        const existing = await MenuItem.findOne({ 
          name: item.name, 
          locationId: item.locationId || 'main' 
        });

        if (existing) {
          // Update existing item
          existing.category = item.category;
          existing.price = item.price;
          existing.description = item.description || existing.description;
          existing.imageUrl = item.imageUrl || existing.imageUrl;
          existing.isAvailable = item.isAvailable !== undefined ? item.isAvailable : existing.isAvailable;
          existing.lastModified = new Date();
          await existing.save();
          results.updated++;
        } else {
          // Create new item
          await MenuItem.create({
            ...item,
            locationId: item.locationId || 'main',
            lastModified: new Date()
          });
          results.synced++;
        }
      } catch (error) {
        results.failed++;
        results.errors.push({
          name: item.name,
          error: error.message
        });
      }
    }

    res.json(results);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

module.exports = {
  getMenuItems,
  getMenuItem,
  createMenuItem,
  updateMenuItem,
  deleteMenuItem,
  syncMenuItems
};
