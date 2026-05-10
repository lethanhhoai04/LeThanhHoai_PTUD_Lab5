const UserService = require('../services/user.service');

exports.register = async (req, res) => {
    try {
        const { email, password } = req.body;

        if (!email || !password) {
            return res.status(400).json({
                status: false,
                message: 'Vui lòng nhập email và password',
            });
        }

        await UserService.registerUser(email, password);

        return res.status(201).json({
            status: true,
            message: 'Đăng ký thành công',
        });
    } catch (error) {
        return res.status(400).json({
            status: false,
            message: error.message,
        });
    }
};

exports.login = async (req, res) => {
    try {
        const { email, password } = req.body;

        if (!email || !password) {
            return res.status(400).json({
                status: false,
                message: 'Vui lòng nhập email và password',
            });
        }

        const data = await UserService.loginUser(email, password);

        return res.status(200).json({
            status: true,
            message: 'Đăng nhập thành công',
            token: data.token,
            user: data.user,
        });
    } catch (error) {
        return res.status(400).json({
            status: false,
            message: error.message,
        });
    }
};