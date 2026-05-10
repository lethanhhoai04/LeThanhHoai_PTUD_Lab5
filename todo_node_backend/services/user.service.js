const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

const User = require('../models/user.model');

class UserService {
    static async registerUser(email, password) {
        const checkUser = await User.findOne({ email: email });

        if (checkUser) {
            throw new Error('Email đã tồn tại');
        }

        const salt = await bcrypt.genSalt(10);
        const hashPassword = await bcrypt.hash(password, salt);

        const user = new User({
            email: email,
            password: hashPassword,
        });

        return await user.save();
    }

    static async loginUser(email, password) {
        const user = await User.findOne({ email: email });

        if (!user) {
            throw new Error('Email không tồn tại');
        }

        const isMatch = await bcrypt.compare(password, user.password);

        if (!isMatch) {
            throw new Error('Mật khẩu không đúng');
        }

        const token = jwt.sign(
            {
                id: user._id,
                email: user.email,
            },
            process.env.JWT_SECRET,
            {
                expiresIn: '1d',
            }
        );

        return {
            token: token,
            user: {
                id: user._id,
                email: user.email,
            },
        };
    }
}

module.exports = UserService;