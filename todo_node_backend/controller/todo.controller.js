const TodoService = require('../services/todo.service');

exports.createTodo = async (req, res) => {
    try {
        const userId = req.user.id;
        const { title, description } = req.body;

        if (!title) {
            return res.status(400).json({
                status: false,
                message: 'Vui lòng nhập title',
            });
        }

        const todo = await TodoService.createTodo(
            userId,
            title,
            description
        );

        return res.status(201).json({
            status: true,
            message: 'Thêm công việc thành công',
            data: todo,
        });
    } catch (error) {
        return res.status(500).json({
            status: false,
            message: error.message,
        });
    }
};

exports.getTodoList = async (req, res) => {
    try {
        const userId = req.user.id;

        const todos = await TodoService.getTodoList(userId);

        return res.status(200).json({
            status: true,
            data: todos,
        });
    } catch (error) {
        return res.status(500).json({
            status: false,
            message: error.message,
        });
    }
};

exports.updateTodo = async (req, res) => {
    try {
        const userId = req.user.id;
        const id = req.params.id;

        const { title, description, isCompleted } = req.body;

        const todo = await TodoService.updateTodo(
            id,
            userId,
            title,
            description,
            isCompleted
        );

        if (!todo) {
            return res.status(404).json({
                status: false,
                message: 'Không tìm thấy công việc',
            });
        }

        return res.status(200).json({
            status: true,
            message: 'Cập nhật thành công',
            data: todo,
        });
    } catch (error) {
        return res.status(500).json({
            status: false,
            message: error.message,
        });
    }
};

exports.deleteTodo = async (req, res) => {
    try {
        const userId = req.user.id;
        const id = req.params.id;

        const todo = await TodoService.deleteTodo(id, userId);

        if (!todo) {
            return res.status(404).json({
                status: false,
                message: 'Không tìm thấy công việc',
            });
        }

        return res.status(200).json({
            status: true,
            message: 'Xóa thành công',
        });
    } catch (error) {
        return res.status(500).json({
            status: false,
            message: error.message,
        });
    }
};