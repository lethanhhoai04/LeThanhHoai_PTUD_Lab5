const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');

const userRouter = require('./routes/user.router');
const todoRouter = require('./routes/todo.router');

const app = express();

app.use(cors());

app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

app.get('/', (req, res) => {
    res.send('Todo NodeJS MongoDB JWT API is running');
});

app.use('/api/user', userRouter);
app.use('/api/todo', todoRouter);

module.exports = app;