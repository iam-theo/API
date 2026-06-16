#!/bin/bash

SERVICES=("auth-service" "payment-service" "notification-service" "bill-service" "kyc-service" "settings-service")

for SERVICE in "${SERVICES[@]}"
do
  mkdir -p $SERVICE/src/{config,controllers,middleware,models,routes,services}
  touch $SERVICE/src/app.js
  touch $SERVICE/.env
  touch $SERVICE/package.json
  
  # Create basic Express entry point
  cat <<EOF > $SERVICE/src/app.js
const express = require('express');
const app = express();
app.use(express.json());
const PORT = process.env.PORT || 5000;
app.get('/health', (req, res) => res.json({ status: 'UP' }));
app.listen(PORT, () => console.log('$SERVICE running on port ' + PORT));
EOF

  echo "Initialized $SERVICE"
done

echo "Structure complete. Please copy the controller logic provided in the chat into the respective folders."