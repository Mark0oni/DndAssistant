const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');
require('dotenv').config();

const { createApiRouter } = require('./routes/api');

const app = express();

app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

const db = mysql.createConnection({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASS,
  database: process.env.DB_NAME
});

db.connect((err) => {
  if (err) {
    process.exit(1);
  }
});

app.use('/api', createApiRouter(db));

const PORT = process.env.PORT || 3000;
app.listen(PORT);
