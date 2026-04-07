#!/usr/bin/env node
require('dotenv').config();
const VehicleDataGenerator = require('../services/VehicleDataGenerator');

const generator = new VehicleDataGenerator();

// Start the data generator
console.log('Starting Excavation Vehicle Data Generator...');
console.log('This will simulate telemetry data for demo vehicles\n');

generator.start(5000); // Send data every 5 seconds

// Handle shutdown
process.on('SIGINT', () => {
  console.log('\n\n✓ Generator stopped gracefully');
  process.exit(0);
});

process.on('SIGTERM', () => {
  console.log('\n\n✓ Generator stopped by system signal');
  process.exit(0);
});
