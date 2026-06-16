const axios = require('axios');
const baseUrl = "https://www.nellobyteapi.com/APIV1.0";
exports.buyAirtime = async (network, amount, phone) => {
  return await axios.get(`${baseUrl}/AirtimeV1.0.asp?UserID=${process.env.NELLO_ID}&APIKey=${process.env.NELLO_KEY}&MobileNetwork=${network}&Amount=${amount}&MobileNumber=${phone}`);
};
