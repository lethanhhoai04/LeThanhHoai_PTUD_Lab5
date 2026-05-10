const router = require('express').Router();

const TodoController = require('../controller/todo.controller');
const authMiddleware = require('../middleware/auth.middleware');

router.post('/createToDo', authMiddleware, TodoController.createTodo);

router.get('/getUserTodoList', authMiddleware, TodoController.getTodoList);

router.put('/updateTodo/:id', authMiddleware, TodoController.updateTodo);

router.delete('/deleteTodo/:id', authMiddleware, TodoController.deleteTodo);

module.exports = router;