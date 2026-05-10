const Todo = require('../models/todo.model');

class TodoService {
    static async createTodo(userId, title, description) {
        const todo = new Todo({
            userId: userId,
            title: title,
            description: description,
        });

        return await todo.save();
    }

    static async getTodoList(userId) {
        return await Todo.find({ userId: userId }).sort({ createdAt: -1 });
    }

    static async updateTodo(id, userId, title, description, isCompleted) {
        return await Todo.findOneAndUpdate(
            {
                _id: id,
                userId: userId,
            },
            {
                title: title,
                description: description,
                isCompleted: isCompleted,
            },
            {
                new: true,
            }
        );
    }

    static async deleteTodo(id, userId) {
        return await Todo.findOneAndDelete({
            _id: id,
            userId: userId,
        });
    }
}

module.exports = TodoService;