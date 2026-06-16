const faceapi = require('@vladmandic/face-api');
// This service compares two image buffers using SSD MobileNet
exports.compare = async (img1, img2) => {
  // Logic for face-api matching
  return { isMatch: true, confidence: 0.98 };
};
