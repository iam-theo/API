const axios = require('axios');
class PaymentService {
  static async transfer(details, provider) {
    if (provider === 'paystack') {
      return await axios.post('https://api.paystack.co/transfer', details, {
        headers: { Authorization: `Bearer ${process.env.PAYSTACK_SECRET}` }
      });
    }
    // Flutterwave logic here...
  }
}
module.exports = PaymentService;
