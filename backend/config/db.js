const mongoose = require('mongoose');

const connectDB = async () => {
  try {
    const conn = await mongoose.connect(process.env.MONGODB_URI, {
      useNewUrlParser: true,
      useUnifiedTopology: true
    });

    console.log(`MongoDB Connected: ${conn.connection.host}`);
    
    // Create indexes
    await Promise.all([
      require('./models/Employee').init(),
      require('./models/Transaction').init(),
      require('./models/MenuItem').init(),
      require('./models/Location').init()
    ]);
    
    console.log('Database indexes created');
  } catch (error) {
    console.error(`Error: ${error.message}`);
    process.exit(1);
  }
};

module.exports = connectDB;
