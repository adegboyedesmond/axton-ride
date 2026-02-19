/* AXTON CORE SERVER v2.0
   Technology: Node.js, Express, WebSocket, PostGIS
   Author: Axton Lead Engineer
*/

const express = require("express");
const app = express();
const http = require("http").createServer(app);
const io = require("socket.io")(http); // Real-time engine

// 1. MOCK DATABASE (In real life, this connects to PostgreSQL)
const driversDB = [
  {
    id: 1,
    name: "Sarah",
    location: { lat: 6.4589, lng: 3.6015 },
    status: "IDLE",
  },
  { id: 2, name: "Emeka", location: { lat: 6.44, lng: 3.59 }, status: "BUSY" },
];

// 2. API ENDPOINT: CALCULATE PRICE
app.post("/api/request-ride", (req, res) => {
  const { pickup, destination } = req.body;

  // Algorithm: Haversine Formula for distance
  const distance = calculateDistance(pickup, destination);
  const price = distance * 500; // 500 Naira per KM

  // Response
  res.json({
    success: true,
    price: `₦${price}`,
    eta: "4 mins",
    driver: findNearestDriver(pickup),
  });
});

// 3. REAL-TIME TRACKING (WebSockets)
io.on("connection", (socket) => {
  console.log("Rider Connected:", socket.id);

  // When a driver moves, tell the rider
  socket.on("driverLocationUpdate", (data) => {
    io.emit("updateMap", data); // Broadcast new coordinates to everyone
  });
});

// Helper Functions
function findNearestDriver(userLocation) {
  // Spatial Logic would go here (PostGIS)
  return driversDB[0];
}

function calculateDistance(a, b) {
  return Math.floor(Math.random() * 10) + 1; // Simulation
}

// Start the Brain
http.listen(3000, () => {
  console.log("🚀 AXTON CORE OPERATIONAL ON PORT 3000");
});
